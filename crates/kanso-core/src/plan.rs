//! A notebook's plan fields (`kansoPlan`): which of its properties mean
//! start, end, priority, blocked by, parent, milestone and done, and what a
//! task's `!high` words say.
//!
//! Nothing here rewrites a note. A role whose property was deleted or
//! retyped is read as unset ([`resolve`]), and a notebook with no plan fields
//! uses the properties with the usual names, when they fit.

use std::ops::Range;

use serde_json::{Map, Value as Json, json};

use crate::links::{normalize_title, wiki_links};
use crate::model::NoteStatus;
pub use crate::plan_model::{
    DEFAULT_BLOCKED_BY, DEFAULT_END, DEFAULT_MILESTONE, DEFAULT_PARENT, DEFAULT_PRIORITY,
    DEFAULT_START, DoneRole, DoneRule, MAX_LINK_TARGETS, PLAN_FIELD, PlanError, PlanRoles,
    PlanSpec, Priority, Role,
};
use crate::properties::{self, Value};
use crate::schema_model::{PropertyDef, PropertyType};

/// The plan fields a notebook's `kansoPlan` holds. A member that is not text
/// is read as unset, so a field a newer version wrote never stops this one
/// reading the rest. Text is trimmed, and a blank one is unset.
pub fn parse(value: &Json) -> Result<PlanSpec, PlanError> {
    let object = value.as_object().ok_or(PlanError::NotAnObject)?;
    let key = |name: &str| -> Option<String> {
        let text = object.get(name)?.as_str()?.trim();
        (!text.is_empty()).then(|| text.to_owned())
    };
    let done = object
        .get("done")
        .and_then(Json::as_object)
        .and_then(|done| {
            let key = done.get("key")?.as_str()?.trim();
            if key.is_empty() {
                return None;
            }
            let mut values: Vec<String> = Vec::new();
            for value in done
                .get("values")
                .and_then(Json::as_array)
                .into_iter()
                .flatten()
                .filter_map(Json::as_str)
            {
                let value = value.trim();
                if !value.is_empty() && !values.iter().any(|v| v == value) {
                    values.push(value.to_owned());
                }
            }
            Some(DoneRule {
                key: key.to_owned(),
                values,
            })
        });
    Ok(PlanSpec {
        start: key("start"),
        end: key("end"),
        priority: key("priority"),
        blocked_by: key("blockedBy"),
        parent: key("parent"),
        milestone: key("milestone"),
        done,
    })
}

/// The `kansoPlan` JSON for `spec`: only the roles that are set.
pub fn to_json(spec: &PlanSpec) -> Json {
    let mut object = Map::new();
    let mut put = |name: &str, key: &Option<String>| {
        if let Some(key) = key {
            object.insert(name.into(), json!(key));
        }
    };
    put("start", &spec.start);
    put("end", &spec.end);
    put("priority", &spec.priority);
    put("blockedBy", &spec.blocked_by);
    put("parent", &spec.parent);
    put("milestone", &spec.milestone);
    if let Some(done) = &spec.done {
        object.insert(
            "done".into(),
            json!({"key": done.key, "values": done.values}),
        );
    }
    Json::Object(object)
}

/// The plan fields of a notebook's `kansoPlan`, or `None` when it has none
/// or holds something this version cannot read.
pub fn from_field(field: Option<&Json>) -> Option<PlanSpec> {
    parse(field?).ok()
}

/// The `kansoPlan` field for `spec`: `None` for no plan fields.
pub fn to_field(spec: Option<&PlanSpec>) -> Option<Json> {
    spec.map(to_json)
}

/// What a role needs of its property's type, as the end of "it isn't …".
fn needs(role: Role) -> &'static str {
    match role {
        Role::Start | Role::End => "a date",
        Role::Priority | Role::Done => "a select",
        Role::BlockedBy => "a list or text",
        Role::Parent => "text or a list",
        Role::Milestone => "a yes or no",
    }
}

/// Whether a property of type `kind` can play `role`.
pub fn fits(role: Role, kind: PropertyType) -> bool {
    use PropertyType::*;
    match role {
        Role::Start | Role::End => matches!(kind, Date | DateTime | DateTimeZone),
        Role::Priority | Role::Done => kind == Select,
        Role::BlockedBy => matches!(kind, List | Text),
        Role::Parent => matches!(kind, Text | List),
        Role::Milestone => kind == Bool,
    }
}

fn find<'a>(defs: &'a [PropertyDef], key: &str) -> Option<&'a PropertyDef> {
    defs.iter().find(|d| d.key.eq_ignore_ascii_case(key.trim()))
}

/// Whether `spec` can be saved for a notebook with properties `defs`: each
/// key names one of them, of a type that fits its role, and each done value
/// is an option of the done select.
pub fn validate(spec: &PlanSpec, defs: &[PropertyDef]) -> Result<(), PlanError> {
    let roles = [
        (Role::Start, &spec.start),
        (Role::End, &spec.end),
        (Role::Priority, &spec.priority),
        (Role::BlockedBy, &spec.blocked_by),
        (Role::Parent, &spec.parent),
        (Role::Milestone, &spec.milestone),
    ];
    for (role, key) in roles {
        let Some(key) = key else { continue };
        check_role(role, key, defs)?;
    }
    if let Some(done) = &spec.done {
        let def = check_role(Role::Done, &done.key, defs)?;
        for value in &done.values {
            if !def.options.contains(value) {
                return Err(PlanError::NotAnOption {
                    key: def.key.clone(),
                    value: value.clone(),
                });
            }
        }
    }
    Ok(())
}

fn check_role<'a>(
    role: Role,
    key: &str,
    defs: &'a [PropertyDef],
) -> Result<&'a PropertyDef, PlanError> {
    let def = find(defs, key).ok_or_else(|| PlanError::UnknownProperty {
        role,
        key: key.to_owned(),
    })?;
    if !fits(role, def.kind) {
        return Err(PlanError::WrongType {
            role,
            key: def.key.clone(),
            needs: needs(role),
        });
    }
    Ok(def)
}

/// The plan fields as they are read: each role the property that plays it.
/// With no `spec`, each role is the property with its usual name, when the
/// notebook has it and its type fits; there is no usual done rule. With a
/// `spec`, only the roles it names count, and one whose property is gone or
/// no longer fits is unset.
pub fn resolve(spec: Option<&PlanSpec>, defs: &[PropertyDef]) -> PlanRoles {
    let pick = |role: Role, named: Option<&String>| -> Option<PropertyDef> {
        let key = match spec {
            Some(_) => named?.as_str(),
            None => role.default_key()?,
        };
        find(defs, key).filter(|d| fits(role, d.kind)).cloned()
    };
    let done = spec.and_then(|spec| {
        let rule = spec.done.as_ref()?;
        let def = find(defs, &rule.key).filter(|d| fits(Role::Done, d.kind))?;
        Some(DoneRole {
            values: rule
                .values
                .iter()
                .filter(|v| def.options.contains(v))
                .cloned()
                .collect(),
            def: def.clone(),
        })
    });
    let named = |f: fn(&PlanSpec) -> Option<&String>| spec.and_then(f);
    PlanRoles {
        start: pick(Role::Start, named(|s| s.start.as_ref())),
        end: pick(Role::End, named(|s| s.end.as_ref())),
        priority: pick(Role::Priority, named(|s| s.priority.as_ref())),
        blocked_by: pick(Role::BlockedBy, named(|s| s.blocked_by.as_ref())),
        parent: pick(Role::Parent, named(|s| s.parent.as_ref())),
        milestone: pick(Role::Milestone, named(|s| s.milestone.as_ref())),
        done,
    }
}

// MARK: Reading a note

/// The titles of the notes a property links to with `[[wikilinks]]`, in
/// order and without repeats (as titles match), from a text value or the
/// items of a list. At most [`MAX_LINK_TARGETS`]. Anything else gives none.
pub fn link_targets(value: &Value) -> Vec<String> {
    let mut titles: Vec<String> = Vec::new();
    let mut seen: Vec<String> = Vec::new();
    let mut add = |text: &str| {
        for link in wiki_links(text) {
            if titles.len() >= MAX_LINK_TARGETS {
                return;
            }
            let norm = normalize_title(&link.title);
            if !norm.is_empty() && !seen.contains(&norm) {
                seen.push(norm);
                titles.push(link.title);
            }
        }
    };
    match value {
        Value::Text(text) => add(text),
        Value::List(items) => {
            for item in items {
                if let Value::Text(text) = item {
                    add(text);
                }
            }
        }
        _ => {}
    }
    titles
}

/// Whether a note is done: its status is Completed, or its done select has
/// one of the values the plan counts.
pub fn is_done(status: NoteStatus, props: &[(String, Value)], roles: &PlanRoles) -> bool {
    if status == NoteStatus::Completed {
        return true;
    }
    let Some(done) = &roles.done else {
        return false;
    };
    properties::get(props, &done.def.key).is_some_and(|value| {
        !value.is_raw() && {
            let text = value.text();
            let text = text.trim();
            done.values.iter().any(|v| v.eq_ignore_ascii_case(text))
        }
    })
}

/// Whether a note's milestone property says yes.
pub fn is_milestone(props: &[(String, Value)], roles: &PlanRoles) -> bool {
    roles
        .milestone
        .as_ref()
        .is_some_and(|def| matches!(properties::get(props, &def.key), Some(Value::Bool(true))))
}

// MARK: Task priority

/// The priority a task's words carry and where it is: the byte range of the
/// first `!high`, `!medium` or `!low` that stands alone between spaces
/// (or the ends of the text), in any case.
pub fn priority_token(text: &str) -> Option<(Range<usize>, Priority)> {
    let mut start: Option<usize> = None;
    let ends = text
        .char_indices()
        .map(|(at, c)| (at, c.is_whitespace()))
        .chain(std::iter::once((text.len(), true)));
    for (at, space) in ends {
        match (start, space) {
            (None, false) => start = Some(at),
            (Some(from), true) => {
                let word = &text[from..at];
                if let Some(p) = Priority::ALL
                    .into_iter()
                    .find(|p| p.token().eq_ignore_ascii_case(word))
                {
                    return Some((from..at, p));
                }
                start = None;
            }
            _ => {}
        }
    }
    None
}

/// `text` without its priority token and the space before it (or after it,
/// when it starts the text); other words and spacing stay as written.
pub fn strip_priority(text: &str) -> String {
    let Some((range, _)) = priority_token(text) else {
        return text.to_owned();
    };
    let before = text[..range.start].trim_end_matches([' ', '\t']);
    let after = &text[range.end..];
    if before.is_empty() {
        after.trim_start_matches([' ', '\t']).to_owned()
    } else {
        format!("{before}{after}")
    }
}

/// `text` carrying `priority`: an existing token is replaced in place, else
/// the token is added at the end.
pub fn with_priority(text: &str, priority: Priority) -> String {
    match priority_token(text) {
        Some((range, _)) => format!(
            "{}{}{}",
            &text[..range.start],
            priority.token(),
            &text[range.end..]
        ),
        None if text.trim().is_empty() => priority.token().to_owned(),
        None => format!("{} {}", text.trim_end(), priority.token()),
    }
}

#[cfg(test)]
#[path = "plan_tests.rs"]
mod tests;
