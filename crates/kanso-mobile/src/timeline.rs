//! The Timeline of a notebook (#523): its notes as bars over days, already
//! laid out for the shell to draw, and the writes a drag, a drop or a menu
//! makes.
//!
//! What the plan holds is `kanso_engine::plan`; the rules of the layout
//! (zoom, grouping, the order of rows, arrows, which of them run backwards,
//! what a drag writes) are `kanso_engine::timeline`, the same code the
//! desktop's Timeline draws from. This turns them into rows in pixels and
//! days in numbers, and keeps what is written for Undo.

use std::collections::{HashMap, HashSet};

use kanso_core::dates::Date;
use kanso_core::properties::{self, Value};
use kanso_core::schema::PropertyType;
use kanso_engine::catalogue::book_colors::book_color;
use kanso_engine::plan::{self, DateEdit, DepTarget, PlanItem, PlanQuery};
use kanso_engine::timeline::{
    self as rules, Axis, GroupBy, Layout, Options, RowKind, Zoom, item_span,
};
use kanso_store::Origin;

use crate::boundary::guard;
use crate::errors::KansoError;
use crate::library::Library;
use crate::model::{CardMoved, NoteChange};
use crate::timeline_model::{
    TimelineArrow, TimelineChart, TimelineEdit, TimelineEmpty, TimelineGroup, TimelineGroupChoice,
    TimelinePoint, TimelineRequest, TimelineRow, TimelineRowKind, TimelineTick, TimelineTrayItem,
    TimelineZoom,
};
use crate::undo::Undoable;

/// The most days a screen's width is allowed to ask the axis to cover.
const MAX_MIN_DAYS: u32 = 4000;

impl Library {
    /// The Timeline of notebook `request.book_id` (and the notebooks inside
    /// it, when asked), laid out: the rows in order with their bars, the
    /// header's months and days, the arrows between a note and what it waits
    /// for, and the Unscheduled tray. Locked and dropped notes are left out,
    /// and a locked note's dates are never read.
    pub fn timeline(&self, request: TimelineRequest) -> Result<TimelineChart, KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let book_id = request.book_id.clone();
            let book_name = self.book_name(&book_id)?;
            let plan = plan::plan(
                store,
                &PlanQuery {
                    books: vec![book_id.clone()],
                    include_children: request.include_children,
                    scope: None,
                },
            )?;
            let defs = store.notebook_properties(&book_id)?;

            // What the notebook can be grouped by.
            let mut groups = vec![TimelineGroupChoice {
                group: TimelineGroup::None,
                label: "None".to_owned(),
            }];
            if plan.roles.parent.is_some() {
                groups.push(TimelineGroupChoice {
                    group: TimelineGroup::Parent,
                    label: "Parent".to_owned(),
                });
            }
            if let Some(spec) = store.notebook_board(&book_id)?
                && defs
                    .iter()
                    .any(|d| d.key == spec.by && d.kind == PropertyType::Select)
            {
                groups.push(property_choice(&spec.by));
            }
            for def in defs.iter().filter(|d| d.kind == PropertyType::Person) {
                if !groups.iter().any(|g| match &g.group {
                    TimelineGroup::Property { key } => *key == def.key,
                    _ => false,
                }) {
                    groups.push(property_choice(&def.key));
                }
            }
            // A grouping the notebook no longer offers is dropped.
            let group = if groups.iter().any(|g| g.group == request.group) {
                request.group.clone()
            } else {
                TimelineGroup::None
            };

            // Each note's value of the property it is grouped by.
            let mut values = HashMap::new();
            let mut order = Vec::new();
            if let TimelineGroup::Property { key } = &group {
                order = defs
                    .iter()
                    .find(|d| d.key == *key)
                    .map(|d| d.options.clone())
                    .unwrap_or_default();
                for item in plan.items.iter().filter(|i| !i.locked) {
                    let Some(note) = store.note(&item.note_id)? else {
                        continue;
                    };
                    let props = properties::parse(&note.body);
                    if let Some(value) = properties::get(&props, key) {
                        let text = match value {
                            Value::List(list) => list.first().map(|v| v.text()).unwrap_or_default(),
                            other => other.text(),
                        };
                        values.insert(item.note_id.clone(), text);
                    }
                }
            }

            let by = match &group {
                TimelineGroup::None => GroupBy::None,
                TimelineGroup::Parent => GroupBy::Parent,
                TimelineGroup::Property { key } => GroupBy::Property(key.clone()),
            };
            let collapsed: HashSet<String> = request.collapsed.iter().cloned().collect();
            let none_label = match &group {
                TimelineGroup::Property { key } => format!("No {key}"),
                _ => String::new(),
            };
            let items = &plan.items;
            let layout = rules::layout(
                items,
                &Options {
                    group: &by,
                    collapsed: &collapsed,
                    values: &values,
                    order: &order,
                    none_label: &none_label,
                },
            );
            let zoom = zoom_of(request.zoom);
            let axis = Axis::covering(
                items.iter().filter_map(item_span),
                request.today,
                zoom,
                i64::from(request.min_days.min(MAX_MIN_DAYS)).max(1),
            );
            let arrows = rules::arrows(items, &layout, &axis);

            let colors: HashMap<String, Option<u32>> = store
                .books()?
                .iter()
                .map(|book| (book.id.clone(), book_color(book)))
                .collect();
            let color_of = |item: &PlanItem| colors.get(&item.book_id).copied().flatten();

            let rows = rows_of(&layout, items, &axis, &color_of);
            let tray = rules::unscheduled(items)
                .into_iter()
                .map(|ix| {
                    let item = &items[ix];
                    TimelineTrayItem {
                        note_id: item.note_id.clone(),
                        title: item.title.clone(),
                        priority_rank: item.priority.as_ref().map(|(rank, _)| *rank as u32),
                        priority_label: item.priority.as_ref().map(|(_, label)| label.clone()),
                        color: color_of(item),
                    }
                })
                .collect();
            let has_dates = plan.roles.start.is_some() || plan.roles.end.is_some();
            let empty = layout.rows.is_empty().then_some(if has_dates {
                TimelineEmpty::NoDates
            } else {
                TimelineEmpty::NoRole
            });
            let range = axis.range();
            Ok(TimelineChart {
                book_id,
                book_name,
                zoom: request.zoom,
                px_per_day: axis.px(),
                first_day: axis.first,
                days: axis.days,
                width: axis.width(),
                height: layout.height,
                today: request.today,
                month_ticks: rules::month_ticks(&axis, range.clone())
                    .into_iter()
                    .map(tick_of)
                    .collect(),
                day_ticks: rules::day_ticks(&axis, range, 0)
                    .into_iter()
                    .map(tick_of)
                    .collect(),
                rows,
                arrows: arrows
                    .into_iter()
                    .map(|arrow| TimelineArrow {
                        blocker_id: items[arrow.blocker].note_id.clone(),
                        blocked_id: items[arrow.blocked].note_id.clone(),
                        points: arrow
                            .points
                            .into_iter()
                            .map(|(x, y)| TimelinePoint { x, y })
                            .collect(),
                        conflict: arrow.conflict,
                        warning: arrow.warning,
                    })
                    .collect(),
                tray,
                groups,
                group,
                empty,
                has_dates,
                truncated: plan.truncated,
            })
        })
    }

    /// Changes the dates of note `note_id` as `edit` says, in one write that
    /// keeps the time and zone of each date as the Schedule's drag does.
    /// The sentence for the Undo notice and its ticket come back; the ticket
    /// puts the note back through [`Library::undo`]. [`CardMoved::Unchanged`]
    /// when nothing moved (a drag that ends where it began, a clamp at the
    /// other end), [`CardMoved::Missing`] when the note is gone. A locked
    /// note is [`KansoError::Locked`]; a notebook with neither a start nor
    /// an end property is [`KansoError::Invalid`].
    pub fn move_plan_dates(
        &self,
        note_id: &str,
        edit: TimelineEdit,
    ) -> Result<CardMoved, KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let Some(note) = store.note(note_id)? else {
                return Ok(CardMoved::Missing);
            };
            if store.note_is_locked(note_id)? || store.locked_books()?.contains(&note.book_id) {
                return Err(KansoError::Locked);
            }
            let title = note.title.clone();
            let (edit, words) = match edit {
                TimelineEdit::Move { days } => (DateEdit::Move(days), format!("Moved “{title}”")),
                TimelineEdit::Start { day } => (
                    DateEdit::Start(Date::from_days(day)),
                    format!("Changed the start of “{title}”"),
                ),
                TimelineEdit::End { day } => (
                    DateEdit::End(Date::from_days(day)),
                    format!("Changed the end of “{title}”"),
                ),
                TimelineEdit::Set { day } => {
                    let date = Date::from_days(day);
                    (
                        DateEdit::Set(date),
                        format!("Scheduled “{title}” for {}", date.long_label()),
                    )
                }
                TimelineEdit::Clear => (DateEdit::Clear, format!("Cleared the dates of “{title}”")),
            };
            match plan::move_dates(store, note_id, &edit, kanso_core::now_ms(), Origin::Ui)? {
                Some(undo) => Ok(CardMoved::Changed {
                    message: Some(words),
                    undo: Some(self.keep_undo(Undoable::Property(undo))),
                }),
                None => Ok(CardMoved::Unchanged),
            }
        })
    }

    /// Marks note `note_id` done: the notebook's done value when it has a
    /// done rule, else the status Completed. Takes the same Undo as a move.
    /// [`CardMoved::Unchanged`] for a note that is done already.
    pub fn mark_plan_done(&self, note_id: &str) -> Result<CardMoved, KansoError> {
        guard(|| {
            let store = &self.inner.store;
            let Some(note) = store.note(note_id)? else {
                return Ok(CardMoved::Missing);
            };
            if store.note_is_locked(note_id)? || store.locked_books()?.contains(&note.book_id) {
                return Err(KansoError::Locked);
            }
            if plan::note_plan(store, note_id)?.is_some_and(|item| item.done) {
                return Ok(CardMoved::Unchanged);
            }
            let defs = store.notebook_properties(&note.book_id)?;
            let spec = store.notebook_plan(&note.book_id)?;
            let roles = kanso_core::plan::resolve(spec.as_ref(), &defs);
            let words = format!("Marked “{}” done", note.title);
            if let Some(done) = roles.done.as_ref()
                && let Some(value) = done.values.first()
            {
                let edit = store.set_note_property(
                    note_id,
                    &done.def.key,
                    &Value::Text(value.clone()),
                    kanso_core::now_ms(),
                    Origin::Ui,
                )?;
                if !edit.changed {
                    return Ok(CardMoved::Unchanged);
                }
                return Ok(CardMoved::Changed {
                    message: Some(words),
                    undo: Some(self.keep_undo(Undoable::Moved(edit))),
                });
            }
            let changed = self.change(
                vec![note_id.to_owned()],
                NoteChange::SetStatus {
                    status: "completed".to_owned(),
                },
            )?;
            Ok(if changed.count == 0 {
                CardMoved::Unchanged
            } else {
                CardMoved::Changed {
                    message: Some(words),
                    undo: changed.undo,
                }
            })
        })
    }
}

fn property_choice(key: &str) -> TimelineGroupChoice {
    TimelineGroupChoice {
        group: TimelineGroup::Property {
            key: key.to_owned(),
        },
        label: title_case(key),
    }
}

/// "stage" as "Stage".
fn title_case(key: &str) -> String {
    let mut chars = key.chars();
    match chars.next() {
        Some(first) => first.to_uppercase().chain(chars).collect(),
        None => String::new(),
    }
}

fn zoom_of(zoom: TimelineZoom) -> Zoom {
    match zoom {
        TimelineZoom::Week => Zoom::Week,
        TimelineZoom::Month => Zoom::Month,
        TimelineZoom::Quarter => Zoom::Quarter,
    }
}

fn tick_of(tick: rules::Tick) -> TimelineTick {
    TimelineTick {
        x: tick.x,
        width: tick.width,
        label: tick.label,
        day: tick.day,
        weekend: tick.weekend,
    }
}

/// The notes a note waits for that are not done, by name: what "Blocked by
/// …" lists. A note the reader can't see is named as the plan names it.
fn waiting_on(item: &PlanItem) -> Vec<String> {
    if !item.blocked {
        return Vec::new();
    }
    item.blocked_by
        .iter()
        .filter(|dep| !dep.done && !dep.circular)
        .filter(|dep| !matches!(dep.target, DepTarget::Missing(_)))
        .map(|dep| dep.title.clone())
        .collect()
}

fn rows_of(
    layout: &Layout,
    items: &[PlanItem],
    axis: &Axis,
    color_of: &dyn Fn(&PlanItem) -> Option<u32>,
) -> Vec<TimelineRow> {
    layout
        .rows
        .iter()
        .map(|row| match &row.kind {
            RowKind::Group {
                key,
                label,
                count,
                progress,
                collapsed,
            } => TimelineRow {
                kind: TimelineRowKind::Group,
                y: row.y,
                height: row.height,
                key: key.clone(),
                title: label.clone(),
                group_count: *count as u32,
                group_done: progress.done,
                collapsed: *collapsed,
                depth: 0,
                bracket: false,
                foldable: false,
                fold_count: 0,
                first_day: None,
                last_day: None,
                x: 0.,
                width: 0.,
                priority_rank: None,
                priority_label: None,
                milestone: false,
                done: false,
                blocked: false,
                blocked_by: Vec::new(),
                progress_done: 0,
                progress_total: 0,
                color: None,
                book_id: String::new(),
            },
            RowKind::Item {
                item,
                depth,
                bracket,
                fold,
            } => {
                let note = &items[*item];
                let (x, width) = row.span.map_or((0., 0.), |span| rules::bar_x(axis, span));
                TimelineRow {
                    kind: TimelineRowKind::Note,
                    y: row.y,
                    height: row.height,
                    key: note.note_id.clone(),
                    title: note.title.clone(),
                    group_count: 0,
                    group_done: 0,
                    collapsed: fold.as_ref().is_some_and(|f| f.collapsed),
                    depth: *depth as u32,
                    bracket: *bracket,
                    foldable: fold.is_some(),
                    fold_count: fold.as_ref().map_or(0, |f| f.count as u32),
                    first_day: row.span.map(|s| s.0),
                    last_day: row.span.map(|s| s.1),
                    x,
                    width,
                    priority_rank: note.priority.as_ref().map(|(rank, _)| *rank as u32),
                    priority_label: note.priority.as_ref().map(|(_, label)| label.clone()),
                    milestone: note.milestone,
                    done: note.done,
                    blocked: note.blocked,
                    blocked_by: waiting_on(note),
                    progress_done: note.progress.done,
                    progress_total: note.progress.total,
                    color: color_of(note),
                    book_id: note.book_id.clone(),
                }
            }
        })
        .collect()
}
