# Media Hub

Media Hub is the school media team's workspace: tasks, footage, the shared asset
library, team pages, an assistant, and a course-to-application flow for guests.
This repo packages that prototype as an app for **Android** and **Windows**.

The screens, English copy, colours, type sizes, radii, spacing, icons, seed data
and behaviour are the prototype's own, unchanged: 12 people, 3 teams, 17 tasks,
the library, the drive, the course modules, join requests, hash navigation, the
open pool with Claim and Release, swipe to change a task's status, filters with
counts, tree tasks with subtasks and progress, the create sheet, the scripted
assistant, the admin overview and approvals, the guest course and application,
and both light and dark themes.

## Download

**[Android APK](https://github.com/HamzaMoza2009/Media-Hub/releases/latest/download/media-hub-android.apk)** ·
**[Windows build](https://github.com/HamzaMoza2009/Media-Hub/releases/latest/download/media-hub-windows.zip)**

| Platform | File | How to run |
| --- | --- | --- |
| Android 7.0 and up | `media-hub-android.apk` | Open the file on the phone and allow installing from this source when Android asks. |
| Windows 10 and 11 | `media-hub-windows.zip` | Unzip the folder and run `media_hub.exe`. |

Both files are built by GitHub Actions on every push to `main` and published on
the [Releases page](../../releases). Windows needs the Microsoft Edge WebView2
runtime, which ships with Windows 11 and with current Windows 10 updates.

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

The layouts are responsive the way the prototype is: the sidebar and the two
column home appear above 1000px, and a phone gets the bottom tab bar.

## What the app does

- **Home**: the production hero for the team's current shoot, the count mosaic
  (my tasks, overdue, done, today, next deadline), a film strip of the crew's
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
- **Ask**: the scripted assistant, which answers from the same task, course and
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
  main.dart                  entry point
  src/app.dart               the app shell and the web view
  src/prototype_server.dart  serves assets/web over loopback HTTP
assets/web/                  the prototype itself: index.html, css/, js/, assets/
tool/patch_android_manifest.py
.github/workflows/build.yml  builds the APK and the Windows app, publishes both
docs/screenshots/            the captures above
```

The UI is the prototype, not a rewrite of it. `assets/web` holds the original
`index.html`, the four stylesheets, the three scripts, the photography and the
two typefaces, byte for byte as they are on the web. On launch the app starts a
small HTTP server on `127.0.0.1`, serves that folder from it, and shows it in a
web view. That keeps the relative asset paths, the `localStorage` theme key and
every CSS detail exactly as they render in a browser, and it gives Windows the
desktop layout instead of a stretched phone.

A Flutter rewrite with native widgets would have changed how the app looks: the
editorial type scale, the gradients, the blurred chrome, the film strip, the
conic progress ring and the swipe physics are all CSS. Handing over the same
build keeps the app identical, which is what this port is for.

Platform folders are not committed. The workflow runs `flutter create` for
`android` and `windows` on every build, so they always match the Flutter version
in use, then patches the Android manifest for the loopback server (INTERNET
permission and cleartext for `127.0.0.1`).

## Run it from source

```bash
flutter pub get
flutter create --platforms=android,windows --project-name media_hub --org com.mediahub .
python3 tool/patch_android_manifest.py   # Android only, after flutter create
flutter run -d windows                   # or: flutter run -d <android device>
```

Requires Flutter 3.38 or newer (Dart 3.10), the version the workflow uses. The APK and the Windows zip on the Releases page
need nothing installed.

## The web prototype

The browser version lives at
[hamzamoza2009.github.io/frame-media-team-preview](https://hamzamoza2009.github.io/frame-media-team-preview/)
and its code at
[HamzaMoza2009/frame-media-team-preview](https://github.com/HamzaMoza2009/frame-media-team-preview).
