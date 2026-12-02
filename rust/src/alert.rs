use crate::tokens::{hit_region, radius, spacing};
use gpui_kit::prelude::FluentBuilder;
use gpui_kit::*;

const CARD_WIDTH: f32 = 320.0;
const BODY_SIZE: f32 = 13.0;
const BODY_LINE: f32 = 16.0;
const MESSAGE_SIZE: f32 = 11.0;
const MESSAGE_LINE: f32 = 14.0;

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct FlatPalette {
    pub scrim: Hsla,
    pub card: Hsla,
    pub fill: Hsla,
    pub fill_hover: Hsla,
    pub fill_active: Hsla,
    pub text: Hsla,
    pub text_secondary: Hsla,
    pub accent: Hsla,
    pub on_accent: Hsla,
    pub destructive: Hsla,
}

impl FlatPalette {
    pub fn light() -> Self {
        Self {
            scrim: rgba(0x00000066).into(),
            card: rgb(0xffffff).into(),
            fill: rgb(0xf3f3f3).into(),
            fill_hover: rgb(0xe8e8e8).into(),
            fill_active: rgb(0xdcdcdc).into(),
            text: rgb(0x262626).into(),
            text_secondary: rgb(0x6e6e6e).into(),
            accent: rgb(0x0088ff).into(),
            on_accent: rgb(0xffffff).into(),
            destructive: rgb(0xff383c).into(),
        }
    }

    pub fn dark() -> Self {
        Self {
            scrim: rgba(0x00000099).into(),
            card: rgb(0x1e1e1e).into(),
            fill: rgb(0x292929).into(),
            fill_hover: rgb(0x333333).into(),
            fill_active: rgb(0x3d3d3d).into(),
            text: rgb(0xdfdfdf).into(),
            text_secondary: rgb(0x9a9a9a).into(),
            accent: rgb(0x0091ff).into(),
            on_accent: rgb(0xffffff).into(),
            destructive: rgb(0xff4245).into(),
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ActionRole {
    Normal,
    Primary,
    Cancel,
    Destructive,
}

pub fn flat_button(
    palette: &FlatPalette,
    id: impl Into<ElementId>,
    label: impl Into<SharedString>,
    role: ActionRole,
) -> Stateful<Div> {
    let (hover, active) = (palette.fill_hover, palette.fill_active);
    let base = div()
        .id(id)
        .flex()
        .flex_1()
        .items_center()
        .justify_center()
        .min_h(px(hit_region::POINTER))
        .px(px(spacing::X3))
        .py(px(spacing::X1))
        .rounded(px(radius::SM))
        .text_size(px(BODY_SIZE))
        .line_height(px(BODY_LINE))
        .cursor_pointer()
        .child(label.into());
    match role {
        ActionRole::Primary => base
            .bg(palette.accent)
            .text_color(palette.on_accent)
            .font_weight(FontWeight::BOLD)
            .hover(|style| style.opacity(0.92))
            .active(|style| style.opacity(0.84)),
        ActionRole::Destructive => base
            .bg(palette.fill)
            .text_color(palette.destructive)
            .font_weight(FontWeight::BOLD)
            .hover(move |style| style.bg(hover))
            .active(move |style| style.bg(active)),
        ActionRole::Normal | ActionRole::Cancel => base
            .bg(palette.fill)
            .text_color(palette.text)
            .hover(move |style| style.bg(hover))
            .active(move |style| style.bg(active)),
    }
}

pub fn flat_field(palette: &FlatPalette, focused: bool) -> Div {
    div()
        .flex()
        .items_center()
        .min_h(px(hit_region::POINTER))
        .px(px(spacing::X3))
        .rounded(px(radius::SM))
        .bg(if focused { palette.fill_active } else { palette.fill })
        .text_size(px(BODY_SIZE))
        .line_height(px(BODY_LINE))
        .text_color(palette.text)
}

pub fn flat_alert(
    palette: &FlatPalette,
    title: impl Into<SharedString>,
    message: Option<SharedString>,
    body: Option<AnyElement>,
    buttons: Vec<Stateful<Div>>,
) -> Stateful<Div> {
    debug_assert!(buttons.len() <= 3);
    let stacked = buttons.len() > 2;
    let mut buttons = buttons;
    if stacked {
        buttons.reverse();
    }
    let heading = div()
        .flex()
        .flex_col()
        .gap(px(spacing::X1))
        .child(
            div()
                .text_size(px(BODY_SIZE))
                .line_height(px(BODY_LINE))
                .font_weight(FontWeight::BOLD)
                .text_color(palette.text)
                .child(title.into()),
        )
        .when_some(message, |this, message| {
            this.child(
                div()
                    .text_size(px(MESSAGE_SIZE))
                    .line_height(px(MESSAGE_LINE))
                    .text_color(palette.text_secondary)
                    .child(message),
            )
        });
    let card = div()
        .id("flat-alert-card")
        .w(px(CARD_WIDTH))
        .max_w_full()
        .flex()
        .flex_col()
        .gap(px(spacing::X4))
        .p(px(spacing::X5))
        .rounded(px(radius::LG))
        .bg(palette.card)
        .child(heading)
        .when_some(body, |this, body| this.child(body))
        .child(
            div()
                .flex()
                .when(stacked, |this| this.flex_col())
                .gap(px(spacing::X2))
                .children(buttons),
        );
    div()
        .id("flat-alert")
        .absolute()
        .top_0()
        .left_0()
        .size_full()
        .flex()
        .items_center()
        .justify_center()
        .p(px(spacing::X6))
        .bg(palette.scrim)
        .occlude()
        .child(card)
}
