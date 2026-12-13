//! The plan's small marks, drawn the same wherever they show (board cards,
//! the Tasks view, the Schedule, the inspector): a priority chip and a thin
//! progress bar. What they say is `plan_chips_model.rs`.

use gpui_kit::component::{StyledExt as _, h_flex};
use gpui_kit::prelude::FluentBuilder as _;
use gpui_kit::*;
use kanso_engine::plan::Progress;

use crate::plan_chips_model::{ChipTone, progress_fraction, progress_text};
use crate::theme::Colors;
use crate::zoom::px;

/// A tone's text and fill colours.
pub fn tone_colors(tone: ChipTone, colors: &Colors) -> (Hsla, Hsla) {
    let (text, fill) = match tone {
        ChipTone::Urgent => (colors.danger, Hsla::from(colors.danger).opacity(0.14)),
        ChipTone::Soon => (colors.warning, Hsla::from(colors.warning).opacity(0.16)),
        ChipTone::Quiet => (colors.text_muted, Hsla::from(colors.fill)),
    };
    (Hsla::from(text), fill)
}

/// A priority's chip: its label on a tinted fill.
pub fn priority_chip(label: impl Into<SharedString>, tone: ChipTone, colors: &Colors) -> Div {
    let (text, fill) = tone_colors(tone, colors);
    div()
        .flex_none()
        .px(px(6.))
        .h(px(18.))
        .flex()
        .items_center()
        .rounded(px(5.))
        .bg(fill)
        .text_size(px(11.))
        .font_medium()
        .text_color(text)
        .child(label.into())
}

/// A thin bar `progress` of the way full, with its count (`7/12`) beside it.
pub fn progress_row(progress: Progress, colors: &Colors) -> Div {
    let fraction = progress_fraction(progress);
    h_flex()
        .w_full()
        .gap(px(6.))
        .items_center()
        .child(
            div()
                .flex_1()
                .min_w_0()
                .h(px(3.))
                .rounded_full()
                .bg(colors.divider)
                .child(
                    div()
                        .h_full()
                        .w(relative(fraction))
                        .rounded_full()
                        .bg(colors.accent)
                        .when(fraction >= 1., |el| el.bg(colors.success)),
                ),
        )
        .child(
            div()
                .flex_none()
                .text_size(px(11.))
                .text_color(colors.text_muted)
                .child(progress_text(progress)),
        )
}
