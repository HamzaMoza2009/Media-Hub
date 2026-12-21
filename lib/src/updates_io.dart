import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

/// Desktop and mobile: a plain HTTP GET, no package needed beyond the launcher.
Future<String> fetchText(String url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  try {
    final req = await client.getUrl(Uri.parse(url));
    req.headers.set('Accept', 'application/vnd.github+json');
    final res = await req.close();
    if (res.statusCode != 200) {
      throw HttpException('status ${res.statusCode}', uri: Uri.parse(url));
    }
    return await res.transform(const SystemEncoding().decoder).join();
  } finally {
    client.close(force: true);
  }
}

/// Outside the browser a tap takes the published APK, which is what makes
/// Android offer the install. No permission and no file provider are involved.
Future<void> performUpdate(String? apkUrl) async {
  if (apkUrl == null || apkUrl.isEmpty) return;
  await launchUrl(Uri.parse(apkUrl), mode: LaunchMode.externalApplication);
}
