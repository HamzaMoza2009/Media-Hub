<img src="icons/readme-icon.png" width="88" align="left" alt="Media Hub icon" hspace="16" vspace="4">

# Media Hub

Media Hub is the school media team's workspace: tasks, footage, the shared asset
library, team pages, an assistant, and a course-to-application flow for guests.
This repo is that prototype rewritten as a native Flutter app for **Android** and
**Windows**.

Same screens, same English copy word for word, same colours, type sizes, radii,
spacing and icons, same seed data (12 people, 3 teams, 17 tasks, the library, the
drive, the course modules, join requests), and the same behaviour: hash-style
navigation, the open pool with Claim and Release, swipe a card to change its
status, filters with counts, tree tasks with subtasks and progress, the create
sheet that starts unowned, the scripted assistant, the admin overview and
approvals, the guest course and application, and both light and dark themes.

## Download

**[Android APK](https://github.com/HamzaMoza2009/Media-Hub/releases/latest/download/media-hub-android.apk)** ·
**[Windows build](https://github.com/HamzaMoza2009/Media-Hub/releases/latest/download/media-hub-windows.zip)**

| Platform | File | How to run |
| --- | --- | --- |
| Android 7.0 and up | `media-hub-android.apk` | Open the file on the phone and allow installing from this source when Android asks. |
| Windows 10 and 11 | `media-hub-windows.zip` | Unzip the folder and run `media_hub.exe`. |

Both files are built by GitHub Actions on every push to `main` and published on
the [Releases page](../../releases).

Pick any account on the sign-in screen to look around:

| Account | Role |
| --- | --- |
| Miss Maha Hassan | admin: every team, approvals, library management |
| Omar Khaled | lead: Graphic Design, can create and assign inside the team |
| Salma Tamer | member: her team's tasks, the library, the assistant |
| Hamza Moustafa | guest: the course and his application only |

Nothing is sent anywhere. There is no backend and no stored data.

## Screenshots

Desktop (Windows):

![Home](docs/screenshots/02-home-desktop.png)
![Tasks](docs/screenshots/03-tasks-desktop.png)
![Task detail](docs/screenshots/04-task-detail-desktop.png)
![Library](docs/screenshots/05-library-desktop.png)
![Admin overview](docs/screenshots/06-admin-desktop.png)
![Assistant](docs/screenshots/07-assistant-desktop.png)

Sign in, and the same screens on a phone:

![Sign in](docs/screenshots/01-signin-desktop.png)
![Home on a phone](docs/screenshots/08-home-mobile.png)
![Tasks on a phone](docs/screenshots/09-tasks-mobile.png)

The layouts are responsive the way the prototype is: a sidebar and the two column
home above 1000px, the floating pill tab bar below it.

## What the app does

- **Home**: the production hero for the team's current shoot, the count mosaic
  (my tasks, overdue, done, today, next deadline), the film strip of the crew's
  latest frames, next deadlines and crew activity.
- **Tasks**: all, normal, tree and mine filters with counts; the open pool where
  unowned work waits for a Claim; lanes for in progress, in review, to do and
  done. Swipe a card left or right to move it through those states.
- **Task detail**: hero still, owner, team, priority and due date, the subtask
  timeline and legend, subtask checkboxes, attachments and comments.
- **Library**: Team Drive (every file) and Assets (brand material), with search,
  categories, download and share.
- **Team**: the three crews, their leads, members and open counts, plus the
  guests in the course for an admin.
- **Ask**: the scripted assistant, answering from the same task, course and
  application data.
- **Admin**: overview stats, progress by team, who finished what, join requests
  and approvals.
- **Guest**: the six-module course, the application form, and the status of an
  application that was sent.
- **Profile**: role, team, stats, appearance (light and dark, remembered), and
  sign out.

## How it is built

```
lib/
  main.dart            entry point
  app.dart             app root, routing, toast layer, overlay host
  theme/tokens.dart    every colour, radius, shadow and gradient from the CSS
  data/models.dart     people, teams, tasks, subtasks, assets, course, requests
  data/seed.dart       the prototype's seed data, item for item
  state/app_state.dart state, capabilities, navigation and every action
  state/assistant.dart the scripted replies, string for string
  shell/shell.dart     sidebar, top bar, floating tab bar, page frame
  screens/             sign in, home, tasks, task detail, library, team,
                       assistant, admin, requests, course, status, apply, profile
  widgets/             icons (the prototype's SVG paths), avatars, pills, tags,
                       progress bars, buttons, the chat markup renderer
  overlays/            create task, share, notifications
assets/img/            the prototype's photography
assets/fonts/          Inter and Space Grotesk, the same two faces the page loads
prototype/             the original web build this app ports, unmodified
```

`theme/tokens.dart` carries the values straight out of `base.css`, `screens.css`,
`overhaul.css` and `fixes.css`: `#ff5a2e` for the accent, `#e0336b` / `#0f9b8e` /
`#7c4dd6` for the three team rails, 20px cards, 28px screens, 999px pills, the
`--t-body` 16.5px card titles and `--t-meta` 13px meta lines, and the gradients
with their CSS stops and angles. `prototype/` is there to compare against.

Platform folders are not committed: the workflow runs `flutter create` for
`android` and `windows` on every build, so they always match the Flutter version
in use.

## Run it from source

```bash
flutter pub get
flutter create --platforms=android,windows --project-name media_hub --org com.mediahub .
flutter run -d windows                   # or: flutter run -d <android device>
```

Requires Flutter 3.38 or newer (Dart 3.10), the version the workflow uses.

## Where the port differs from the browser

A Flutter app cannot reproduce CSS pixel for pixel. The differences that remain
are listed in [PORTING.md](PORTING.md), screen by screen, with what the browser
does and what the app does instead.

## The web prototype

The browser version lives at
[hamzamoza2009.github.io/frame-media-team-preview](https://hamzamoza2009.github.io/frame-media-team-preview/)
and its code at
[HamzaMoza2009/frame-media-team-preview](https://github.com/HamzaMoza2009/frame-media-team-preview).
