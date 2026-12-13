//! Plan settings without a window (`plan_settings_dialog.rs` draws it): the
//! choices being made for each role, what "New property…" and "Use the usual
//! names" make, and what is saved. Pure, so a property test can drive it.

use kanso_core::plan::{
    DEFAULT_BLOCKED_BY, DEFAULT_END, DEFAULT_MILESTONE, DEFAULT_PARENT, DEFAULT_PRIORITY,
    DEFAULT_START, DoneRule, PlanSpec, Role, fits, resolve, validate,
};
use kanso_core::schema::{PropertyDef, PropertyType};

/// The dialog's title.
pub const TITLE: &str = "Plan settings";
/// Under the title.
pub const SUBTITLE: &str =
    "Which of this notebook's properties the board, Timeline and progress read.";

/// The help line under a role's row.
pub fn help(role: Role) -> &'static str {
    match role {
        Role::Start => "When work on a note begins.",
        Role::End => "When a note is due.",
        Role::Priority => "A select whose options run from highest to lowest.",
        Role::BlockedBy => "Links to the notes this one waits for.",
        Role::Parent => "A link to the note this one belongs to.",
        Role::Milestone => "Yes marks a milestone.",
        Role::Done => "Which values mean a note is finished. A completed status always counts.",
    }
}

/// The options of the `priority` property "New property…" makes.
const PRIORITY_OPTIONS: [&str; 3] = ["High", "Medium", "Low"];

/// The property "New property…" makes for `role`: the usual key, with the
/// type the role needs. The done rule has no usual property.
pub fn usual_property(role: Role) -> Option<PropertyDef> {
    let (key, kind) = match role {
        Role::Start => (DEFAULT_START, PropertyType::Date),
        Role::End => (DEFAULT_END, PropertyType::Date),
        Role::Priority => (DEFAULT_PRIORITY, PropertyType::Select),
        Role::BlockedBy => (DEFAULT_BLOCKED_BY, PropertyType::List),
        Role::Parent => (DEFAULT_PARENT, PropertyType::Text),
        Role::Milestone => (DEFAULT_MILESTONE, PropertyType::Bool),
        Role::Done => return None,
    };
    Some(PropertyDef {
        key: key.to_owned(),
        kind,
        options: if kind == PropertyType::Select {
            PRIORITY_OPTIONS.iter().map(|o| (*o).to_owned()).collect()
        } else {
            Vec::new()
        },
    })
}

/// One property a role's picker lists.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Choice {
    pub key: String,
    /// The notebook has no such property (or none of a fitting type): the
    /// role names it still, and the row says so.
    pub missing: bool,
}

/// The plan fields being edited: what each role names, and the properties
/// "New property…" made that saving adds.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlanDraft {
    pub spec: PlanSpec,
    /// Properties made in this sheet, not in the notebook until it is saved.
    pub new_props: Vec<PropertyDef>,
}

fn find<'a>(defs: &'a [PropertyDef], key: &str) -> Option<&'a PropertyDef> {
    defs.iter().find(|d| d.key.eq_ignore_ascii_case(key.trim()))
}

impl PlanDraft {
    /// The notebook's plan fields as they stand: its own, or, with none, the
    /// properties with the usual names that fit (what the apps read then).
    pub fn open(spec: Option<&PlanSpec>, defs: &[PropertyDef]) -> PlanDraft {
        let spec = match spec {
            Some(spec) => spec.clone(),
            None => {
                let roles = resolve(None, defs);
                let key = |def: Option<PropertyDef>| def.map(|d| d.key);
                PlanSpec {
                    start: key(roles.start),
                    end: key(roles.end),
                    priority: key(roles.priority),
                    blocked_by: key(roles.blocked_by),
                    parent: key(roles.parent),
                    milestone: key(roles.milestone),
                    done: None,
                }
            }
        };
        PlanDraft {
            spec,
            new_props: Vec::new(),
        }
    }

    /// The notebook's properties and the ones made here.
    pub fn defs_with_new(&self, defs: &[PropertyDef]) -> Vec<PropertyDef> {
        let mut all = defs.to_vec();
        for prop in &self.new_props {
            if find(&all, &prop.key).is_none() {
                all.push(prop.clone());
            }
        }
        all
    }

    /// The key `role` names.
    pub fn key(&self, role: Role) -> Option<&str> {
        match role {
            Role::Start => self.spec.start.as_deref(),
            Role::End => self.spec.end.as_deref(),
            Role::Priority => self.spec.priority.as_deref(),
            Role::BlockedBy => self.spec.blocked_by.as_deref(),
            Role::Parent => self.spec.parent.as_deref(),
            Role::Milestone => self.spec.milestone.as_deref(),
            Role::Done => self.spec.done.as_ref().map(|d| d.key.as_str()),
        }
    }

    /// Makes `role` name `key` (`None` for none). Changing the done
    /// property forgets which of its values counted.
    pub fn set(&mut self, role: Role, key: Option<String>) {
        match role {
            Role::Start => self.spec.start = key,
            Role::End => self.spec.end = key,
            Role::Priority => self.spec.priority = key,
            Role::BlockedBy => self.spec.blocked_by = key,
            Role::Parent => self.spec.parent = key,
            Role::Milestone => self.spec.milestone = key,
            Role::Done => {
                let same = self.spec.done.as_ref().map(|d| &d.key) == key.as_ref();
                if !same {
                    self.spec.done = key.map(|key| DoneRule {
                        key,
                        values: Vec::new(),
                    });
                }
            }
        }
        self.forget_unused_new_props();
    }

    /// "New property…": `role` names the usual property, made on saving
    /// when the notebook has none by that name. A property by that name of
    /// a type the role can't use is refused.
    pub fn make_new(&mut self, role: Role, defs: &[PropertyDef]) -> Result<(), String> {
        let Some(prop) = usual_property(role) else {
            return Ok(());
        };
        let all = self.defs_with_new(defs);
        match find(&all, &prop.key) {
            Some(def) if !fits(role, def.kind) => {
                return Err(format!(
                    "This notebook has a property called '{}' already, and it can't be the {}.",
                    def.key,
                    role.label()
                ));
            }
            Some(_) => {}
            None => self.new_props.push(prop.clone()),
        }
        self.set(role, Some(prop.key));
        Ok(())
    }

    /// "Use the usual names": every role names the property with its usual
    /// key, made on saving when it is missing; no done rule.
    pub fn use_usual_names(&mut self, defs: &[PropertyDef]) -> Result<(), String> {
        let mut first_problem = None;
        for role in Role::ALL {
            let Some(key) = role.default_key() else {
                self.set(role, None);
                continue;
            };
            if let Err(problem) = self.make_new(role, defs) {
                // Name it anyway: saving says what is wrong with it.
                self.set(role, Some(key.to_owned()));
                first_problem.get_or_insert(problem);
            }
        }
        first_problem.map_or(Ok(()), Err)
    }

    /// Drops made-here properties no role names any more.
    fn forget_unused_new_props(&mut self) {
        let named: Vec<String> = Role::ALL
            .iter()
            .filter_map(|role| self.key(*role).map(str::to_lowercase))
            .collect();
        self.new_props
            .retain(|prop| named.contains(&prop.key.to_lowercase()));
    }

    /// The properties `role`'s picker lists: the ones that fit, in the
    /// notebook's order (those made here after them), and the one the role
    /// names when the notebook has no fitting property by that name.
    pub fn choices(&self, role: Role, defs: &[PropertyDef]) -> Vec<Choice> {
        let all = self.defs_with_new(defs);
        let mut out: Vec<Choice> = all
            .iter()
            .filter(|def| fits(role, def.kind))
            .map(|def| Choice {
                key: def.key.clone(),
                missing: false,
            })
            .collect();
        if let Some(key) = self.key(role)
            && !out.iter().any(|c| c.key.eq_ignore_ascii_case(key))
        {
            out.push(Choice {
                key: key.to_owned(),
                missing: true,
            });
        }
        out
    }

    /// Whether `role` names a property the notebook (with the ones made
    /// here) has no fitting one of.
    pub fn is_missing(&self, role: Role, defs: &[PropertyDef]) -> bool {
        let Some(key) = self.key(role) else {
            return false;
        };
        let all = self.defs_with_new(defs);
        !find(&all, key).is_some_and(|def| fits(role, def.kind))
    }

    /// The options of the done property, to tick the ones that mean done.
    pub fn done_options(&self, defs: &[PropertyDef]) -> Vec<String> {
        let all = self.defs_with_new(defs);
        self.spec
            .done
            .as_ref()
            .and_then(|done| find(&all, &done.key))
            .map(|def| def.options.clone())
            .unwrap_or_default()
    }

    /// Whether `value` counts as done.
    pub fn is_done_value(&self, value: &str) -> bool {
        self.spec
            .done
            .as_ref()
            .is_some_and(|done| done.values.iter().any(|v| v == value))
    }

    /// Ticks or unticks a done value.
    pub fn toggle_done_value(&mut self, value: &str) {
        let Some(done) = &mut self.spec.done else {
            return;
        };
        match done.values.iter().position(|v| v == value) {
            Some(at) => {
                done.values.remove(at);
            }
            None => done.values.push(value.to_owned()),
        }
    }

    /// Why the draft can't be saved, in the words the store would refuse it
    /// with; `Ok` when it can.
    pub fn check(&self, defs: &[PropertyDef]) -> Result<(), String> {
        validate(&self.spec, &self.defs_with_new(defs)).map_err(|err| err.to_string())
    }
}

#[cfg(test)]
#[path = "plan_settings_model_tests.rs"]
mod tests;
