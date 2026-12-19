# Where the Flutter app differs from the web prototype

The app is a native rewrite, so a few things cannot be identical. This list is
kept up to date as the screens are compared side by side against the browser
build. Nothing here is a redesign, and everything else matches the prototype.

## Platform-wide

- **Type rendering.** The page and the app use the same two variable fonts
  (Inter, Space Grotesk) at the same sizes, weights and letter spacing, but the
  text rasterisers differ, so glyph shapes and line breaks can differ by a pixel
  or two. Line heights are the CSS multipliers.
- **Blur.** CSS `backdrop-filter: blur()` becomes `BackdropFilter` at the same
  blur radius, but the sigma-to-radius mapping is approximate, so the glass bars
  can look slightly softer or sharper.
- **Hover.** The prototype's `:hover` treatments are pointer affordances with no
  phone equivalent; the app keeps the pressed states and the same colours, but a
  mouse hover does not light a card up on desktop.
- **Transitions.** Screen entry, the shimmer skeleton and the swipe hints run on
  Flutter's animation engine with the CSS durations; the easing curves are close
  but not the CSS cubic-beziers.
- **Scrollbars and overscroll.** The prototype hides scrollbars and has no
  overscroll glow; the app hides scrollbars too but keeps the platform's
  overscroll behaviour.

## Screen by screen

### Sign in

- Matches: the two-column desktop composition, the three-line headline with the
  gradient middle line, the showreel tile with its REC chip and pill, the glass
  account card and its four rows, the school email button, the foot line, and
  the phone stack.
- Differs: the prototype centres the whole auth block vertically on desktop
  (`min-height:100vh`, `align-content:center`); the app lays it out from the top.

### Home

- Matches: the sidebar, the sticky glass top bar, the greeting with the accent
  name, the hero still with its chips, tags, split-weight title and meta line,
  the summary card below the hero, the mosaic tiles with their gradients and
  numerals, next deadlines, crew activity and the ask button.
- Differs: the sidebar's team line is a dot and the team name rather than the
  prototype's boxed `.side-team` chip.

### Tasks

- Matches: the kicker, the display title with the accent full stop, the counts
  line, the segmented filter with counts, the team chips for an admin, the swipe
  hint, the open pool with Claim, and the lanes with their dots and counts.
- Fixed during comparison: the tags and pills were stretching to the full card
  width, because a Flutter `Container` with an `alignment` expands to fill its
  parent. They hug their text now, as the CSS ones do.
