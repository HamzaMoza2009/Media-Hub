# Where the Flutter app differs from the web prototype

The app is a native rewrite, so a few things cannot be identical. This list is
kept up to date as the screens are compared side by side; nothing here is a
redesign, and everything else matches the prototype.

## Platform-wide

- **Type rendering.** The page and the app use the same two variable fonts
  (Inter, Space Grotesk) and the same sizes, weights and letter spacing, but the
  text rasterisers differ, so glyph shapes and line breaks can differ by a pixel
  or two. Line heights are the CSS multipliers.
- **Blur.** CSS `backdrop-filter: blur()` is reproduced with `BackdropFilter` at
  the same blur radius, but the sigma-to-radius mapping is approximate, so glass
  surfaces can look slightly softer or sharper.
- **Hover states.** The prototype's `:hover` and `:active` treatments are pointer
  affordances; the app keeps the pressed state on phones and uses the same
  colours, but a mouse hover has no equivalent unless the widget is a button.
- **Transitions.** Screen entry, the shimmer skeleton and the swipe hints run on
  Flutter's animation engine with the CSS durations, not the CSS curves exactly.
- **Scrollbars.** The prototype hides scrollbars; Flutter's `CustomScrollView`
  shows none either, but overscroll glow is a platform behaviour.

## Screen notes

To be filled in per screen as each one is compared against the browser build.
