import 'dart:convert';

import 'updates_io.dart' if (dart.library.js_interop) 'updates_web.dart' as platform;

/// The build number this copy was compiled with. The workflow passes it in, so
/// a copy can tell whether the published release is newer than itself.
const int appBuildNumber = int.fromEnvironment('BUILD_NUMBER', defaultValue: 0);

const String _releaseApi =
    'https://api.github.com/repos/HamzaMoza2009/Media-Hub/releases/latest';

class UpdateCheck {
  const UpdateCheck({required this.available, this.apkUrl});

  /// A newer build is published than the one running.
  final bool available;

  /// Where the published APK lives, when there is one.
  final String? apkUrl;
}

/// Reads the latest published release and compares its build number with this
/// copy's. Throws when the release cannot be read, and the row stays quiet.
Future<UpdateCheck> checkForUpdate() async {
  final body = await platform.fetchText(_releaseApi).timeout(const Duration(seconds: 8));
  final json = jsonDecode(body) as Map<String, dynamic>;
  final latest = _buildFromTag((json['tag_name'] as String?) ?? '');
  String? apk;
  final assets = json['assets'];
  if (assets is List) {
    for (final a in assets) {
      if (a is Map<String, dynamic>) {
        final name = (a['name'] as String?) ?? '';
        if (name.endsWith('.apk')) {
          apk = a['browser_download_url'] as String?;
          break;
        }
      }
    }
  }
  return UpdateCheck(available: appBuildNumber > 0 && latest > appBuildNumber, apkUrl: apk);
}

/// What a tap does: the browser reloads on the web, and on Android it takes the
/// APK so the system offers the install.
Future<void> runUpdate(UpdateCheck check) => platform.performUpdate(check.apkUrl);

/// `v1.0.0-42` carries its build number; an older plain tag counts as the first.
int _buildFromTag(String tag) {
  final dash = tag.lastIndexOf('-');
  if (dash < 0) return 0;
  return int.tryParse(tag.substring(dash + 1)) ?? 0;
}
