//! The Timeline (#523): a notebook's notes, and the notebooks inside it, as
//! bars from start to end over days, over the window like the board. How a
//! day maps to a pixel, which rows there are and where an arrow runs is
//! `timeline_model.rs`; what the notes hold is `kanso_engine::plan`.
//!
//! Dragging a bar's body moves its note's start and end together, dragging
//! an edge changes only that date, and dropping a note from the Unscheduled
//! tray on a day puts its dates there. Every change is one write
//! (`plan::move_dates`) that Cmd-Z puts back in one step. A click selects, a
//! double-click or Return opens the note, and the keys of the catalog
//! (`TimelineView`) move, resize, zoom and group.

use std::collections::{HashMap, HashSet};
use std::sync::Arc;
use std::time::Duration;

use gpui_kit::assets::IconName as Lucide;
use gpui_kit::component::button::{Button, ButtonGroup, ButtonVariants as _};
use gpui_kit::component::checkbox::Checkbox;
use gpui_kit::component::menu::{ContextMenuExt as _, DropdownMenu as _, PopupMenu, PopupMenuItem};
use gpui_kit::component::tooltip::Tooltip;
use gpui_kit::component::{
    Icon, Selectable as _, Sizable as _, StyledExt as _, WindowExt as _, h_flex, v_flex,
};
use gpui_kit::prelude::FluentBuilder as _;
use gpui_kit::*;
use kanso_core::dates::Date;
use kanso_core::model::{NoteStatus, TRASH_BOOK_ID};
use kanso_core::properties::{self, Value};
use kanso_core::schema::PropertyType;
use kanso_core::{DocType, plan as plan_roles};
use kanso_engine::board::{MoveUndo, undo_move};
use kanso_engine::plan::{DateEdit, Plan, PlanDate, PlanItem, PlanQuery, move_dates, plan};
use kanso_store::{Origin, Put, Store, StoreError};
use serde_json::json;

use crate::book_colors::book_color;
use crate::clock::Clock;
use crate::editor::{NoteEditor, rgb_color};
use crate::layout::{BOTTOM_BAND_HEIGHT, TOP_BAND_HEIGHT, inset_after};
use crate::library::{Library, LibraryEvent};
use crate::note_list::quiet_empty;
use crate::plan_chips::tone_colors;
use crate::plan_chips_model::{blocked_tooltip, priority_tone, progress_text};
use crate::tasks_view::writes_held;
use crate::theme::Colors;
use crate::timeline_model::{
    Arrow, Axis, BAND_HEIGHT, GROUP_HEIGHT, Grab, GroupBy, Layout, Nudge, Options, ROW_HEIGHT,
    RowKind, TITLE_WIDTH, Zoom, arrows, bar_x, date_label, day_ticks, drag_edit, dragged_span,
    drop_edit, fill_width, grab_at, item_span, key_edit, layout, month_ticks, step_item,
    unscheduled, visible_rows,
};
use crate::workspace::Workspace;
use crate::zoom::px;

/// How long the library stays still before a shown Timeline is read again.
const RELOAD_DELAY: Duration = Duration::from_millis(150);
/// A bar's height, in its row.
const BAR_HEIGHT: f32 = 20.;
/// The tray's height when it is open.
const TRAY_HEIGHT: f32 = 118.;
/// The bar width under which a note's title is written beside it.
const LABEL_BESIDE: f32 = 96.;

actions!(kanso, [ShowTimeline]);
actions!(
    timeline_view,
    [
        SelectRowUp,
        SelectRowDown,
        MoveBarEarlier,
        MoveBarLater,
        EndEarlier,
        EndLater,
        StartEarlier,
        StartLater,
        ScrollToToday,
        ZoomWeek,
        ZoomMonth,
        ZoomQuarter,
        CycleGroupBy,
        OpenBar,
        CloseTimeline,
        UndoTimelineChange
    ]
);

pub fn bind_keys(cx: &mut App) {
    let context = Some("TimelineView");
    cx.bind_keys([
        KeyBinding::new("up", SelectRowUp, context),
        KeyBinding::new("k", SelectRowUp, context),
        KeyBinding::new("down", SelectRowDown, context),
        KeyBinding::new("j", SelectRowDown, context),
        KeyBinding::new("left", MoveBarEarlier, context),
        KeyBinding::new("right", MoveBarLater, context),
        KeyBinding::new("shift-left", EndEarlier, context),
        KeyBinding::new("shift-right", EndLater, context),
        KeyBinding::new("alt-left", StartEarlier, context),
        KeyBinding::new("alt-right", StartLater, context),
        KeyBinding::new("t", ScrollToToday, context),
        KeyBinding::new("1", ZoomWeek, context),
        KeyBinding::new("2", ZoomMonth, context),
        KeyBinding::new("3", ZoomQuarter, context),
        KeyBinding::new("g", CycleGroupBy, context),
        KeyBinding::new("enter", OpenBar, context),
        KeyBinding::new("escape", CloseTimeline, context),
        KeyBinding::new("secondary-z", UndoTimelineChange, context),
    ]);
}

/// What the Timeline asks of the workspace.
pub enum TimelineEvent {
    /// Open a note, in a new tab or in place.
    Open {
        note_id: String,
        new_tab: bool,
    },
    /// Open Plan settings for a notebook.
    PlanSettings(String),
    Notice(String),
    Close,
}

/// A note dragged from the Unscheduled tray.
#[derive(Clone)]
pub struct DraggedUnscheduled {
    pub note_id: String,
    title: SharedString,
}

impl Render for DraggedUnscheduled {
    fn render(&mut self, _: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let colors = Colors::get(cx);
        div()
            .max_w(px(220.))
            .px(px(10.))
            .py(px(5.))
            .rounded(px(6.))
            .border_1()
            .border_color(Hsla::from(colors.accent).opacity(0.6))
            .bg(colors.elevated)
            .shadow_md()
            .text_size(px(12.5))
            .font_medium()
            .text_color(colors.text)
            .truncate()
            .child(self.title.clone())
    }
}

/// What puts back the last change.
enum Undo {
    /// Dates written: the note as it was.
    Dates(MoveUndo),
    /// A note's status, from what it was.
    Status { note_id: String, was: String },
}

/// The last change, and how to take it back.
struct Last {
    what: String,
    undo: Undo,
    /// The note's dates and `done` as the view showed them, for the
    /// moment before the next read.
    before: Option<Shown1>,
}

/// One note as the view had it before a change.
#[derive(Clone)]
struct Shown1 {
    note_id: String,
    start: Option<PlanDate>,
    end: Option<PlanDate>,
    done: bool,
}

/// A bar being dragged.
struct Drag {
    item: usize,
    note_id: String,
    grab: Grab,
    /// The bar's days when it was taken.
    span: (i64, i64),
    /// The day under the pointer when it was taken.
    origin: i64,
    /// Whole days moved.
    delta: i64,
}

/// What a read of the plan brings.
struct Read {
    plan: Plan,
    /// Each note's value of the property grouped by.
    values: HashMap<String, String>,
    /// That property's options in order.
    order: Vec<String>,
    /// What the notes can be grouped by, with the words for each.
    choices: Vec<(GroupBy, String)>,
}

/// What is laid out from a read.
#[derive(Default)]
struct Shown {
    layout: Layout,
    axis: Option<Axis>,
    arrows: Vec<Arrow>,
    tray: Vec<usize>,
}

/// Which empty state a Timeline with no bars shows.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum Empty {
    /// The notebook has neither a start nor an end property.
    NoRole,
    /// It has, and no note has a date yet.
    NoDates,
}

pub struct TimelineView {
    library: Entity<Library>,
    editor: Entity<NoteEditor>,
    store: Arc<Store>,
    /// The notebook the Timeline is of; none for all of them.
    pub(crate) book: Option<String>,
    pub(crate) include_children: bool,
    pub(crate) zoom: Zoom,
    pub(crate) group: GroupBy,
    read: Option<Read>,
    shown: Shown,
    pub(crate) collapsed: HashSet<String>,
    pub(crate) tray_open: bool,
    /// The note the keyboard is on.
    pub(crate) selected: Option<String>,
    drag: Option<Drag>,
    last: Option<Last>,
    today: Date,
    week_start: usize,
    scroll: ScrollHandle,
    tray_scroll: ScrollHandle,
    /// Scroll to today when the next read arrives.
    to_today: bool,
    /// Drawn on screen: only then is it read again on changes.
    pub visible: bool,
    generation: u64,
    focus: FocusHandle,
    reload_task: Option<Task<()>>,
    _subscriptions: Vec<Subscription>,
}

impl EventEmitter<TimelineEvent> for TimelineView {}

impl Focusable for TimelineView {
    fn focus_handle(&self, _: &App) -> FocusHandle {
        self.focus.clone()
    }
}

impl TimelineView {
    pub fn new(
        library: Entity<Library>,
        editor: Entity<NoteEditor>,
        cx: &mut Context<Self>,
    ) -> Self {
        let store = library.read(cx).store.clone();
        let subscriptions = vec![cx.subscribe(&library, |this, _, event, cx| {
            if let LibraryEvent::Changed(change) = event
                && this.visible
                && this.drag.is_none()
                && (change.id.starts_with("note:") || change.id.starts_with("book:"))
            {
                this.reload_soon(cx);
            }
        })];
        let today = crate::journal::now(cx).date;
        TimelineView {
            library,
            editor,
            store,
            book: None,
            include_children: true,
            zoom: Zoom::Week,
            group: GroupBy::None,
            read: None,
            shown: Shown::default(),
            collapsed: HashSet::new(),
            tray_open: false,
            selected: None,
            drag: None,
            last: None,
            today,
            week_start: crate::calendar::system_week_start(),
            scroll: ScrollHandle::new(),
            tray_scroll: ScrollHandle::new(),
            to_today: true,
            visible: false,
            generation: 0,
            focus: cx.focus_handle(),
            reload_task: None,
            _subscriptions: subscriptions,
        }
    }

    /// Opens the Timeline of `book` (all notebooks when none), on today.
    pub fn show(&mut self, book: Option<String>, cx: &mut Context<Self>) {
        self.today = crate::journal::now(cx).date;
        if self.book != book {
            self.book = book;
            self.group = GroupBy::None;
            self.collapsed.clear();
            self.selected = None;
            self.last = None;
            self.read = None;
        }
        self.to_today = true;
        self.visible = true;
        self.reload(cx);
    }

    fn reload_soon(&mut self, cx: &mut Context<Self>) {
        self.reload_task = Some(cx.spawn(async move |this, cx| {
            cx.background_executor().timer(RELOAD_DELAY).await;
            this.update(cx, |this, cx| this.reload(cx)).ok();
        }));
    }

    /// Reads the plan again, off the main thread.
    pub fn reload(&mut self, cx: &mut Context<Self>) {
        self.generation += 1;
        let generation = self.generation;
        let (store, book, children, group) = (
            self.store.clone(),
            self.book.clone(),
            self.include_children,
            self.group.clone(),
        );
        let task = cx
            .background_executor()
            .spawn(async move { read_timeline(&store, book.as_deref(), children, &group) });
        self.reload_task = Some(cx.spawn(async move |this, cx| {
            let found = task.await;
            this.update(cx, |this, cx| {
                if this.generation != generation {
                    return;
                }
                match found {
                    Ok(read) => this.set_read(read),
                    Err(err) => cx.emit(TimelineEvent::Notice(format!(
                        "Couldn't read the Timeline: {err}"
                    ))),
                }
                cx.notify();
            })
            .ok();
        }));
    }

    /// Reads the plan now, on this thread: for tests and snapshots.
    #[cfg(test)]
    pub fn reload_now(&mut self, cx: &mut Context<Self>) {
        self.generation += 1;
        if let Ok(read) = read_timeline(
            &self.store,
            self.book.as_deref(),
            self.include_children,
            &self.group,
        ) {
            self.set_read(read);
        }
        cx.notify();
    }

    fn set_read(&mut self, read: Read) {
        // A grouping the notebook no longer offers is dropped.
        if !read.choices.iter().any(|(by, _)| *by == self.group) {
            self.group = GroupBy::None;
        }
        self.read = Some(read);
        self.rebuild(None);
    }

    /// Lays the rows, the axis and the arrows out again from what was read.
    /// `keep` is the day the left edge should stay on, when the zoom changed.
    fn rebuild(&mut self, keep: Option<i64>) {
        let Some(read) = &self.read else { return };
        let items = &read.plan.items;
        let none = String::new();
        let key_label = match &self.group {
            GroupBy::Property(key) => format!("No {key}"),
            _ => none,
        };
        let rows = layout(
            items,
            &Options {
                group: &self.group,
                collapsed: &self.collapsed,
                values: &read.values,
                order: &read.order,
                none_label: &key_label,
            },
        );
        let width = self.viewport().0;
        let min_days = (width / self.zoom.px_per_day()).ceil() as i64 + 1;
        let axis = Axis::covering(
            items.iter().filter_map(item_span),
            self.today.to_days(),
            self.zoom,
            min_days,
        );
        self.shown = Shown {
            arrows: arrows(items, &rows, &axis),
            tray: unscheduled(items),
            axis: Some(axis),
            layout: rows,
        };
        if let Some(day) = keep {
            self.scroll_to_day(day, 0.);
        } else if std::mem::take(&mut self.to_today) {
            let (width, _) = self.viewport();
            self.scroll_to_day(self.today.to_days(), width / 5.);
        }
        self.clamp_scroll();
    }

    /// The chart's size on screen, with a size to lay out for before the
    /// first draw.
    fn viewport(&self) -> (f32, f32) {
        let size = self.scroll.bounds().size;
        let (w, h) = (f32::from(size.width), f32::from(size.height));
        (if w > 1. { w } else { 900. }, if h > 1. { h } else { 520. })
    }

    fn clamp_scroll(&self) {
        let Some(axis) = self.shown.axis else { return };
        let (w, h) = self.viewport();
        let max_x = (axis.width() - w).max(0.);
        let max_y = (self.shown.layout.height - h).max(0.);
        let offset = self.scroll.offset();
        let x = f32::from(offset.x).clamp(-max_x, 0.);
        let y = f32::from(offset.y).clamp(-max_y, 0.);
        if x != f32::from(offset.x) || y != f32::from(offset.y) {
            self.scroll.set_offset(point(px(x), px(y)));
        }
    }

    /// Scrolls so `day` is `inset` px from the chart's left edge.
    fn scroll_to_day(&self, day: i64, inset: f32) {
        let Some(axis) = self.shown.axis else { return };
        let x = (axis.x_of(day) - inset).max(0.);
        let y = self.scroll.offset().y;
        self.scroll.set_offset(point(px(-x), y));
    }

    pub(crate) fn scroll_to_today(&mut self, cx: &mut Context<Self>) {
        self.today = crate::journal::now(cx).date;
        let (width, _) = self.viewport();
        self.scroll_to_day(self.today.to_days(), width / 5.);
        self.clamp_scroll();
        cx.notify();
    }

    // MARK: Looking

    pub(crate) fn set_zoom(&mut self, zoom: Zoom, cx: &mut Context<Self>) {
        if self.zoom == zoom {
            return;
        }
        let keep = self.shown.axis.map(|axis| {
            let left = -f32::from(self.scroll.offset().x);
            axis.day_at(left.max(0.))
        });
        self.zoom = zoom;
        self.rebuild(keep);
        cx.notify();
    }

    pub(crate) fn set_group(&mut self, group: GroupBy, cx: &mut Context<Self>) {
        if self.group != group {
            self.group = group;
            // Grouping by a property needs each note's value.
            self.reload(cx);
            self.rebuild(None);
            cx.notify();
        }
    }

    fn cycle_group(&mut self, cx: &mut Context<Self>) {
        let Some(read) = &self.read else { return };
        let choices: Vec<GroupBy> = read.choices.iter().map(|(by, _)| by.clone()).collect();
        let next = self.group.cycled(&choices);
        self.set_group(next, cx);
    }

    pub(crate) fn set_children(&mut self, on: bool, cx: &mut Context<Self>) {
        if self.include_children != on {
            self.include_children = on;
            self.reload(cx);
            cx.notify();
        }
    }

    pub(crate) fn toggle_tray(&mut self, cx: &mut Context<Self>) {
        self.tray_open = !self.tray_open;
        cx.notify();
    }

    pub(crate) fn toggle_fold(&mut self, key: &str, cx: &mut Context<Self>) {
        if !self.collapsed.remove(key) {
            self.collapsed.insert(key.to_owned());
        }
        self.rebuild(None);
        cx.notify();
    }

    // MARK: Reading the state, for the keys, the tests and the drawing

    pub(crate) fn items(&self) -> &[PlanItem] {
        self.read.as_ref().map_or(&[], |read| &read.plan.items)
    }

    /// The note's index among the plan's.
    pub(crate) fn item_ix(&self, note_id: &str) -> Option<usize> {
        self.items().iter().position(|item| item.note_id == note_id)
    }

    /// The days a note's bar covers on screen.
    #[cfg(test)]
    pub(crate) fn span_of(&self, note_id: &str) -> Option<(i64, i64)> {
        let ix = self.item_ix(note_id)?;
        let row = *self.shown.layout.row_of.get(&ix)?;
        self.shown.layout.rows[row].span
    }

    /// The notes in the Unscheduled tray, in order.
    #[cfg(test)]
    pub(crate) fn tray_ids(&self) -> Vec<String> {
        let items = self.items();
        self.shown
            .tray
            .iter()
            .map(|&ix| items[ix].note_id.clone())
            .collect()
    }

    #[cfg(test)]
    pub(crate) fn row_count(&self) -> usize {
        self.shown.layout.rows.len()
    }

    #[cfg(test)]
    pub(crate) fn mark_truncated(&mut self) {
        if let Some(read) = &mut self.read {
            read.plan.truncated = true;
        }
    }

    #[cfg(test)]
    pub(crate) fn arrow_count(&self) -> usize {
        self.shown.arrows.len()
    }

    #[cfg(test)]
    pub(crate) fn red_arrows(&self) -> Vec<String> {
        self.shown
            .arrows
            .iter()
            .filter_map(|arrow| arrow.warning.clone())
            .collect()
    }

    pub(crate) fn truncated(&self) -> bool {
        self.read.as_ref().is_some_and(|read| read.plan.truncated)
    }

    /// Which empty state shows, if the Timeline has no bars.
    pub(crate) fn empty(&self) -> Option<Empty> {
        let read = self.read.as_ref()?;
        if !self.shown.layout.rows.is_empty() {
            return None;
        }
        Some(
            if read.plan.roles.start.is_none() && read.plan.roles.end.is_none() {
                Empty::NoRole
            } else {
                Empty::NoDates
            },
        )
    }

    fn selected_ix(&self) -> Option<usize> {
        self.selected.as_deref().and_then(|id| self.item_ix(id))
    }

    /// The days of the selected note's own bar; none for a bracket over its
    /// children, which has no dates of its own to move.
    fn selected_span(&self) -> Option<(String, (i64, i64))> {
        let ix = self.selected_ix()?;
        let row = &self.shown.layout.rows[*self.shown.layout.row_of.get(&ix)?];
        match row.kind {
            RowKind::Item { bracket: true, .. } => None,
            _ => Some((self.items()[ix].note_id.clone(), row.span?)),
        }
    }

    // MARK: Selecting

    pub(crate) fn select(&mut self, note_id: Option<String>, cx: &mut Context<Self>) {
        self.selected = note_id;
        cx.notify();
    }

    pub(crate) fn step_selected(&mut self, delta: isize, cx: &mut Context<Self>) {
        let at = self.selected_ix();
        let Some(next) = step_item(&self.shown.layout, at, delta) else {
            return;
        };
        self.selected = Some(self.items()[next].note_id.clone());
        self.reveal_row(next);
        cx.notify();
    }

    /// Scrolls the chart so note `ix`'s row is in view.
    fn reveal_row(&self, ix: usize) {
        let Some(&row) = self.shown.layout.row_of.get(&ix) else {
            return;
        };
        let row = &self.shown.layout.rows[row];
        let (_, height) = self.viewport();
        let offset = self.scroll.offset();
        let top = -f32::from(offset.y);
        let y = if row.y < top {
            row.y
        } else if row.y + row.height > top + height {
            row.y + row.height - height
        } else {
            return;
        };
        self.scroll.set_offset(point(offset.x, px(-y.max(0.))));
    }

    fn open_selected(&mut self, cx: &mut Context<Self>) {
        let id = self
            .selected
            .clone()
            .or_else(|| self.items().first().map(|i| i.note_id.clone()));
        if let Some(note_id) = id {
            cx.emit(TimelineEvent::Open {
                note_id,
                new_tab: false,
            });
        }
    }

    fn open_note(&mut self, note_id: &str, new_tab: bool, cx: &mut Context<Self>) {
        cx.emit(TimelineEvent::Open {
            note_id: note_id.to_owned(),
            new_tab,
        });
    }

    // MARK: Changing things

    fn notice(&self, message: impl Into<String>, cx: &mut Context<Self>) {
        cx.emit(TimelineEvent::Notice(message.into()));
    }

    fn can_write(&self, cx: &mut Context<Self>) -> bool {
        if writes_held(cx) {
            self.notice(
                "The Timeline can't be changed while the library is being replaced.",
                cx,
            );
            return false;
        }
        // The note's unsaved typing is saved first, so the write goes on top.
        self.editor.update(cx, |editor, cx| editor.flush(cx));
        true
    }

    /// Changes what the view shows of note `id` at once, until the next
    /// read says what the library holds.
    fn patch(&mut self, id: &str, change: impl FnOnce(&mut PlanItem)) {
        if let Some(read) = &mut self.read
            && let Some(item) = read.plan.items.iter_mut().find(|i| i.note_id == id)
        {
            change(item);
        }
        self.rebuild(None);
    }

    /// Writes `edit` to note `id` and shows it, taking `words` as what the
    /// change was.
    pub(crate) fn write_dates(
        &mut self,
        id: &str,
        edit: DateEdit,
        words: String,
        cx: &mut Context<Self>,
    ) {
        if !self.can_write(cx) {
            return;
        }
        let Some(ix) = self.item_ix(id) else { return };
        let was = Shown1 {
            note_id: id.to_owned(),
            start: self.items()[ix].start.clone(),
            end: self.items()[ix].end.clone(),
            done: self.items()[ix].done,
        };
        let now_ms = Clock::now_ms(cx);
        match move_dates(&self.store, id, &edit, now_ms, Origin::Ui) {
            Ok(Some(undo)) => {
                self.last = Some(Last {
                    what: words,
                    undo: Undo::Dates(undo),
                    before: Some(was),
                });
                self.patch(id, |item| apply_edit(item, &edit));
            }
            Ok(None) => {}
            Err(StoreError::Invalid(message)) => self.notice(message, cx),
            Err(err) => self.notice(format!("Couldn't change the dates: {err}"), cx),
        }
        self.reload(cx);
        cx.notify();
    }

    /// Moves the selected bar as a key says.
    fn nudge(&mut self, nudge: Nudge, cx: &mut Context<Self>) {
        let Some((id, span)) = self.selected_span() else {
            return;
        };
        let Some(edit) = key_edit(span, nudge) else {
            return;
        };
        let title = self.title_of(&id);
        let words = match nudge {
            Nudge::Move(_) => format!("Moved “{title}”"),
            Nudge::End(_) => format!("Changed the end of “{title}”"),
            Nudge::Start(_) => format!("Changed the start of “{title}”"),
        };
        self.write_dates(&id, edit, words, cx);
    }

    fn title_of(&self, id: &str) -> String {
        self.item_ix(id)
            .map(|ix| self.items()[ix].title.clone())
            .unwrap_or_default()
    }

    /// A note from the tray was dropped on `day`.
    pub(crate) fn drop_on(&mut self, note_id: &str, day: i64, cx: &mut Context<Self>) {
        let title = self.title_of(note_id);
        let nice = Date::from_days(day).long_label();
        self.write_dates(
            note_id,
            drop_edit(day),
            format!("Scheduled “{title}” for {nice}"),
            cx,
        );
    }

    /// Context menu: "Clear dates".
    pub(crate) fn clear_dates(&mut self, id: &str, cx: &mut Context<Self>) {
        let title = self.title_of(id);
        self.write_dates(
            id,
            DateEdit::Clear,
            format!("Cleared the dates of “{title}”"),
            cx,
        );
    }

    /// Context menu: "Mark done" sets the notebook's done value, or the
    /// note's status Completed when it has no done rule.
    pub(crate) fn mark_done(&mut self, id: &str, cx: &mut Context<Self>) {
        if !self.can_write(cx) {
            return;
        }
        let Some(ix) = self.item_ix(id) else { return };
        let item = self.items()[ix].clone();
        if item.locked || item.done {
            return;
        }
        let now_ms = Clock::now_ms(cx);
        let title = item.title.clone();
        let result = (|| -> Result<Option<Undo>, StoreError> {
            let defs = self.store.notebook_properties(&item.book_id)?;
            let spec = self.store.notebook_plan(&item.book_id)?;
            let roles = plan_roles::resolve(spec.as_ref(), &defs);
            if let Some(done) = roles.done.as_ref()
                && let Some(value) = done.values.first()
            {
                let edit = self.store.set_note_property(
                    id,
                    &done.def.key,
                    &Value::Text(value.clone()),
                    now_ms,
                    Origin::Ui,
                )?;
                return Ok(edit.changed.then_some(Undo::Dates(MoveUndo { edit })));
            }
            let note = self.store.note(id)?.ok_or(StoreError::NotFound)?;
            self.store.put(
                DocType::Note,
                json!({"_id": id, "status": NoteStatus::Completed.as_str()}),
                Put::Merge,
                Origin::Ui,
            )?;
            Ok(Some(Undo::Status {
                note_id: id.to_owned(),
                was: note.status.as_str().to_owned(),
            }))
        })();
        match result {
            Ok(Some(undo)) => {
                self.last = Some(Last {
                    what: format!("Marked “{title}” done"),
                    undo,
                    before: Some(Shown1 {
                        note_id: id.to_owned(),
                        start: item.start.clone(),
                        end: item.end.clone(),
                        done: false,
                    }),
                });
                self.patch(id, |item| item.done = true);
            }
            Ok(None) => {}
            Err(err) => self.notice(format!("Couldn't mark it done: {err}"), cx),
        }
        self.reload(cx);
        cx.notify();
    }

    /// Takes the last change back. `true` when there was one.
    pub fn undo(&mut self, cx: &mut Context<Self>) -> bool {
        let Some(last) = self.last.take() else {
            return false;
        };
        if !self.can_write(cx) {
            return true;
        }
        let done = match &last.undo {
            Undo::Dates(undo) => undo_move(&self.store, undo).map_err(|e| e.to_string()),
            Undo::Status { note_id, was } => self
                .store
                .put(
                    DocType::Note,
                    json!({"_id": note_id, "status": was}),
                    Put::Merge,
                    Origin::Ui,
                )
                .map(|_| true)
                .map_err(|e| e.to_string()),
        };
        match done {
            Ok(true) => {
                if let Some(before) = last.before {
                    self.patch(&before.note_id.clone(), |item| {
                        item.start = before.start;
                        item.end = before.end;
                        item.done = before.done;
                    });
                }
            }
            Ok(false) => self.notice("That changed since, so it was left as it is.", cx),
            Err(err) => self.notice(format!("Couldn't undo: {err}"), cx),
        }
        self.reload(cx);
        cx.notify();
        true
    }

    // MARK: Dragging

    /// The chart's x under `position`, from the start of the days.
    fn content_x(&self, position: Point<Pixels>) -> f32 {
        let bounds = self.scroll.bounds();
        f32::from(position.x - bounds.origin.x) - f32::from(self.scroll.offset().x)
    }

    /// The day under `position`.
    pub(crate) fn day_under(&self, position: Point<Pixels>) -> Option<i64> {
        Some(self.shown.axis?.day_at(self.content_x(position)))
    }

    /// A press on note `ix`'s bar: selects it and takes hold of what is
    /// under the pointer; a second click opens the note.
    fn press_bar(
        &mut self,
        ix: usize,
        event: &MouseDownEvent,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        window.focus(&self.focus, cx);
        let Some(&row) = self.shown.layout.row_of.get(&ix) else {
            return;
        };
        let (Some(axis), Some(span)) = (self.shown.axis, self.shown.layout.rows[row].span) else {
            return;
        };
        let id = self.items()[ix].note_id.clone();
        self.selected = Some(id.clone());
        cx.stop_propagation();
        if event.click_count >= 2 {
            self.drag = None;
            self.open_note(&id, false, cx);
            return;
        }
        let bracket = matches!(
            self.shown.layout.rows[row].kind,
            RowKind::Item { bracket: true, .. }
        );
        let x = self.content_x(event.position);
        let (left, width) = bar_x(&axis, span);
        let milestone = self.items()[ix].milestone;
        let grab = if milestone {
            Grab::Body
        } else {
            grab_at(x - left, width)
        };
        if !bracket {
            self.drag = Some(Drag {
                item: ix,
                note_id: id,
                grab,
                span,
                origin: axis.day_at(x),
                delta: 0,
            });
        }
        cx.notify();
    }

    fn drag_to(&mut self, event: &MouseMoveEvent, cx: &mut Context<Self>) {
        if self.drag.is_none() {
            return;
        }
        if event.pressed_button != Some(MouseButton::Left) {
            self.cancel_drag(cx);
            return;
        }
        let Some(axis) = self.shown.axis else { return };
        let day = axis.day_at(self.content_x(event.position));
        let Some(drag) = &mut self.drag else { return };
        let delta = day - drag.origin;
        if delta == drag.delta {
            return;
        }
        drag.delta = delta;
        self.preview();
        cx.notify();
    }

    /// Draws the dragged bar where it would land, and its arrows with it.
    fn preview(&mut self) {
        let (Some(drag), Some(read), Some(axis)) = (&self.drag, &self.read, self.shown.axis) else {
            return;
        };
        let Some(&row) = self.shown.layout.row_of.get(&drag.item) else {
            return;
        };
        self.shown.layout.rows[row].span = Some(dragged_span(drag.span, drag.grab, drag.delta));
        self.shown.arrows = arrows(&read.plan.items, &self.shown.layout, &axis);
    }

    fn cancel_drag(&mut self, cx: &mut Context<Self>) {
        if self.drag.take().is_some() {
            self.rebuild(None);
            cx.notify();
        }
    }

    fn release(&mut self, cx: &mut Context<Self>) {
        let Some(drag) = self.drag.take() else { return };
        let Some(edit) = drag_edit(drag.span, drag.grab, drag.delta) else {
            self.rebuild(None);
            cx.notify();
            return;
        };
        let title = self.title_of(&drag.note_id);
        let words = match drag.grab {
            Grab::Body => format!("Moved “{title}”"),
            Grab::Start => format!("Changed the start of “{title}”"),
            Grab::End => format!("Changed the end of “{title}”"),
        };
        self.write_dates(&drag.note_id, edit, words, cx);
    }

    /// The Timeline of a note's tooltip: its dates, priority and what it
    /// waits for.
    fn bar_tooltip(&self, item: &PlanItem) -> String {
        let mut text = item.title.clone();
        let day = |d: &Option<PlanDate>| d.as_ref().map(|d| date_label(d.date));
        match (day(&item.start), day(&item.end)) {
            (Some(s), Some(e)) if s != e => text.push_str(&format!(" · {s} – {e}")),
            (Some(d), _) | (None, Some(d)) => text.push_str(&format!(" · {d}")),
            (None, None) => {}
        }
        if let Some((_, label)) = &item.priority {
            text.push_str(&format!(" · {label}"));
        }
        if item.blocked {
            let titles: Vec<String> = item
                .blocked_by
                .iter()
                .filter(|dep| !dep.done && !dep.circular)
                .map(|dep| dep.title.clone())
                .collect();
            text.push_str(&format!(" · {}", blocked_tooltip(&titles)));
        }
        if item.progress.total > 0 {
            text.push_str(&format!(" · {}", progress_text(item.progress)));
        }
        text
    }
}

/// Reads the plan the Timeline shows, with each note's value of the property
/// it is grouped by, and what it can be grouped by.
fn read_timeline(
    store: &Store,
    book: Option<&str>,
    children: bool,
    group: &GroupBy,
) -> Result<Read, StoreError> {
    let books = match book {
        Some(id) => vec![id.to_owned()],
        None => store
            .books()?
            .into_iter()
            .filter(|b| b.parent_book_id.is_none() && b.id != TRASH_BOOK_ID)
            .map(|b| b.id)
            .collect(),
    };
    // A plan of all notebooks takes the notebooks inside as themselves.
    let include_children = children && book.is_some();
    let plan = plan(
        store,
        &PlanQuery {
            books,
            include_children,
            scope: None,
        },
    )?;
    let defs = match book {
        Some(id) => store.notebook_properties(id)?,
        None => Vec::new(),
    };
    let mut choices = vec![(GroupBy::None, "None".to_owned())];
    if plan.roles.parent.is_some() {
        choices.push((GroupBy::Parent, "Parent".to_owned()));
    }
    let board_key = match book {
        Some(id) => store.notebook_board(id)?.map(|spec| spec.by),
        None => None,
    };
    if let Some(key) = board_key
        && defs
            .iter()
            .any(|d| d.key == key && d.kind == PropertyType::Select)
    {
        choices.push((GroupBy::Property(key.clone()), title_case(&key)));
    }
    for def in defs.iter().filter(|d| d.kind == PropertyType::Person) {
        let by = GroupBy::Property(def.key.clone());
        if !choices.iter().any(|(c, _)| *c == by) {
            choices.push((by, title_case(&def.key)));
        }
    }
    let mut values = HashMap::new();
    let mut order = Vec::new();
    if let GroupBy::Property(key) = group {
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
                    Value::List(items) => items.first().map(|v| v.text()).unwrap_or_default(),
                    other => other.text(),
                };
                values.insert(item.note_id.clone(), text);
            }
        }
    }
    Ok(Read {
        plan,
        values,
        order,
        choices,
    })
}

/// "stage" as "Stage".
fn title_case(key: &str) -> String {
    let mut chars = key.chars();
    match chars.next() {
        Some(first) => first.to_uppercase().chain(chars).collect(),
        None => String::new(),
    }
}

/// What `edit` leaves a note's dates as in the view, before the library is
/// read again: the days it names, with no time or zone.
fn apply_edit(item: &mut PlanItem, edit: &DateEdit) {
    let plain = |date: Date| PlanDate {
        date,
        time: None,
        zone: None,
    };
    let shift = |d: &mut Option<PlanDate>, days: i64| {
        if let Some(d) = d {
            d.date = d.date.add_days(days);
        }
    };
    match edit {
        DateEdit::Move(days) => {
            shift(&mut item.start, *days);
            shift(&mut item.end, *days);
        }
        DateEdit::Start(day) => item.start = Some(plain(*day)),
        DateEdit::End(day) => item.end = Some(plain(*day)),
        DateEdit::Set(day) => {
            item.start = Some(plain(*day));
            item.end = Some(plain(*day));
        }
        DateEdit::Clear => {
            item.start = None;
            item.end = None;
        }
    }
}

// MARK: Drawing

impl TimelineView {
    /// The colour of a note's bar: its notebook's, else the accent.
    fn bar_colour(&self, item: &PlanItem, colors: &Colors, cx: &App) -> Hsla {
        self.library
            .read(cx)
            .book(&item.book_id)
            .and_then(book_color)
            .map_or(Hsla::from(colors.accent), rgb_color)
    }

    fn render_toolbar(&self, window: &Window, cx: &mut Context<Self>) -> impl IntoElement {
        let colors = Colors::get(cx);
        let library = self.library.read(cx);
        let place = match &self.book {
            Some(id) => library
                .book(id)
                .map_or("Notebook".into(), |b| b.name.clone()),
            None => "All notebooks".to_owned(),
        };
        let count = crate::text_stats::plural(
            self.shown
                .layout
                .rows
                .iter()
                .filter(|r| r.item().is_some())
                .count(),
            "note",
            "notes",
        );
        let zooms = ButtonGroup::new("timeline-zoom")
            .outline()
            .small()
            .children(Zoom::ALL.into_iter().map(|zoom| {
                Button::new(SharedString::from(format!(
                    "timeline-zoom-{}",
                    zoom.label()
                )))
                .label(zoom.label())
                .selected(self.zoom == zoom)
            }))
            .on_click(cx.listener(|this, clicked: &Vec<usize>, _, cx| {
                if let Some(&at) = clicked.first() {
                    this.set_zoom(Zoom::ALL[at.min(2)], cx);
                }
            }));
        let view = cx.entity();
        let choices: Vec<(GroupBy, String)> = self
            .read
            .as_ref()
            .map(|read| read.choices.clone())
            .unwrap_or_default();
        let current = self.group.clone();
        let group_label = choices
            .iter()
            .find(|(by, _)| *by == current)
            .map_or("None".to_owned(), |(_, label)| label.clone());
        let group_by = Button::new("timeline-group-by")
            .outline()
            .small()
            .label(format!("Group by: {group_label}"))
            .dropdown_caret(true)
            .tooltip("Group by (G)")
            .debug_selector(|| "timeline-group-by".into())
            .dropdown_menu_with_anchor(Anchor::TopRight, move |menu, _, _| {
                choices.iter().fold(menu, |menu, (by, label)| {
                    let (view, by_value) = (view.clone(), by.clone());
                    menu.item(
                        PopupMenuItem::new(label.clone())
                            .checked(*by == current)
                            .on_click(move |_, _, cx| {
                                let by = by_value.clone();
                                view.update(cx, |view, cx| view.set_group(by, cx))
                            }),
                    )
                })
            });
        let settings = self.book.clone().map(|book| {
            let view = cx.entity();
            Button::new("timeline-more")
                .ghost()
                .small()
                .icon(Lucide::Ellipsis)
                .tooltip("Plan settings")
                .debug_selector(|| "timeline-more".into())
                .dropdown_menu_with_anchor(Anchor::TopRight, move |menu, _, _| {
                    let (view, book) = (view.clone(), book.clone());
                    menu.item(
                        PopupMenuItem::new("Plan settings…").on_click(move |_, _, cx| {
                            let book = book.clone();
                            view.update(cx, |_, cx| cx.emit(TimelineEvent::PlanSettings(book)))
                        }),
                    )
                })
        });
        let children = self.book.is_some().then(|| {
            Checkbox::new("timeline-children")
                .label("Include notebooks inside")
                .checked(self.include_children)
                .on_click(
                    cx.listener(|this, checked: &bool, _, cx| this.set_children(*checked, cx)),
                )
        });
        h_flex()
            .h(px(TOP_BAND_HEIGHT))
            .flex_none()
            .pl(px(inset_after(0., window.is_fullscreen())))
            .pr(px(12.))
            .gap(px(10.))
            .border_b_1()
            .border_color(colors.divider)
            .bg(colors.list)
            .child(
                div()
                    .text_size(px(14.))
                    .font_medium()
                    .text_color(colors.text)
                    .child("Timeline"),
            )
            .child(
                div()
                    .min_w_0()
                    .flex_shrink(1000.)
                    .truncate()
                    .text_size(px(12.5))
                    .text_color(colors.text_muted)
                    .child(format!("{place} · {count}")),
            )
            .child(div().flex_1())
            .children(children)
            .child(
                Button::new("timeline-today")
                    .ghost()
                    .small()
                    .label("Today")
                    .tooltip("Scroll to today (T)")
                    .debug_selector(|| "timeline-today".into())
                    .on_click(cx.listener(|this, _, _, cx| this.scroll_to_today(cx))),
            )
            .child(zooms)
            .child(group_by)
            .children(settings)
            .child(
                Button::new("timeline-close")
                    .ghost()
                    .small()
                    .icon(Lucide::Close)
                    .tooltip("Close (Esc)")
                    .debug_selector(|| "timeline-close".into())
                    .on_click(cx.listener(|_, _, _, cx| cx.emit(TimelineEvent::Close))),
            )
    }

    /// The months and days over the chart, as wide as the chart and moved
    /// with it.
    fn render_header(&self, cx: &mut Context<Self>) -> AnyElement {
        let colors = Colors::get(cx);
        let Some(axis) = self.shown.axis else {
            return div().into_any_element();
        };
        let offset = self.scroll.offset();
        let (left, (width, _)) = (-f32::from(offset.x), self.viewport());
        let days = axis.visible_days(left - 160., width + 320.);
        let today_x = axis.x_of(self.today.to_days());
        let months = month_ticks(&axis, days.clone());
        let ticks = day_ticks(&axis, days, self.week_start);
        let band = |top: f32, ticks: Vec<crate::timeline_model::Tick>, small: bool| {
            ticks.into_iter().map(move |tick| {
                div()
                    .absolute()
                    .top(px(top))
                    .left(px(tick.x))
                    .w(px(tick.width))
                    .h(px(BAND_HEIGHT))
                    .px(px(6.))
                    .flex()
                    .items_center()
                    .border_l_1()
                    .border_color(colors.divider)
                    .text_size(px(if small { 11. } else { 11.5 }))
                    .when(!small, |el| el.font_medium())
                    .text_color(if tick.weekend {
                        colors.text_muted
                    } else if small {
                        colors.text_secondary
                    } else {
                        colors.text
                    })
                    .overflow_hidden()
                    .whitespace_nowrap()
                    .child(tick.label)
            })
        };
        div()
            .relative()
            .flex_1()
            .min_w_0()
            .h(px(BAND_HEIGHT * 2.))
            .overflow_hidden()
            .bg(colors.editor)
            .child(
                div()
                    .absolute()
                    .top_0()
                    .left(px(-left))
                    .w(px(axis.width()))
                    .h_full()
                    .children(band(0., months, false))
                    .children(band(BAND_HEIGHT, ticks, true))
                    .child(
                        div()
                            .absolute()
                            .top(px(BAND_HEIGHT))
                            .left(px(today_x + axis.px() / 2. - 20.))
                            .w(px(40.))
                            .h(px(BAND_HEIGHT))
                            .flex()
                            .items_center()
                            .justify_center()
                            .rounded(px(4.))
                            .bg(colors.accent)
                            .text_size(px(11.))
                            .font_semibold()
                            .text_color(colors.button_text)
                            .debug_selector(|| "timeline-today-mark".into())
                            .child("Today"),
                    ),
            )
            .into_any_element()
    }

    /// The pinned column of titles, moved up and down with the chart.
    fn render_titles(&self, rows: std::ops::Range<usize>, cx: &mut Context<Self>) -> AnyElement {
        let colors = Colors::get(cx);
        let top = -f32::from(self.scroll.offset().y);
        let items = self.items();
        let cells: Vec<AnyElement> = rows
            .clone()
            .map(|at| {
                let row = &self.shown.layout.rows[at];
                match &row.kind {
                    RowKind::Group {
                        key,
                        label,
                        count,
                        progress,
                        collapsed,
                    } => self.render_group_title(
                        key,
                        label,
                        *count,
                        *progress,
                        *collapsed,
                        row.y - top,
                        cx,
                    ),
                    RowKind::Item {
                        item, depth, fold, ..
                    } => self.render_title(
                        *item,
                        &items[*item],
                        *depth,
                        fold.as_ref(),
                        row.y - top,
                        colors,
                        cx,
                    ),
                }
            })
            .collect();
        div()
            .relative()
            .flex_none()
            .w(px(TITLE_WIDTH))
            .h_full()
            .overflow_hidden()
            .border_r_1()
            .border_color(colors.divider)
            .bg(colors.editor)
            .children(cells)
            .into_any_element()
    }

    #[allow(clippy::too_many_arguments)]
    fn render_group_title(
        &self,
        key: &str,
        label: &str,
        count: usize,
        progress: kanso_engine::plan::Progress,
        collapsed: bool,
        y: f32,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let colors = Colors::get(cx);
        let key = key.to_owned();
        let id = SharedString::from(format!("timeline-group-{key}"));
        h_flex()
            .id(id.clone())
            .debug_selector({
                let id = id.clone();
                move || id.to_string()
            })
            .absolute()
            .top(px(y))
            .left_0()
            .w_full()
            .h(px(GROUP_HEIGHT))
            .px(px(8.))
            .gap(px(6.))
            .bg(colors.fill)
            .border_b_1()
            .border_color(colors.divider)
            .cursor_pointer()
            .child(
                Icon::new(if collapsed {
                    Lucide::ChevronRight
                } else {
                    Lucide::ChevronDown
                })
                .size(px(13.))
                .text_color(colors.text_muted),
            )
            .child(
                div()
                    .flex_1()
                    .min_w_0()
                    .truncate()
                    .text_size(px(12.5))
                    .font_semibold()
                    .text_color(colors.text)
                    .child(label.to_owned()),
            )
            .child(
                div()
                    .flex_none()
                    .text_size(px(11.5))
                    .text_color(colors.text_muted)
                    .child(format!("{count} · {}", progress_text(progress))),
            )
            .on_click(cx.listener(move |this, _: &ClickEvent, window, cx| {
                window.focus(&this.focus, cx);
                this.toggle_fold(&key, cx)
            }))
            .into_any_element()
    }

    #[allow(clippy::too_many_arguments)]
    fn render_title(
        &self,
        ix: usize,
        item: &PlanItem,
        depth: usize,
        fold: Option<&crate::timeline_model::Fold>,
        y: f32,
        colors: &Colors,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let selected = self.selected.as_deref() == Some(item.note_id.as_str());
        let id = item.note_id.clone();
        let (open_id, menu_id, fold_id) = (id.clone(), id.clone(), id.clone());
        let view = cx.entity();
        let done = item.done;
        let collapsed = fold.is_some_and(|f| f.collapsed);
        let title = if item.milestone {
            format!("◆ {}", item.title)
        } else {
            item.title.clone()
        };
        let blocked = item.blocked.then(|| {
            Icon::new(Lucide::Hourglass)
                .size(px(11.))
                .text_color(colors.text_muted)
        });
        let locked = item.locked;
        h_flex()
            .id(("timeline-title", ix))
            .debug_selector(move || format!("timeline-title-{ix}"))
            .absolute()
            .top(px(y))
            .left_0()
            .w_full()
            .h(px(ROW_HEIGHT))
            .pl(px(8. + 14. * depth as f32))
            .pr(px(8.))
            .gap(px(4.))
            .border_b_1()
            .border_color(Hsla::from(colors.divider).opacity(0.5))
            .when(selected, |el| {
                el.bg(Hsla::from(colors.accent).opacity(0.14))
            })
            .hover(|el| el.bg(colors.hover))
            .cursor_pointer()
            .child(match fold {
                Some(_) => div()
                    .id(("timeline-fold", ix))
                    .debug_selector(move || format!("timeline-fold-{ix}"))
                    .flex_none()
                    .child(
                        Icon::new(if collapsed {
                            Lucide::ChevronRight
                        } else {
                            Lucide::ChevronDown
                        })
                        .size(px(13.))
                        .text_color(colors.text_muted),
                    )
                    .on_click(cx.listener(move |this, _: &ClickEvent, _, cx| {
                        cx.stop_propagation();
                        this.toggle_fold(&fold_id, cx)
                    }))
                    .into_any_element(),
                None => div().flex_none().w(px(13.)).into_any_element(),
            })
            .child(
                div()
                    .flex_1()
                    .min_w_0()
                    .truncate()
                    .text_size(px(12.5))
                    .text_color(if done || locked {
                        colors.text_muted
                    } else {
                        colors.text
                    })
                    .when(done, |el| el.line_through())
                    .child(title),
            )
            .children(blocked)
            .when_some(fold.map(|f| f.count), |el, count| {
                el.child(
                    div()
                        .flex_none()
                        .text_size(px(11.))
                        .text_color(colors.text_muted)
                        .child(count.to_string()),
                )
            })
            .on_click(cx.listener(move |this, event: &ClickEvent, window, cx| {
                window.focus(&this.focus, cx);
                this.select(Some(open_id.clone()), cx);
                if event.click_count() >= 2 {
                    this.open_note(&open_id.clone(), false, cx);
                }
            }))
            .context_menu(move |menu, _, _| bar_menu(menu, &view, &menu_id, done, locked))
            .into_any_element()
    }

    /// One row of the chart: its background, and its bar.
    fn render_bar(&self, at: usize, cx: &mut Context<Self>) -> Option<AnyElement> {
        let colors = Colors::get(cx);
        let axis = self.shown.axis?;
        let row = &self.shown.layout.rows[at];
        let RowKind::Item {
            item: ix, bracket, ..
        } = row.kind
        else {
            return None;
        };
        let item = &self.items()[ix];
        let span = row.span?;
        let (x, width) = bar_x(&axis, span);
        let base = self.bar_colour(item, colors, cx);
        let selected = self.selected.as_deref() == Some(item.note_id.as_str());
        let done = item.done;
        let tooltip = self.bar_tooltip(item);
        let id = item.note_id.clone();
        let view = cx.entity();
        let (done_flag, locked) = (item.done, item.locked);
        let top = row.y + (ROW_HEIGHT - BAR_HEIGHT) / 2.;
        let muted = Hsla::from(colors.text_muted);
        let label = if item.progress.total > 0 && item.milestone {
            format!("{} {}", item.title, progress_text(item.progress))
        } else {
            item.title.clone()
        };
        let drag_press = cx.listener(move |this, event: &MouseDownEvent, window, cx| {
            this.press_bar(ix, event, window, cx)
        });
        let menu_id = id.clone();
        let menu_view = view.clone();
        if item.milestone {
            let centre = x + axis.px() / 2.;
            return Some(
                div()
                    .id(("timeline-bar", ix))
                    .debug_selector(move || format!("timeline-bar-{ix}"))
                    .absolute()
                    .top(px(row.y))
                    .left(px(centre - 12.))
                    .h(px(ROW_HEIGHT))
                    .w(px(24. + 8. + label.chars().count() as f32 * 6.5))
                    .flex()
                    .items_center()
                    .gap(px(4.))
                    .cursor_pointer()
                    .on_mouse_down(MouseButton::Left, drag_press)
                    .tooltip(move |window, cx| Tooltip::new(tooltip.clone()).build(window, cx))
                    .context_menu(move |menu, _, _| {
                        bar_menu(menu, &menu_view, &menu_id, done_flag, locked)
                    })
                    .child(
                        div()
                            .flex_none()
                            .w(px(24.))
                            .text_center()
                            .text_size(px(19.))
                            .text_color(if done { muted } else { base })
                            .when(selected, |el| el.text_color(colors.accent))
                            .child("\u{25c6}"),
                    )
                    .child(
                        div()
                            .text_size(px(12.))
                            .text_color(if done { muted } else { Hsla::from(colors.text) })
                            .when(done, |el| el.line_through())
                            .whitespace_nowrap()
                            .child(label),
                    )
                    .into_any_element(),
            );
        }
        if bracket {
            let ink = if done { muted } else { base };
            return Some(
                div()
                    .id(("timeline-bar", ix))
                    .debug_selector(move || format!("timeline-bar-{ix}"))
                    .absolute()
                    .top(px(row.y + ROW_HEIGHT / 2. - 6.))
                    .left(px(x))
                    .w(px(width))
                    .h(px(12.))
                    .cursor_pointer()
                    .on_mouse_down(MouseButton::Left, drag_press)
                    .tooltip(move |window, cx| Tooltip::new(tooltip.clone()).build(window, cx))
                    .context_menu(move |menu, _, _| {
                        bar_menu(menu, &menu_view, &menu_id, done_flag, locked)
                    })
                    .child(
                        div()
                            .absolute()
                            .top(px(3.))
                            .left_0()
                            .w_full()
                            .h(px(5.))
                            .rounded(px(2.))
                            .bg(ink.opacity(if selected { 1. } else { 0.75 })),
                    )
                    .child(div().absolute().top_0().left_0().w(px(3.)).h_full().bg(ink))
                    .child(
                        div()
                            .absolute()
                            .top_0()
                            .right_0()
                            .w(px(3.))
                            .h_full()
                            .bg(ink),
                    )
                    .into_any_element(),
            );
        }
        // A bar: the notebook's colour, darker where the work is done, a
        // stripe for the priority, hatched while blocked.
        let fill = if done {
            muted.opacity(0.28)
        } else {
            base.opacity(0.4)
        };
        let progress = Hsla {
            l: base.l * 0.7,
            a: 0.7,
            ..base
        };
        let stripe = item.priority.as_ref().map(|(rank, _)| {
            let (text, _) = tone_colors(priority_tone(*rank), colors);
            text
        });
        let beside = width < LABEL_BESIDE;
        let resizable = width >= crate::timeline_model::MIN_RESIZABLE;
        let bar = div()
            .id(("timeline-bar", ix))
            .debug_selector(move || format!("timeline-bar-{ix}"))
            .absolute()
            .top(px(top))
            .left(px(x))
            .w(px(width))
            .h(px(BAR_HEIGHT))
            .rounded(px(5.))
            .overflow_hidden()
            .bg(fill)
            .border_1()
            .border_color(if selected {
                Hsla::from(colors.accent)
            } else {
                Hsla::transparent_black()
            })
            .cursor_pointer()
            .when(!done && item.progress.total > 0, |el| {
                el.child(
                    div()
                        .absolute()
                        .top_0()
                        .left_0()
                        .h_full()
                        .w(px(fill_width(width, item.progress)))
                        .bg(progress),
                )
            })
            .when(item.blocked && !done, |el| {
                el.child(
                    div()
                        .absolute()
                        .top_0()
                        .left_0()
                        .size_full()
                        .bg(pattern_slash(muted.opacity(0.55), 1.5, 6.)),
                )
            })
            .when_some(stripe, |el, stripe| {
                el.child(
                    div()
                        .absolute()
                        .top_0()
                        .left_0()
                        .w(px(3.))
                        .h_full()
                        .bg(stripe),
                )
            })
            .when(!beside, |el| {
                el.child(
                    div()
                        .absolute()
                        .left(px(8.))
                        .right(px(6.))
                        .top_0()
                        .h_full()
                        .flex()
                        .items_center()
                        .text_size(px(11.5))
                        .font_medium()
                        .text_color(if done { muted } else { Hsla::from(colors.text) })
                        .when(done, |el| el.line_through())
                        .overflow_hidden()
                        .whitespace_nowrap()
                        .child(label.clone()),
                )
            })
            .when(resizable, |el| {
                el.child(
                    div()
                        .absolute()
                        .top_0()
                        .left_0()
                        .w(px(crate::timeline_model::EDGE))
                        .h_full()
                        .cursor_col_resize(),
                )
                .child(
                    div()
                        .absolute()
                        .top_0()
                        .right_0()
                        .w(px(crate::timeline_model::EDGE))
                        .h_full()
                        .cursor_col_resize(),
                )
            })
            .on_mouse_down(MouseButton::Left, drag_press)
            .tooltip(move |window, cx| Tooltip::new(tooltip.clone()).build(window, cx))
            .context_menu(move |menu, _, _| {
                bar_menu(menu, &menu_view, &menu_id, done_flag, locked)
            });
        if beside {
            // Narrow bars carry no words: the title follows them.
            return Some(
                div()
                    .absolute()
                    .top_0()
                    .left_0()
                    .child(bar)
                    .child(
                        div()
                            .absolute()
                            .top(px(row.y))
                            .left(px(x + width + 6.))
                            .h(px(ROW_HEIGHT))
                            .flex()
                            .items_center()
                            .max_w(px(220.))
                            .text_size(px(11.5))
                            .text_color(if done {
                                muted
                            } else {
                                Hsla::from(colors.text_secondary)
                            })
                            .when(done, |el| el.line_through())
                            .whitespace_nowrap()
                            .overflow_hidden()
                            .child(label),
                    )
                    .into_any_element(),
            );
        }
        Some(bar.into_any_element())
    }

    /// One arrow, as lines and a head; a red one says why on hover.
    fn render_arrow(&self, arrow: &Arrow, colors: &Colors) -> Vec<AnyElement> {
        let ink = if arrow.conflict {
            Hsla::from(colors.danger)
        } else {
            Hsla::from(colors.text_muted).opacity(0.8)
        };
        let mut parts: Vec<AnyElement> = Vec::new();
        let first = arrow.blocker;
        let second = arrow.blocked;
        for (n, pair) in arrow.points.windows(2).enumerate() {
            let ((x1, y1), (x2, y2)) = (pair[0], pair[1]);
            let (left, top) = (x1.min(x2), y1.min(y2));
            let (w, h) = ((x2 - x1).abs(), (y2 - y1).abs());
            // A line 1.5 px thick in a box 9 px thick, so a red one can be
            // hovered.
            let horizontal = h < w;
            let (box_left, box_top, box_w, box_h) = if horizontal {
                (left, top - 4., w, 9.)
            } else {
                (left - 4., top, 9., h)
            };
            let line = div()
                .absolute()
                .when(horizontal, |el| {
                    el.left_0().top(px(3.75)).w_full().h(px(1.5))
                })
                .when(!horizontal, |el| {
                    el.top_0().left(px(3.75)).h_full().w(px(1.5))
                })
                .bg(ink);
            let part = div()
                .id(SharedString::from(format!(
                    "timeline-arrow-{first}-{second}-{n}"
                )))
                .absolute()
                .left(px(box_left))
                .top(px(box_top))
                .w(px(box_w))
                .h(px(box_h))
                .when(n == 0, |el| {
                    el.debug_selector(move || format!("timeline-arrow-{first}-{second}"))
                })
                .child(line);
            parts.push(match &arrow.warning {
                Some(warning) => {
                    let warning = warning.clone();
                    part.tooltip(move |window, cx| Tooltip::new(warning.clone()).build(window, cx))
                        .into_any_element()
                }
                None => part.into_any_element(),
            });
        }
        if let Some(&(x, y)) = arrow.points.last() {
            parts.push(
                div()
                    .absolute()
                    .left(px(x - 7.))
                    .top(px(y - 6.))
                    .text_size(px(10.))
                    .text_color(ink)
                    .child("\u{25b6}")
                    .into_any_element(),
            );
        }
        parts
    }

    /// The chart: the days with their rows' bars, behind the scroll.
    fn render_chart(&self, rows: std::ops::Range<usize>, cx: &mut Context<Self>) -> AnyElement {
        let colors = Colors::get(cx);
        let Some(axis) = self.shown.axis else {
            return div().flex_1().into_any_element();
        };
        let offset = self.scroll.offset();
        let left = -f32::from(offset.x);
        let (width, height) = self.viewport();
        let days = axis.visible_days(left - 160., width + 320.);
        let ticks = day_ticks(&axis, days, self.week_start);
        let content_h = self.shown.layout.height.max(height);
        let today_x = axis.x_of(self.today.to_days());
        let mut content = div()
            .relative()
            .flex_none()
            .w(px(axis.width()))
            .h(px(content_h));
        // The days: weekends shaded, a line at each tick.
        for tick in &ticks {
            content = content.child(
                div()
                    .absolute()
                    .top_0()
                    .left(px(tick.x))
                    .w(px(tick.width))
                    .h(px(content_h))
                    .border_l_1()
                    .border_color(Hsla::from(colors.divider).opacity(0.5))
                    .when(tick.weekend, |el| {
                        el.bg(Hsla::from(colors.fill).opacity(0.5))
                    }),
            );
        }
        // The rows.
        for at in rows.clone() {
            let row = &self.shown.layout.rows[at];
            content = content.child(
                div()
                    .absolute()
                    .top(px(row.y))
                    .left_0()
                    .w_full()
                    .h(px(row.height))
                    .border_b_1()
                    .border_color(Hsla::from(colors.divider).opacity(0.5))
                    .when(matches!(row.kind, RowKind::Group { .. }), |el| {
                        el.bg(Hsla::from(colors.fill).opacity(0.8))
                    }),
            );
        }
        // The today line.
        content = content.child(
            div()
                .absolute()
                .top_0()
                .left(px(today_x + axis.px() / 2. - 1.))
                .w(px(2.))
                .h(px(content_h))
                .bg(Hsla::from(colors.accent).opacity(0.85))
                .debug_selector(|| "timeline-today-line".into()),
        );
        // Arrows under the bars.
        let visible = |ix: usize| {
            self.shown
                .layout
                .row_of
                .get(&ix)
                .is_some_and(|row| rows.contains(row))
        };
        for arrow in &self.shown.arrows {
            if visible(arrow.blocker) || visible(arrow.blocked) {
                content = content.children(self.render_arrow(arrow, colors));
            }
        }
        for at in rows {
            content = content.children(self.render_bar(at, cx));
        }
        div()
            .id("timeline-chart")
            .debug_selector(|| "timeline-chart".into())
            .flex_1()
            .min_w_0()
            .h_full()
            .overflow_scroll()
            .track_scroll(&self.scroll)
            .bg(colors.editor)
            .drag_over::<DraggedUnscheduled>({
                let accent = Hsla::from(colors.accent);
                move |style, _, _, _| style.bg(accent.opacity(0.06))
            })
            .on_drop(
                cx.listener(|this, dragged: &DraggedUnscheduled, window, cx| {
                    if let Some(day) = this.day_under(window.mouse_position()) {
                        this.drop_on(&dragged.note_id, day, cx);
                    }
                }),
            )
            .on_mouse_move(
                cx.listener(|this, event: &MouseMoveEvent, _, cx| this.drag_to(event, cx)),
            )
            .on_mouse_up(
                MouseButton::Left,
                cx.listener(|this, _: &MouseUpEvent, _, cx| this.release(cx)),
            )
            .on_mouse_up_out(
                MouseButton::Left,
                cx.listener(|this, _: &MouseUpEvent, _, cx| this.release(cx)),
            )
            .on_mouse_down(
                MouseButton::Left,
                cx.listener(|this, _: &MouseDownEvent, window, cx| {
                    // A press on no bar takes the keyboard.
                    window.focus(&this.focus, cx);
                }),
            )
            .child(content)
            .into_any_element()
    }

    fn render_empty(&self, cx: &mut Context<Self>) -> Option<AnyElement> {
        let colors = Colors::get(cx);
        let empty = self.empty()?;
        let (title, button) = match empty {
            Empty::NoRole => ("This notebook has no start or end property.", true),
            Empty::NoDates => (
                "Nothing on the timeline yet. Give notes a start or end date, or drag them in from Unscheduled.",
                false,
            ),
        };
        let book = self.book.clone();
        let body = quiet_empty(
            Icon::new(Lucide::CalendarClock),
            title.to_owned(),
            None,
            colors,
        )
        .debug_selector(|| "timeline-empty".into())
        .when(button && book.is_some(), |el| {
            el.child(
                div().mt(px(12.)).child(
                    Button::new("timeline-empty-settings")
                        .outline()
                        .small()
                        .label("Plan settings…")
                        .debug_selector(|| "timeline-empty-settings".into())
                        .on_click(cx.listener(move |_, _, _, cx| {
                            if let Some(book) = book.clone() {
                                cx.emit(TimelineEvent::PlanSettings(book));
                            }
                        })),
                ),
            )
        });
        Some(
            div()
                .absolute()
                .top(px(BAND_HEIGHT * 2.))
                .left(px(TITLE_WIDTH))
                .right_0()
                .bottom_0()
                .child(body)
                .into_any_element(),
        )
    }

    fn render_tray(&self, cx: &mut Context<Self>) -> Option<AnyElement> {
        if self.shown.tray.is_empty() {
            return None;
        }
        let colors = Colors::get(cx);
        let open = self.tray_open;
        let items = self.items();
        let chips: Vec<AnyElement> = self
            .shown
            .tray
            .iter()
            .enumerate()
            .map(|(n, &ix)| {
                let item = &items[ix];
                let dragged = DraggedUnscheduled {
                    note_id: item.note_id.clone(),
                    title: item.title.clone().into(),
                };
                let id = item.note_id.clone();
                let chip_colour = self.bar_colour(item, colors, cx);
                h_flex()
                    .id(("timeline-tray-item", n))
                    .debug_selector(move || format!("timeline-tray-{n}"))
                    .flex_none()
                    .max_w(px(240.))
                    .h(px(26.))
                    .px(px(8.))
                    .gap(px(6.))
                    .rounded(px(6.))
                    .border_1()
                    .border_color(colors.divider)
                    .bg(colors.fill)
                    .text_size(px(12.))
                    .text_color(colors.text)
                    .cursor_pointer()
                    .hover(|el| el.bg(colors.hover))
                    .child(
                        div()
                            .flex_none()
                            .size(px(8.))
                            .rounded_full()
                            .bg(chip_colour),
                    )
                    .child(div().min_w_0().truncate().child(item.title.clone()))
                    .on_drag(dragged, |dragged, _, _, cx| cx.new(|_| dragged.clone()))
                    .on_click(cx.listener(move |this, event: &ClickEvent, window, cx| {
                        window.focus(&this.focus, cx);
                        if event.click_count() >= 2 {
                            this.open_note(&id.clone(), false, cx);
                        }
                    }))
                    .into_any_element()
            })
            .collect();
        let head = h_flex()
            .id("timeline-tray-toggle")
            .debug_selector(|| "timeline-tray-toggle".into())
            .h(px(30.))
            .flex_none()
            .px(px(12.))
            .gap(px(6.))
            .cursor_pointer()
            .text_size(px(12.5))
            .font_medium()
            .text_color(colors.text_secondary)
            .child(
                Icon::new(if open {
                    Lucide::ChevronDown
                } else {
                    Lucide::ChevronRight
                })
                .size(px(13.))
                .text_color(colors.text_muted),
            )
            .child(format!("Unscheduled · {}", self.shown.tray.len()))
            .when(open, |el| {
                el.child(
                    div()
                        .text_size(px(11.5))
                        .font_normal()
                        .text_color(colors.text_muted)
                        .child("Drag a note onto a day to schedule it"),
                )
            })
            .on_click(cx.listener(|this, _: &ClickEvent, window, cx| {
                window.focus(&this.focus, cx);
                this.toggle_tray(cx)
            }));
        Some(
            v_flex()
                .flex_none()
                .border_t_1()
                .border_color(colors.divider)
                .bg(colors.list)
                .child(head)
                .when(open, |el| {
                    el.child(
                        div()
                            .id("timeline-tray")
                            .h(px(TRAY_HEIGHT - 30.))
                            .px(px(12.))
                            .pb(px(8.))
                            .overflow_y_scroll()
                            .track_scroll(&self.tray_scroll)
                            .child(h_flex().flex_wrap().gap(px(6.)).children(chips)),
                    )
                })
                .into_any_element(),
        )
    }

    fn render_footer(&self, cx: &mut Context<Self>) -> impl IntoElement {
        let colors = Colors::get(cx);
        let what = self.last.as_ref().map(|last| last.what.clone());
        h_flex()
            .h(px(BOTTOM_BAND_HEIGHT))
            .flex_none()
            .px(px(18.))
            .gap_1()
            .border_t_1()
            .border_color(colors.divider)
            .bg(colors.list)
            .text_size(px(12.))
            .text_color(colors.text_muted)
            .map(|el| match what {
                Some(what) => el.child(div().flex_1().min_w_0().truncate().child(what)).child(
                    Button::new("timeline-undo")
                        .ghost()
                        .xsmall()
                        .label("Undo")
                        .debug_selector(|| "timeline-undo".into())
                        .on_click(cx.listener(|this, _, _, cx| {
                            this.undo(cx);
                        })),
                ),
                None => el.child(div().truncate().child(
                    "Drag a bar to move it, its edges to resize · ←→ move, ⇧ end, ⌥ start · 1 2 3 zoom · G group · T today · ⌘Z undo",
                )),
            })
    }
}

/// A note's context menu.
fn bar_menu(
    menu: PopupMenu,
    view: &Entity<TimelineView>,
    id: &str,
    done: bool,
    locked: bool,
) -> PopupMenu {
    let item = |label: &'static str,
                disabled: bool,
                run: fn(&mut TimelineView, &str, &mut Context<TimelineView>)| {
        let (view, id) = (view.clone(), id.to_owned());
        PopupMenuItem::new(label)
            .disabled(disabled)
            .on_click(move |_, _, cx| {
                let id = id.clone();
                view.update(cx, |this, cx| run(this, &id, cx))
            })
    };
    menu.item(item("Open", false, |this, id, cx| {
        this.open_note(id, false, cx)
    }))
    .item(item("Open in new tab", false, |this, id, cx| {
        this.open_note(id, true, cx)
    }))
    .separator()
    .item(item("Mark done", done || locked, |this, id, cx| {
        this.mark_done(id, cx)
    }))
    .item(item("Clear dates", locked, |this, id, cx| {
        this.clear_dates(id, cx)
    }))
    .separator()
    .item(item("Plan settings…", false, |this, id, cx| {
        let book = this
            .item_ix(id)
            .map(|ix| this.items()[ix].book_id.clone())
            .or_else(|| this.book.clone());
        if let Some(book) = book {
            cx.emit(TimelineEvent::PlanSettings(book));
        }
    }))
}

// no-prop-test: drawing and wiring; `timeline_model` carries the logic with
// its properties, and the UI tests and snapshots drive and show the view.
impl Render for TimelineView {
    fn render(&mut self, window: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let colors = Colors::get(cx);
        let (_, height) = self.viewport();
        let top = -f32::from(self.scroll.offset().y);
        let rows = visible_rows(&self.shown.layout, top, height);
        let chart = self.render_chart(rows.clone(), cx);
        let titles = self.render_titles(rows, cx);
        let header = self.render_header(cx);
        let empty = self.render_empty(cx);
        let tray = self.render_tray(cx);
        let truncated = self.truncated().then(|| {
            div()
                .flex_none()
                .px(px(18.))
                .py(px(5.))
                .border_b_1()
                .border_color(colors.divider)
                .bg(Hsla::from(colors.warning).opacity(0.12))
                .text_size(px(12.))
                .text_color(colors.text_secondary)
                .debug_selector(|| "timeline-truncated".into())
                .child(format!(
                    "Showing the first {} notes",
                    group_thousands(kanso_engine::plan::MAX_ITEMS)
                ))
        });
        v_flex()
            .id("timeline-view")
            .key_context("TimelineView")
            .track_focus(&self.focus)
            .size_full()
            .bg(colors.editor)
            .on_action(cx.listener(|this, _: &SelectRowUp, _, cx| this.step_selected(-1, cx)))
            .on_action(cx.listener(|this, _: &SelectRowDown, _, cx| this.step_selected(1, cx)))
            .on_action(
                cx.listener(|this, _: &MoveBarEarlier, _, cx| this.nudge(Nudge::Move(-1), cx)),
            )
            .on_action(cx.listener(|this, _: &MoveBarLater, _, cx| this.nudge(Nudge::Move(1), cx)))
            .on_action(cx.listener(|this, _: &EndEarlier, _, cx| this.nudge(Nudge::End(-1), cx)))
            .on_action(cx.listener(|this, _: &EndLater, _, cx| this.nudge(Nudge::End(1), cx)))
            .on_action(
                cx.listener(|this, _: &StartEarlier, _, cx| this.nudge(Nudge::Start(-1), cx)),
            )
            .on_action(cx.listener(|this, _: &StartLater, _, cx| this.nudge(Nudge::Start(1), cx)))
            .on_action(cx.listener(|this, _: &ScrollToToday, _, cx| this.scroll_to_today(cx)))
            .on_action(cx.listener(|this, _: &ZoomWeek, _, cx| this.set_zoom(Zoom::Week, cx)))
            .on_action(cx.listener(|this, _: &ZoomMonth, _, cx| this.set_zoom(Zoom::Month, cx)))
            .on_action(cx.listener(|this, _: &ZoomQuarter, _, cx| this.set_zoom(Zoom::Quarter, cx)))
            .on_action(cx.listener(|this, _: &CycleGroupBy, _, cx| this.cycle_group(cx)))
            .on_action(cx.listener(|this, _: &OpenBar, _, cx| this.open_selected(cx)))
            .on_action(cx.listener(|this, _: &UndoTimelineChange, _, cx| {
                this.undo(cx);
            }))
            .on_action(cx.listener(|this, _: &CloseTimeline, window, cx| {
                this.visible = false;
                window.dispatch_action(Box::new(CloseTimelineView), cx);
            }))
            // Presses here are the Timeline's, not the window's below.
            .on_any_mouse_down(|_, _, cx| cx.stop_propagation())
            .child(self.render_toolbar(window, cx))
            .children(truncated)
            .child(
                div()
                    .relative()
                    .flex_1()
                    .min_h_0()
                    .child(
                        v_flex()
                            .size_full()
                            .child(
                                h_flex()
                                    .flex_none()
                                    .h(px(BAND_HEIGHT * 2.))
                                    .border_b_1()
                                    .border_color(colors.divider)
                                    .child(
                                        div()
                                            .flex_none()
                                            .w(px(TITLE_WIDTH))
                                            .h_full()
                                            .border_r_1()
                                            .border_color(colors.divider)
                                            .bg(colors.editor),
                                    )
                                    .child(header),
                            )
                            .child(h_flex().flex_1().min_h_0().child(titles).child(chart)),
                    )
                    .children(empty),
            )
            .children(tray)
            .child(self.render_footer(cx))
    }
}

/// 5000 as "5,000".
fn group_thousands(n: usize) -> String {
    let digits = n.to_string();
    let mut out = String::new();
    for (i, c) in digits.chars().enumerate() {
        if i > 0 && (digits.len() - i).is_multiple_of(3) {
            out.push(',');
        }
        out.push(c);
    }
    out
}

// MARK: Workspace

actions!(kanso, [CloseTimelineView]);

/// The workspace's part: opening and closing the Timeline.
impl Workspace {
    pub(crate) fn show_timeline(
        &mut self,
        book: Option<String>,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        self.close_settings(window, cx);
        self.close_graph(window, cx);
        self.close_board(window, cx);
        self.close_schedule(window, cx);
        self.close_triage(window, cx);
        self.close_flashcards(window, cx);
        self.set_focus_mode(false, window, cx);
        self.flush(cx);
        let view = match &self.timeline {
            Some(view) => view.clone(),
            None => {
                let library = self.library.clone();
                let editor = self.editor.clone();
                let view = cx.new(|cx| TimelineView::new(library, editor, cx));
                self._timeline_events = Some(cx.subscribe_in(
                    &view,
                    window,
                    |this, _, event, window, cx| this.on_timeline_event(event, window, cx),
                ));
                self.timeline = Some(view.clone());
                view
            }
        };
        view.update(cx, |view, cx| view.show(book, cx));
        self.timeline_open = true;
        window.focus(&view.focus_handle(cx), cx);
        cx.notify();
    }

    pub(crate) fn close_timeline(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        if !self.timeline_open {
            return;
        }
        self.timeline_open = false;
        if let Some(view) = &self.timeline {
            view.update(cx, |view, _| view.visible = false);
        }
        window.focus(&self.focus, cx);
        cx.notify();
    }

    fn on_timeline_event(
        &mut self,
        event: &TimelineEvent,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        match event {
            TimelineEvent::Close => self.close_timeline(window, cx),
            TimelineEvent::Notice(message) => window.push_notification(
                gpui_kit::component::notification::Notification::info(message.clone()),
                cx,
            ),
            TimelineEvent::PlanSettings(book) => {
                self.open_plan_settings(book, window, cx);
            }
            TimelineEvent::Open { note_id, new_tab } => {
                self.close_timeline(window, cx);
                if *new_tab {
                    self.open_note_in_new_tab(note_id, window, cx);
                } else {
                    self.open_note_at(note_id, 0, true, window, cx);
                }
            }
        }
    }

    pub(crate) fn reload_timeline(&self, cx: &mut Context<Self>) {
        if let Some(view) = &self.timeline {
            view.update(cx, |view, cx| view.reload(cx));
        }
    }
}

/// The workspace's actions for the Timeline.
pub fn on_actions(el: Div, cx: &mut Context<Workspace>) -> Div {
    el.on_action(cx.listener(|this, _: &ShowTimeline, window, cx| {
        let book = this.plan_settings_book(cx);
        this.show_timeline(book, window, cx)
    }))
    .on_action(
        cx.listener(|this, _: &CloseTimelineView, window, cx| this.close_timeline(window, cx)),
    )
}

/// The Timeline over the window, while open.
pub fn overlay(workspace: &Workspace) -> Option<impl IntoElement> {
    let view = workspace
        .timeline
        .clone()
        .filter(|_| workspace.timeline_open)?;
    Some(
        div()
            .absolute()
            .top_0()
            .left_0()
            .size_full()
            .debug_selector(|| "timeline-overlay".into())
            .child(view),
    )
}
