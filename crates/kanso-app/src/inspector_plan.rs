//! A note's plan in the inspector's Properties section: its Blocked by row
//! as note chips (a check for a done note, a red dot for one that isn't, a
//! struck-through name for a note that is missing), Add… with a title
//! picker that writes `[[Title]]` into the property, a warning when the
//! links form a loop, a read-only Blocking row, and a Progress row.
//!
//! The plan is read off the main thread when the note opens and each time
//! the library changes. What the rows say is `inspector_plan_model.rs`.

use gpui_kit::assets::IconName as Lucide;
use gpui_kit::component::input::{Input, InputEvent, InputState};
use gpui_kit::component::notification::Notification;
use gpui_kit::component::tooltip::Tooltip;
use gpui_kit::component::{Icon, Sizable as _, WindowExt as _, h_flex, v_flex};
use gpui_kit::prelude::FluentBuilder as _;
use gpui_kit::*;
use kanso_core::plan::link_targets;
use kanso_core::properties::{self, Value};
use kanso_core::schema::PropertyType;
use kanso_engine::plan::{PlanQuery, plan};
use kanso_store::Store;

use crate::inspector::Inspector;
use crate::inspector_plan_model::{
    Chip, Mark, NotePlan, blocked_chips, blocking_chips, circular_text, matching_titles,
    progress_words, with_link,
};
use crate::plan_chips_model::progress_fraction;
use crate::theme::Colors;
use crate::zoom::px;

/// The note picker under a Blocked by row.
pub(super) struct LinkAdd {
    /// The property it writes to.
    key: String,
    input: Entity<InputState>,
    /// Every note title in the library, read when the picker opened.
    titles: Vec<String>,
    _event: Subscription,
}

/// The plan of note `note_id` as the inspector draws it, or `None` when it
/// isn't there or its notebook has no plan fields.
pub(super) fn read_plan(store: &Store, note_id: &str) -> Option<NotePlan> {
    let note = store.note(note_id).ok().flatten()?;
    let read = plan(
        store,
        &PlanQuery {
            books: vec![note.book_id.clone()],
            include_children: true,
            scope: None,
        },
    )
    .ok()?;
    if !read.roles.any() {
        return None;
    }
    let item = read
        .items
        .iter()
        .find(|item| item.note_id == note_id)?
        .clone();
    let titled = |id: &str| read.items.iter().find(|i| i.note_id == id);
    let blocking = item
        .blocking
        .iter()
        .filter_map(|id| titled(id).map(|i| (i.title.clone(), i.note_id.clone(), i.done)))
        .collect();
    let cycle = read
        .cycles
        .iter()
        .find(|cycle| cycle.iter().any(|id| id == note_id))
        .map(|cycle| {
            cycle
                .iter()
                .map(|id| titled(id).map_or_else(String::new, |i| i.title.clone()))
                .collect()
        });
    Some(NotePlan {
        note_id: note_id.to_owned(),
        blocked_key: read.roles.blocked_by.as_ref().map(|d| d.key.clone()),
        blocked_kind: read.roles.blocked_by.as_ref().map(|d| d.kind),
        has_parent_role: read.roles.parent.is_some(),
        item,
        blocking,
        cycle,
    })
}

impl Inspector {
    /// The plan read for the open note, once it has been: asks for it when
    /// the note is new to the pane or the library changed since.
    pub(super) fn current_plan(&mut self, cx: &mut Context<Self>) -> Option<NotePlan> {
        let id = self.editor.read(cx).note_id().map(str::to_owned)?;
        let fresh = self.plan_for.as_deref() == Some(id.as_str()) && !self.plan_stale;
        if !fresh && self.plan_task.is_none() {
            self.plan_for = Some(id.clone());
            self.plan_stale = false;
            let store = self.store.clone();
            let note = id.clone();
            let task = cx
                .background_executor()
                .spawn(async move { read_plan(&store, &note) });
            self.plan_task = Some(cx.spawn(async move |this, cx| {
                let read = task.await;
                this.update(cx, |this, cx| {
                    this.plan_task = None;
                    this.plan = read;
                    cx.notify();
                })
                .ok();
            }));
        }
        self.plan.clone().filter(|plan| plan.note_id == id)
    }

    /// Reads the plan now, on this thread: for tests and snapshots.
    #[cfg(test)]
    pub(crate) fn reload_plan_now(&mut self, cx: &mut Context<Self>) {
        let id = self.editor.read(cx).note_id().map(str::to_owned);
        self.plan = id.as_deref().and_then(|id| read_plan(&self.store, id));
        self.plan_for = id;
        self.plan_stale = false;
        self.plan_task = None;
        cx.notify();
    }

    /// The plan as last read, for the tests.
    #[cfg(test)]
    pub(crate) fn plan_for_test(&self) -> Option<&NotePlan> {
        self.plan.as_ref()
    }

    /// One chip: its mark, then its name.
    fn plan_chip(
        &self,
        id: ElementId,
        chip: &Chip,
        colors: &Colors,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let missing = chip.mark == Some(Mark::Missing);
        let note = chip.note.clone();
        let view = cx.entity();
        let mark: Option<AnyElement> = match chip.mark {
            Some(Mark::Done) => Some(
                Icon::new(Lucide::Check)
                    .size(px(11.))
                    .text_color(colors.success)
                    .into_any_element(),
            ),
            Some(Mark::NotDone) => Some(
                div()
                    .flex_none()
                    .size(px(6.))
                    .rounded_full()
                    .bg(colors.danger)
                    .into_any_element(),
            ),
            Some(Mark::Missing) | None => None,
        };
        let tooltip = chip.tooltip.clone();
        h_flex()
            .id(id)
            .flex_none()
            .max_w_full()
            .gap(px(5.))
            .px(px(7.))
            .h(px(20.))
            .items_center()
            .rounded(px(5.))
            .bg(colors.fill)
            .text_size(px(12.))
            .when(note.is_some(), |el| {
                el.cursor_pointer().hover(|el| el.bg(colors.hover))
            })
            .children(mark)
            .child(
                div()
                    .min_w_0()
                    .truncate()
                    .text_color(if missing {
                        colors.text_muted
                    } else {
                        colors.text
                    })
                    .when(missing, |el| el.line_through())
                    .child(chip.title.clone()),
            )
            .when_some(tooltip, |el, words| {
                el.tooltip(move |window, cx| Tooltip::new(words.clone()).build(window, cx))
            })
            .when_some(note, |el, note| {
                el.on_click(move |_, _, cx| {
                    let note = note.clone();
                    view.update(cx, |this, cx| {
                        this.library
                            .update(cx, |library, cx| library.select(Some(note), cx))
                    });
                })
            })
            .into_any_element()
    }

    /// The Blocked by row: the notes the property links to as chips, Add…,
    /// the warning when they loop, and the picker while it is open.
    #[allow(clippy::too_many_arguments)]
    pub(super) fn blocked_row(
        &mut self,
        ix: usize,
        key: &str,
        value: Option<&Value>,
        plan: &NotePlan,
        colors: &Colors,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let chips = blocked_chips(value, &plan.item.blocked_by);
        let chip_views: Vec<AnyElement> = chips
            .iter()
            .enumerate()
            .map(|(at, chip)| {
                self.plan_chip(
                    ElementId::NamedInteger("blocked-chip".into(), (ix * 1000 + at) as u64),
                    chip,
                    colors,
                    cx,
                )
            })
            .collect();
        let owned_key = key.to_owned();
        let add = h_flex()
            .id(ElementId::NamedInteger("blocked-add".into(), ix as u64))
            .debug_selector(|| "blocked-add".into())
            .flex_none()
            .gap(px(3.))
            .px(px(4.))
            .h(px(20.))
            .items_center()
            .rounded(px(5.))
            .cursor_pointer()
            .text_size(px(12.))
            .text_color(colors.text_muted)
            .hover(|el| el.bg(colors.row_hover).text_color(colors.text_secondary))
            .child(Icon::new(Lucide::Plus).size(px(11.)))
            .child("Add\u{2026}")
            .on_click(cx.listener(move |this, _, window, cx| {
                this.open_link_add(&owned_key, window, cx);
            }));
        let circular = plan.cycle.as_ref().map(|titles| circular_text(titles));
        let picker = self
            .link_add
            .as_ref()
            .filter(|add| add.key.eq_ignore_ascii_case(key))
            .map(|add| self.link_picker(add, value, plan, colors, cx));
        h_flex()
            .id(ElementId::NamedInteger("blocked-row".into(), ix as u64))
            .debug_selector(|| "blocked-row".into())
            .w_full()
            .min_w_0()
            .min_h(px(26.))
            .gap(px(8.))
            .items_start()
            .py(px(3.))
            .child(
                div()
                    .flex_none()
                    .w(relative(0.42))
                    .min_w_0()
                    .truncate()
                    .text_size(px(12.5))
                    .text_color(colors.text_secondary)
                    .child(key.to_owned()),
            )
            .child(
                v_flex()
                    .flex_1()
                    .min_w_0()
                    .gap(px(4.))
                    .child(
                        h_flex()
                            .flex_wrap()
                            .gap(px(4.))
                            .children(chip_views)
                            .child(add),
                    )
                    .when_some(circular, |el, text| {
                        el.child(
                            h_flex()
                                .debug_selector(|| "blocked-circular".into())
                                .gap(px(4.))
                                .child(
                                    Icon::new(Lucide::TriangleAlert)
                                        .size(px(11.))
                                        .text_color(colors.warning),
                                )
                                .child(
                                    div()
                                        .min_w_0()
                                        .text_size(px(11.5))
                                        .text_color(colors.warning)
                                        .child(text),
                                ),
                        )
                    })
                    .children(picker),
            )
            .into_any_element()
    }

    /// The title picker: a search box and the titles that match.
    fn link_picker(
        &self,
        add: &LinkAdd,
        value: Option<&Value>,
        plan: &NotePlan,
        colors: &Colors,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let query = add.input.read(cx).value().to_string();
        let mut exclude = value.map(link_targets).unwrap_or_default();
        exclude.push(plan.item.title.clone());
        let rows = matching_titles(&add.titles, &query, &exclude);
        let empty = rows.is_empty();
        let key = add.key.clone();
        v_flex()
            .debug_selector(|| "blocked-picker".into())
            .gap(px(2.))
            .child(
                h_flex()
                    .gap(px(4.))
                    .child(div().flex_1().child(Input::new(&add.input).small()))
                    .child(
                        div()
                            .id("blocked-picker-close")
                            .flex_none()
                            .cursor_pointer()
                            .p(px(4.))
                            .rounded(px(4.))
                            .hover(|el| el.bg(colors.row_hover))
                            .child(
                                Icon::new(Lucide::Close)
                                    .size(px(12.))
                                    .text_color(colors.text_muted),
                            )
                            .on_click(cx.listener(|this, _, _, cx| {
                                this.link_add = None;
                                cx.notify();
                            })),
                    ),
            )
            .children(rows.into_iter().enumerate().map(|(at, title)| {
                let (key, picked) = (key.clone(), title.clone());
                div()
                    .id(ElementId::NamedInteger("blocked-pick".into(), at as u64))
                    .debug_selector(move || format!("blocked-pick-{at}"))
                    .px(px(6.))
                    .py(px(3.))
                    .rounded(px(4.))
                    .truncate()
                    .cursor_pointer()
                    .text_size(px(12.))
                    .text_color(colors.text)
                    .hover(|el| el.bg(colors.row_hover))
                    .child(title)
                    .on_click(cx.listener(move |this, _, window, cx| {
                        this.add_blocker(&key, &picked, window, cx);
                    }))
            }))
            .when(empty, |el| {
                el.child(
                    div()
                        .px(px(6.))
                        .text_size(px(12.))
                        .text_color(colors.text_muted)
                        .child("No notes match."),
                )
            })
            .into_any_element()
    }

    /// Opens the title picker for the property `key`.
    pub(crate) fn open_link_add(&mut self, key: &str, window: &mut Window, cx: &mut Context<Self>) {
        let titles: Vec<String> = self
            .store
            .note_titles()
            .unwrap_or_default()
            .into_iter()
            .map(|(_, title)| title)
            .collect();
        let input = cx.new(|cx| InputState::new(window, cx).placeholder("Find a note"));
        input.update(cx, |state, cx| state.focus(window, cx));
        let event = cx.subscribe_in(
            &input,
            window,
            |this: &mut Inspector, input, event: &InputEvent, window, cx| match event {
                InputEvent::Change => cx.notify(),
                InputEvent::PressEnter { .. } => {
                    let query = input.read(cx).value().to_string();
                    this.add_first_match(&query, window, cx);
                }
                _ => {}
            },
        );
        self.link_add = Some(LinkAdd {
            key: key.to_owned(),
            input,
            titles,
            _event: event,
        });
        cx.notify();
    }

    /// Return in the picker: the first title it lists.
    fn add_first_match(&mut self, query: &str, window: &mut Window, cx: &mut Context<Self>) {
        let Some(add) = &self.link_add else { return };
        let key = add.key.clone();
        let body = self.editor.read(cx).body_text(cx).to_string();
        let props = properties::parse(&body);
        let mut exclude = properties::get(&props, &key)
            .map(link_targets)
            .unwrap_or_default();
        if let Some(plan) = &self.plan {
            exclude.push(plan.item.title.clone());
        }
        let first = matching_titles(&add.titles, query, &exclude)
            .into_iter()
            .next();
        if let Some(title) = first {
            self.add_blocker(&key, &title, window, cx);
        }
    }

    /// Writes `[[title]]` into the property `key` and closes the picker.
    pub(crate) fn add_blocker(
        &mut self,
        key: &str,
        title: &str,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        self.link_add = None;
        let body = self.editor.read(cx).body_text(cx).to_string();
        let props = properties::parse(&body);
        let current = properties::get(&props, key).cloned();
        if current.as_ref().is_some_and(Value::is_raw) {
            window.push_notification(
                Notification::info(format!("“{key}” is kept as written. Edit it in the note.")),
                cx,
            );
            cx.notify();
            return;
        }
        let kind = self
            .plan
            .as_ref()
            .and_then(|plan| plan.blocked_kind)
            .unwrap_or(PropertyType::List);
        let value = with_link(current.as_ref(), title, kind);
        let next = properties::set_property(&body, key, &value);
        if next != body {
            self.editor
                .update(cx, |editor, cx| editor.set_body(next, window, cx));
        }
        cx.notify();
    }

    /// The read-only Blocking row, when notes wait for this one.
    pub(super) fn blocking_row(
        &mut self,
        plan: &NotePlan,
        colors: &Colors,
        cx: &mut Context<Self>,
    ) -> Option<AnyElement> {
        if plan.blocking.is_empty() {
            return None;
        }
        let chips: Vec<AnyElement> = blocking_chips(&plan.blocking)
            .iter()
            .enumerate()
            .map(|(at, chip)| {
                self.plan_chip(
                    ElementId::NamedInteger("blocking-chip".into(), at as u64),
                    chip,
                    colors,
                    cx,
                )
            })
            .collect();
        Some(
            h_flex()
                .id("blocking-row")
                .debug_selector(|| "blocking-row".into())
                .w_full()
                .min_w_0()
                .min_h(px(26.))
                .gap(px(8.))
                .items_start()
                .py(px(3.))
                .child(
                    div()
                        .flex_none()
                        .w(relative(0.42))
                        .truncate()
                        .text_size(px(12.5))
                        .text_color(colors.text_secondary)
                        .child("Blocking"),
                )
                .child(
                    h_flex()
                        .flex_1()
                        .min_w_0()
                        .flex_wrap()
                        .gap(px(4.))
                        .children(chips),
                )
                .into_any_element(),
        )
    }

    /// The Progress row: a bar, "7 of 12 done", and what is counted. Only
    /// where the note has something to count.
    pub(super) fn progress_row(&self, plan: &NotePlan, colors: &Colors) -> Option<AnyElement> {
        let progress = plan.item.progress;
        if progress.total == 0 {
            return None;
        }
        let (headline, counted) = progress_words(progress);
        let fraction = progress_fraction(progress);
        Some(
            h_flex()
                .id("progress-row")
                .debug_selector(|| "progress-row".into())
                .w_full()
                .min_w_0()
                .min_h(px(26.))
                .gap(px(8.))
                .items_start()
                .py(px(3.))
                .child(
                    div()
                        .flex_none()
                        .w(relative(0.42))
                        .truncate()
                        .text_size(px(12.5))
                        .text_color(colors.text_secondary)
                        .child("Progress"),
                )
                .child(
                    v_flex()
                        .flex_1()
                        .min_w_0()
                        .gap(px(3.))
                        .child(
                            div()
                                .w_full()
                                .h(px(4.))
                                .rounded_full()
                                .bg(colors.divider)
                                .child(div().h_full().w(relative(fraction)).rounded_full().bg(
                                    if fraction >= 1. {
                                        colors.success
                                    } else {
                                        colors.accent
                                    },
                                )),
                        )
                        .child(
                            div()
                                .debug_selector(|| "progress-words".into())
                                .text_size(px(12.5))
                                .text_color(colors.text)
                                .child(headline),
                        )
                        .child(
                            div()
                                .text_size(px(11.5))
                                .text_color(colors.text_muted)
                                .child(counted),
                        ),
                )
                .into_any_element(),
        )
    }
}

/// Whether `key` is the key of the blocked-by property of `plan`.
pub(super) fn is_blocked_key(plan: Option<&NotePlan>, key: &str) -> bool {
    plan.and_then(|plan| plan.blocked_key.as_deref())
        .is_some_and(|blocked| blocked.eq_ignore_ascii_case(key))
}
