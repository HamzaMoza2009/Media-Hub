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

- Matches: the sidebar, the sticky glass top bar, the greeting (26px, the name
  in muted weight 500 exactly as the last stylesheet sets it), the hero still
  with its chips, tags, split-weight title and meta line,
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

## What the side-by-side pass changed

Compared at 1280x720 against the browser build, screen by screen. Everything
below was a real difference, measured off the live page's computed styles, and
has been corrected in the app.

- **Page heads.** The tasks head was 42px; the prototype's page title is 34px
  (`--t-h1`, letter-spacing -.035em, line-height 1.02). The team and profile
  heads are 40px in the prototype, with a smaller `.eyebrow` kicker (9.5px/600,
  letter-spacing .14em) than the other screens' `.kicker` (10.5px/700).
- **Home type.** The greeting is 26px with the name in muted weight 500, not
  accent colour. The hero title is 30px with its last word at weight 500 and
  72% white. The hero meta line is 13px. The mosaic numerals are 56px on the
  big tile, 34px on the overdue tile and 30px on the two small ones, with 11px
  uppercase labels.
- **Segmented controls.** The prototype's `.segment` is a flex row, so its
  buttons hug their text and sit at the left of a full-width track. The app had
  them stretched into equal halves.
- **In-page primary buttons.** `overhaul.css` hides `.btn.block` for new task
  and upload from 1000px up, because the top bar already carries that action.
  The app showed both at desktop.
- **Role notes.** `overhaul.css` sets `.role-note{display:none}`, so the "you
  see your own team's roster" and "assets are managed by the admin" lines never
  appear in the prototype. The app was showing them.
- **Assistant.** The prototype caps the chat head, the messages and the composer
  at 820px and centres them (`.chat-screen` media query), with a 28px head and
  12px message gap; the app had a 760px column with the head and composer full
  width. The chat also opens scrolled to the newest message, which the app now
  does too.

- **Pills.** Every pill in the prototype is `height:23px`, `border-radius:7px`,
  `padding:0 9px`, 12px/600 text with 5px dot (`overhaul.css` lifts the font to
  12px). The app had 25px tall, fully rounded pills with 10.5px text. Overdue
  pills use the prototype's `#ff8a72` on `rgba(224,52,47,.12)`.
- **Sidebar identity.** `.side-id` is a card: 140deg gradient from
  `rgba(255,90,46,.16)` to `rgba(124,77,214,.14)`, hairline white border,
  radius 16, 12px padding, 13.5px/650 name, 11.5px muted role. The team chip
  below it is a pill in `#ff7fa5` on `rgba(224,51,107,.14)`.
- **Desktop heroes.** `.detail-hero` and `.course-hero` are 300px tall with a
  20px radius from 1000px up (186px and 158px respectively on phones). The app
  had them at 250px and 158px on desktop.
- **Admin stats.** The first `.ast` tile is a gradient hero card
  (`base.css:879 .ast:first-child{background:var(--g-warm)}`, white text at 90%)
  and the other three are plain cards (radius `--r-card`, padding 15/15/13,
  `rgba(255,255,255,.05)`). Team progress fills are
  `linear-gradient(90deg, accent, #ff3d76)`; the app was filling with accent to
  `#ff8a5c`. The bar also has to stretch: the prototype's `.bar` is the full
  card width (939px at 1280), and a Flutter `Column` centres its children
  unless `crossAxisAlignment: stretch` is set.
- **Copy.** The sample-work chip on the application screen reads "Ready", not
  the status label "Done".

## Still to compare

- Admin overview, requests and task detail at desktop, against the live page.
- Every screen at 390x844, and every screen in the light theme.
- Home's hero block is taller in the app than in the page; the team roster rows
  are about 9px shorter. Both are layout geometry, still open.
- Application screen vertical rhythm: the prototype's fields sit lower (TEAM
  label at 196, button at 655) than the app's (197, 605), mostly because the
  sample-work drop is 89px tall in the page against 56px in the app.

## Measured with getComputedStyle (not eyeballed)

The numbers below come from running `getComputedStyle` and
`getBoundingClientRect` on the live prototype at 1280x720, then reading the
same positions off the app's screenshots.

- **Sign-in, desktop.** `.auth` is `max-width:1100px` but it is a shrink-to-fit
  grid inside a centred flex column, so it actually renders 726.8px wide
  (columns 381.56 / 345.23), centred horizontally *and* vertically
  (`min-height:100vh; align-content:center`). The app had a 1100px block pinned
  to the top. Fixed: 727px column, vertically centred, card column with a 22px
  right margin and no left padding, reel with 26px top and 30px right margins
  and 200px height.
- **Sign-in headline.** 40px at line-height 1.0 from 1000px up (44px / .94
  below it). The app used 44 / .94 everywhere.
- **Sign-in showreel.** The poster `<img>` never gets its `loaded` class
  (`overhaul.css:200 img{opacity:0}`), so the visible block is the container's
  fallback gradient: `linear-gradient(140deg,#2a1f2e,#151018 55%,#241a2c)` in
  dark, `linear-gradient(140deg,#e9dff0,#f6eef7 55%,#e6dcf2)` in light. The app
  was painting the photo.
- **Page heads sit lower in the page.** `.page-head` is `margin:8px 0 18px`
  with `padding:24px 18px 8px` at desktop (22px / 6px on phones), so the eyebrow
  starts 32px below the screen's own 8px top padding: y=117 against a 77px
  topbar. The app's heads start at y≈80. The gap compounds down the screen: on
  Tasks the prototype's "ALL TEAMS" is 29px under the topbar and its first card
  starts at 442, the app's are 14px and 383.
- **Topbar height.** 77px in the page (padding 18px top, 14px bottom) against
  72px in the app.

## Still open (visual, not yet fixed)

- The 15-40px vertical offset above: each screen's page head needs its own
  padding rather than one global value, because the page's heads differ
  (`margin:8px` + `padding:24px` on list screens, `padding:22px` on phones,
  different again for task detail and chat).
- Team roster rows are about 9px shorter than the page's, and the coloured left
  rail on roster rows is missing.
- Home's hero block is taller in the app.
- Approvals: avatar-to-name 12px in the app against 19px in the page, name-to-meta
  21 against 37.
- Tasks at phone width: team-filter chips a few px too wide, so "Photography"
  wraps.
- **Member home hero.** `.ed-hero` in overhaul.css (loaded last) is 360px light
  and 320px dark on desktop, 260px light and 320px dark on phones, radius 34
  dark / 28 light at desktop. The app had a flat 440 / 400 with a 34 radius.
- **Rail card heads** ("Next deadlines", "Crew activity") are `<h4>`, styled
  `--t-kicker` 9.5px, letter-spacing .14em, uppercase, muted. The app was
  drawing them at 13px sentence case.
