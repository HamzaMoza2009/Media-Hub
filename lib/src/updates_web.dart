// This file is only compiled for the web, where dart:html is the browser.
// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// The browser already has a fetch; nothing to add.
Future<String> fetchText(String url) async {
  final req = await html.HttpRequest.request(
    url,
    responseType: 'text',
    requestHeaders: const {'Accept': 'application/vnd.github+json'},
  );
  if (req.status != 200) {
    throw StateError('status ${req.status}');
  }
  return req.responseText ?? '';
}

/// The one thing a tap does on the web: load the app again.
Future<void> performUpdate(String? apkUrl) async {
  html.window.location.reload();
}
