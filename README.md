# FlatKit

A flat design system for SwiftUI apps (iPhone, iPad, Mac) and for Rust desktop apps built on GPUI. It ships design tokens and a borderless alert. Sizes follow Apple's Human Interface Guidelines (HIG).

![The flat alert in light and dark appearance](docs/alert.png)

## The style

- No shadows, no borders, no divider lines.
- Depth and state show as fill tiers: a focused, hovered or pressed control gets a stronger fill.
- Hit regions follow HIG: 44×44 pt for touch, 28×28 pt for a pointer.
- Spacing sits on a 4 pt grid. Corner radii come from one short scale.

## Tokens

| Token | Values | Swift | Rust |
|---|---|---|---|
| Spacing | 4, 8, 12, 16, 20, 24, 32, 40, 48 | `Spacing.x1` … `Spacing.x12` | `tokens::spacing::X1` … `X12` |
| Radius | 8, 12, 16, 24 | `Radius.sm` … `Radius.xl` | `tokens::radius::SM` … `XL` |
| Hit region | 44 touch, 28 pointer | `TouchTarget.hitRegion` | `tokens::hit_region::TOUCH`, `POINTER` |
| Smallest visual | 28 touch, 20 pointer | `TouchTarget.minimumVisual` | `tokens::hit_region::TOUCH_MINIMUM_VISUAL`, `POINTER_MINIMUM_VISUAL` |

The number in a spacing name is a multiple of 4: `x4` is 16. In Swift, `TouchTarget` picks the pointer values on macOS and the touch values elsewhere.

## Swift

Requires iOS 17 or macOS 14.

```swift
.package(url: "https://github.com/mantrandev/flatkit", branch: "main")
```

```swift
import FlatKit
import SwiftUI

struct FilterScreen: View {
    @State private var isSaving = false
    @State private var name = ""
    @FocusState private var isNameFocused: Bool

    var body: some View {
        Button("Save filter") { isSaving = true }
            .flatAlert("Save filter", isPresented: $isSaving, actions: [
                FlatAlertAction("Cancel", role: .cancel),
                FlatAlertAction("Save", role: .primary) { save(name) }
            ]) {
                TextField("Name", text: $name)
                    .textFieldStyle(.plain)
                    .focused($isNameFocused)
                    .flatAlertField(isFocused: isNameFocused)
            }
    }

    private func save(_ name: String) {}
}
```

Attach `flatAlert` to the root view of the screen or window, so the scrim covers everything.

What the alert does for you:

- VoiceOver treats it as modal and lands on the title.
- Return runs the `.primary` action. Escape and the VoiceOver escape gesture run `.cancel`.
- Two buttons sit side by side, cancel first. Three buttons, long labels and accessibility text sizes stack them, primary on top.
- A `.destructive` action is red text on a neutral fill and is never the Return key.
- The primary label turns black in dark appearance with Increase Contrast on.
- It fades in and out, and a tap on the scrim leaves it open.

`hitRegion()` gives any small control a full hit region:

```swift
Image(systemName: "xmark")
    .frame(width: TouchTarget.minimumVisual, height: TouchTarget.minimumVisual)
    .hitRegion()
```

## Rust

The crate lives in `rust/`. The alert targets [gpui-kit](https://github.com/longbridge/gpui-kit) 0.12.

```toml
flatkit = { git = "https://github.com/mantrandev/flatkit" }
```

For the tokens alone, without GPUI:

```toml
flatkit = { git = "https://github.com/mantrandev/flatkit", default-features = false }
```

```rust
use flatkit::alert::{ActionRole, FlatPalette, flat_alert, flat_button};

let palette = FlatPalette::dark();
let cancel = flat_button(&palette, "cancel", "Cancel", ActionRole::Cancel)
    .on_click(cx.listener(|this, _, _, cx| this.close_alert(cx)));
let delete = flat_button(&palette, "delete", "Delete", ActionRole::Destructive)
    .on_click(cx.listener(|this, _, _, cx| this.delete_filter(cx)));

flat_alert(
    &palette,
    "Delete this filter?",
    Some("This cannot be undone.".into()),
    None,
    vec![cancel, delete],
)
```

`flat_alert` returns the scrim with the card centered in it; add it as the last child of your root element. Pass buttons cancel first. `flat_field` gives an input the same borderless fill.

GPUI has no system colors, so `FlatPalette::light()` and `FlatPalette::dark()` carry fixed values; replace any field to match your theme. Key handling is yours: bind Return to the primary action and Escape to cancel in your app's keymap.

## Development

```sh
swift build && swift test
cd rust && cargo test
```

## License

MIT. See [LICENSE](LICENSE).
