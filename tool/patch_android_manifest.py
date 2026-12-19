#!/usr/bin/env python3
"""Patch the generated Android manifest for the bundled prototype.

`flutter create` writes a release manifest without the INTERNET permission and
without cleartext HTTP. The app serves its bundled prototype from a loopback
HTTP server (see lib/src/prototype_server.dart), so the release build needs:

  * android.permission.INTERNET: required for any socket, loopback included.
  * android:usesCleartextTraffic="true": Android 9+ refuses http:// URLs,
    loopback included, unless the app allows cleartext.

Both are added here instead of committing the whole android/ folder, so the
platform files stay the ones Flutter generates for the toolchain in use.
"""

from pathlib import Path
import sys

MANIFEST = Path("android/app/src/main/AndroidManifest.xml")

INTERNET = '    <uses-permission android:name="android.permission.INTERNET" />\n'
CLEARTEXT = '        android:usesCleartextTraffic="true"\n'


def main() -> int:
    if not MANIFEST.is_file():
        print(f"missing {MANIFEST}; run flutter create first", file=sys.stderr)
        return 1

    text = MANIFEST.read_text(encoding="utf-8")
    original = text

    if 'android.permission.INTERNET' not in text:
        anchor = "    <application"
        if anchor not in text:
            print("could not find the <application> tag", file=sys.stderr)
            return 1
        text = text.replace(anchor, INTERNET + anchor, 1)

    if 'usesCleartextTraffic' not in text:
        anchor = '        android:label="'
        index = text.find(anchor)
        if index == -1:
            print("could not find android:label on <application>", file=sys.stderr)
            return 1
        text = text[:index] + CLEARTEXT + text[index:]

    if text != original:
        MANIFEST.write_text(text, encoding="utf-8")
        print("patched AndroidManifest.xml")
    else:
        print("AndroidManifest.xml already patched")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
