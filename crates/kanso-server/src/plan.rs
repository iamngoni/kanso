//! A notebook's plan over the API (issue #523): `GET /books/{id}/plan` and
//! MCP `kanso-read-plan`. The plan is the engine's
//! ([`kanso_store::plan`], re-exported by the engine), the same one the board, the Timeline and the
//! inspector read; this reads it for one caller. What the caller may not
//! see is not in it: a note outside its scope, a locked note and one tagged
//! `#ai-exclude` are never read, and a link to one is `notShared`, which
//! blocks without naming the note.

use kanso_core::DocType;
use kanso_core::id::with_prefix;
use kanso_core::links::NOTE_LINK_PREFIX;
use kanso_core::plan::PlanRoles;
use kanso_store::plan::{
    DepTarget, Dependency, Plan, PlanDate, PlanItem, PlanQuery, Progress, plan_visible,
};
use kanso_store::Store;
use serde_json::{Map, Value, json};

use crate::error::{ApiError, ApiResult};
use crate::scope::Visibility;

/// The plan of notebook `book` (and, with `children`, the notebooks inside
/// it) for a caller with `vis`, or for an unrestricted one when `None`. A
/// notebook the caller can't see is not found.
pub(crate) fn read(
    store: &Store,
    vis: Option<&Visibility>,
    book: &str,
    children: bool,
) -> ApiResult<Value> {
    let book = with_prefix(DocType::Book, book);
    let exists = store
        .get(&book)?
        .is_some_and(|doc| doc.doc_type == DocType::Book)
        && vis.is_none_or(|vis| vis.book_visible(&book));
    if !exists {
        return Err(ApiError::not_found());
    }
    let scope = vis.map(|vis| {
        store
            .books()
            .map(|books| {
                books
                    .into_iter()
                    .map(|b| b.id)
                    .filter(|id| vis.book_visible(id))
                    .collect::<Vec<_>>()
            })
            .unwrap_or_default()
    });
    let query = PlanQuery {
        books: vec![book],
        include_children: children,
        scope,
    };
    let allowed = |id: &str| vis.is_none_or(|vis| vis.allows(id));
    let plan = plan_visible(store, &query, &allowed)
        .map_err(|err| ApiError::internal(err.to_string()))?;
    if let Some(vis) = vis {
        for item in &plan.items {
            vis.show(&item.note_id);
        }
    }
    Ok(plan_json(&plan))
}

/// The plan as the API words it.
pub(crate) fn plan_json(plan: &Plan) -> Value {
    json!({
        "roles": roles_json(&plan.roles),
        "items": plan.items.iter().map(item_json).collect::<Vec<_>>(),
        "cycles": plan.cycles,
        "truncated": plan.truncated,
    })
}

fn roles_json(roles: &PlanRoles) -> Value {
    let key = |def: &Option<kanso_core::schema::PropertyDef>| def.as_ref().map(|d| d.key.clone());
    let mut out = Map::new();
    for (name, def) in [
        ("start", &roles.start),
        ("end", &roles.end),
        ("priority", &roles.priority),
        ("blockedBy", &roles.blocked_by),
        ("parent", &roles.parent),
        ("milestone", &roles.milestone),
    ] {
        out.insert(name.into(), json!(key(def)));
    }
    out.insert(
        "done".into(),
        match &roles.done {
            Some(done) => json!({"key": done.def.key, "values": done.values}),
            None => Value::Null,
        },
    );
    Value::Object(out)
}

fn date_json(date: &Option<PlanDate>) -> Value {
    let Some(date) = date else {
        return Value::Null;
    };
    json!({
        "date": date.date.iso(),
        "time": date.time.map(|(h, m)| format!("{h:02}:{m:02}")),
        "zone": date.zone,
    })
}

fn dependency_json(dep: &Dependency) -> Value {
    let target = match &dep.target {
        DepTarget::Note(id) => json!({"kind": "note", "noteId": id}),
        DepTarget::Missing(title) => json!({"kind": "missing", "title": title}),
        DepTarget::NotShared => json!({"kind": "notShared"}),
    };
    json!({
        "target": target,
        "title": dep.title,
        "done": dep.done,
        "circular": dep.circular,
    })
}

fn progress_json(progress: &Progress) -> Value {
    json!({
        "done": progress.done,
        "total": progress.total,
        "childNotes": progress.child_notes,
        "tasks": progress.tasks,
    })
}

fn item_json(item: &PlanItem) -> Value {
    json!({
        "noteId": item.note_id,
        "uri": format!(
            "{NOTE_LINK_PREFIX}{}",
            item.note_id.strip_prefix("note:").unwrap_or(&item.note_id)
        ),
        "title": item.title,
        "bookId": item.book_id,
        "locked": item.locked,
        "start": date_json(&item.start),
        "end": date_json(&item.end),
        "priority": item.priority.as_ref().map(|(rank, label)| json!({"rank": rank, "label": label})),
        "milestone": item.milestone,
        "done": item.done,
        "dropped": item.dropped,
        "parent": item.parent,
        "blockedBy": item.blocked_by.iter().map(dependency_json).collect::<Vec<_>>(),
        "blockedByTitles": item.blocked_by.iter().filter(|d| !d.circular && !d.done)
            .filter(|d| !matches!(d.target, DepTarget::Missing(_))).map(|d| d.title.clone())
            .collect::<Vec<_>>(),
        "blocking": item.blocking,
        "blocked": item.blocked,
        "progress": progress_json(&item.progress),
    })
}
