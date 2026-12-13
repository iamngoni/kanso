//! Plan settings: the dialog that says which of a notebook's properties mean
//! start, end, priority, blocked by, parent, milestone and done
//! (`kansoPlan`). A row per role, each with a picker of the properties that
//! fit it, None and New property…; the done row also ticks the values that
//! mean finished. Save writes the plan fields and any properties made here
//! in one revision (`Store::set_plan`); a refusal is shown in the sheet.
//!
//! What each row holds and what saving writes is `plan_settings_model.rs`.

use std::rc::Rc;
use std::sync::Arc;

use gpui_kit::component::WindowExt as _;
use gpui_kit::component::button::{Button, ButtonVariants as _};
use gpui_kit::component::checkbox::Checkbox;
use gpui_kit::component::menu::{DropdownMenu as _, PopupMenuItem};
use gpui_kit::component::{Sizable as _, StyledExt as _, h_flex, v_flex};
use gpui_kit::prelude::FluentBuilder as _;
use gpui_kit::*;
use kanso_core::plan::Role;
use kanso_core::schema::PropertyDef;
use kanso_store::{Origin, Store, StoreError};

use crate::plan_settings_model::{PlanDraft, SUBTITLE, TITLE, help};
use crate::theme::Colors;
use crate::zoom::px;

const DIALOG_WIDTH: f32 = 520.;
const LABEL_WIDTH: f32 = 96.;

/// Told when the plan fields were saved.
type SavedHandler = Rc<dyn Fn(&mut Window, &mut App)>;

pub struct PlanSettings {
    store: Arc<Store>,
    book_id: String,
    /// The notebook's properties as the sheet opened.
    defs: Vec<PropertyDef>,
    draft: PlanDraft,
    error: Option<String>,
    on_saved: SavedHandler,
}

impl PlanSettings {
    fn new(store: Arc<Store>, book_id: String, on_saved: SavedHandler) -> Self {
        let defs = store.notebook_properties(&book_id).unwrap_or_default();
        let spec = store.notebook_plan(&book_id).ok().flatten();
        let draft = PlanDraft::open(spec.as_ref(), &defs);
        PlanSettings {
            store,
            book_id,
            defs,
            draft,
            error: None,
            on_saved,
        }
    }

    #[cfg(test)]
    pub(crate) fn draft(&self) -> &PlanDraft {
        &self.draft
    }

    #[cfg(test)]
    pub(crate) fn error(&self) -> Option<&str> {
        self.error.as_deref()
    }

    /// Makes `role` name `key` (`None` for none).
    pub(crate) fn pick(&mut self, role: Role, key: Option<String>, cx: &mut Context<Self>) {
        self.error = None;
        self.draft.set(role, key);
        cx.notify();
    }

    /// "New property…" on `role`'s row.
    pub(crate) fn pick_new(&mut self, role: Role, cx: &mut Context<Self>) {
        self.error = self.draft.make_new(role, &self.defs).err();
        cx.notify();
    }

    /// "Use the usual names".
    pub(crate) fn use_usual_names(&mut self, cx: &mut Context<Self>) {
        self.error = self.draft.use_usual_names(&self.defs).err();
        cx.notify();
    }

    /// Ticks or unticks a value that means done.
    pub(crate) fn toggle_done(&mut self, value: &str, cx: &mut Context<Self>) {
        self.draft.toggle_done_value(value);
        cx.notify();
    }

    /// Writes the plan fields and the properties made here, in one revision.
    /// Returns whether it was saved; a refusal stays in the sheet.
    pub(crate) fn save(&mut self, window: &mut Window, cx: &mut Context<Self>) -> bool {
        if let Err(message) = self.draft.check(&self.defs) {
            self.error = Some(message);
            cx.notify();
            return false;
        }
        let saved = self.store.set_plan(
            &self.book_id,
            Some(&self.draft.spec),
            self.draft.new_props.clone(),
            Origin::Ui,
        );
        match saved {
            Ok(_) => {
                self.error = None;
                let on_saved = self.on_saved.clone();
                on_saved(window, cx);
                true
            }
            Err(err) => {
                self.error = Some(match err {
                    StoreError::Invalid(message) => message,
                    other => format!("Couldn't save the plan fields: {other}"),
                });
                cx.notify();
                false
            }
        }
    }

    /// What `role`'s picker shows: the property it names, or None.
    fn shown(&self, role: Role) -> String {
        match self.draft.key(role) {
            Some(key) if self.draft.is_missing(role, &self.defs) => format!("{key} (missing)"),
            Some(key) => key.to_owned(),
            None => "None".to_owned(),
        }
    }

    fn role_row(&self, ix: usize, role: Role, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let colors = Colors::get(cx);
        let view = cx.entity();
        let choices = self.draft.choices(role, &self.defs);
        let current = self.draft.key(role).map(str::to_owned);
        let can_make = crate::plan_settings_model::usual_property(role).is_some();
        let picker = Button::new(("plan-role", ix))
            .outline()
            .small()
            .label(self.shown(role))
            .dropdown_caret(true)
            .debug_selector(move || format!("plan-role-{ix}"))
            .dropdown_menu(move |menu, _, _| {
                let menu = choices.iter().fold(menu, |menu, choice| {
                    let (view, key) = (view.clone(), choice.key.clone());
                    let label = if choice.missing {
                        format!("{} (missing)", choice.key)
                    } else {
                        choice.key.clone()
                    };
                    menu.item(
                        PopupMenuItem::new(label)
                            .checked(
                                current
                                    .as_deref()
                                    .is_some_and(|c| c.eq_ignore_ascii_case(&choice.key)),
                            )
                            .on_click(move |_, _, cx| {
                                let key = key.clone();
                                view.update(cx, |this, cx| this.pick(role, Some(key), cx))
                            }),
                    )
                });
                let none = view.clone();
                let menu = menu.item(
                    PopupMenuItem::new("None")
                        .checked(current.is_none())
                        .on_click(move |_, _, cx| {
                            none.update(cx, |this, cx| this.pick(role, None, cx))
                        }),
                );
                if can_make {
                    let make = view.clone();
                    menu.item(
                        PopupMenuItem::new("New property…").on_click(move |_, _, cx| {
                            make.update(cx, |this, cx| this.pick_new(role, cx))
                        }),
                    )
                } else {
                    menu
                }
            });
        let ticks: Vec<AnyElement> = if role == Role::Done {
            self.draft
                .done_options(&self.defs)
                .into_iter()
                .enumerate()
                .map(|(at, option)| {
                    let view = cx.entity();
                    let value = option.clone();
                    Checkbox::new(("plan-done", at))
                        .label(option.clone())
                        .checked(self.draft.is_done_value(&option))
                        .on_click(move |_, _, cx| {
                            let value = value.clone();
                            view.update(cx, |this, cx| this.toggle_done(&value, cx))
                        })
                        .into_any_element()
                })
                .collect()
        } else {
            Vec::new()
        };
        v_flex()
            .gap(px(4.))
            .child(
                h_flex()
                    .gap(px(10.))
                    .items_center()
                    .child(
                        div()
                            .flex_none()
                            .w(px(LABEL_WIDTH))
                            .text_size(px(13.))
                            .font_medium()
                            .text_color(colors.text)
                            .child(role.label()),
                    )
                    .child(picker),
            )
            .child(
                div()
                    .pl(px(LABEL_WIDTH + 10.))
                    .text_size(px(11.5))
                    .text_color(colors.text_muted)
                    .child(help(role)),
            )
            .when(!ticks.is_empty(), |el| {
                el.child(
                    v_flex()
                        .pl(px(LABEL_WIDTH + 10.))
                        .gap(px(2.))
                        .debug_selector(|| "plan-done-values".into())
                        .children(ticks),
                )
            })
    }
}

impl Render for PlanSettings {
    fn render(&mut self, _: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let colors = Colors::get(cx);
        let rows: Vec<_> = Role::ALL
            .iter()
            .enumerate()
            .map(|(ix, role)| self.role_row(ix, *role, cx))
            .collect();
        v_flex()
            .gap(px(12.))
            .child(
                div()
                    .text_size(px(12.5))
                    .text_color(colors.text_muted)
                    .child(SUBTITLE),
            )
            .children(rows)
            .when_some(self.error.clone(), |el, error| {
                el.child(
                    div()
                        .debug_selector(|| "plan-error".into())
                        .text_size(px(12.))
                        .text_color(colors.warning)
                        .child(error),
                )
            })
    }
}

/// Opens Plan settings for notebook `book_id`. `on_saved` hears when the
/// plan fields were written. Returns the sheet's body.
pub fn open_dialog(
    store: Arc<Store>,
    book_id: String,
    window: &mut Window,
    cx: &mut App,
    on_saved: impl Fn(&mut Window, &mut App) + 'static,
) -> Entity<PlanSettings> {
    let dialog = cx.new(|_| PlanSettings::new(store, book_id, Rc::new(on_saved)));
    let body = dialog.clone();
    let footer_view = dialog.clone();
    window.open_alert_dialog(cx, move |alert, _, _| {
        let (usual, save) = (footer_view.clone(), footer_view.clone());
        alert
            .title(TITLE)
            .width(px(DIALOG_WIDTH))
            .child(body.clone())
            .footer(
                h_flex()
                    .w_full()
                    .gap(px(8.))
                    .child(
                        Button::new("plan-usual-names")
                            .small()
                            .ghost()
                            .label("Use the usual names")
                            .debug_selector(|| "plan-usual-names".into())
                            .on_click(move |_, _, cx| {
                                usual.update(cx, |this, cx| this.use_usual_names(cx))
                            }),
                    )
                    .child(div().flex_1())
                    .child(
                        Button::new("plan-cancel")
                            .small()
                            .label("Cancel")
                            .debug_selector(|| "plan-cancel".into())
                            .on_click(|_, window, cx| window.close_dialog(cx)),
                    )
                    .child(
                        Button::new("plan-save")
                            .small()
                            .primary()
                            .label("Save")
                            .debug_selector(|| "plan-save".into())
                            .on_click(move |_, window, cx| {
                                let saved = save.update(cx, |this, cx| this.save(window, cx));
                                if saved {
                                    window.close_dialog(cx);
                                }
                            }),
                    ),
            )
    });
    dialog
}
