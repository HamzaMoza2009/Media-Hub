import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Serves the bundled prototype over loopback HTTP.
///
/// The prototype in `assets/web` is the original build: `index.html` loads
/// `css/base.css`, `css/screens.css`, `css/overhaul.css`, `css/fixes.css`,
/// `js/data.js`, `js/views.js` and `js/app.js` with relative URLs. Serving the
/// folder from a real origin keeps those URLs, the relative image and font
/// paths, and the `localStorage` theme key (`mh-theme`) working exactly as they
/// do in a browser.
class PrototypeServer {
  PrototypeServer._(this._server, this._files);

  final HttpServer _server;

  /// URL path (for example `/css/base.css`) to asset key.
  final Map<String, String> _files;

  static const String _root = 'assets/web/';

  String get baseUrl => 'http://127.0.0.1:${_server.port}';

  /// The address the web view opens.
  String get entryUrl => '$baseUrl/index.html';

  static Future<PrototypeServer> start() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final files = <String, String>{};
    for (final key in manifest.listAssets()) {
      if (!key.startsWith(_root)) continue;
      files['/${key.substring(_root.length)}'] = key;
    }
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final instance = PrototypeServer._(server, files);
    server.listen(instance._handle);
    return instance;
  }

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    try {
      final path = request.uri.path.isEmpty ? '/index.html' : request.uri.path;
      final key = _files[path == '/' ? '/index.html' : path];
      if (key == null) {
        response.statusCode = HttpStatus.notFound;
        response.headers.contentType = ContentType.text;
        response.write('Not found: $path');
        await response.close();
        return;
      }
      final ByteData data = await rootBundle.load(key);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      response.headers.set(HttpHeaders.contentTypeHeader, _contentType(path));
      response.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      response.headers.contentLength = bytes.length;
      response.add(bytes);
      await response.close();
    } catch (error) {
      response.statusCode = HttpStatus.internalServerError;
      try {
        response.write('$error');
        await response.close();
      } catch (_) {
        // The client went away; nothing left to do.
      }
    }
  }

  static String _contentType(String path) {
    final dot = path.lastIndexOf('.');
    final extension = dot == -1 ? '' : path.substring(dot + 1).toLowerCase();
    switch (extension) {
      case 'html':
        return 'text/html; charset=utf-8';
      case 'css':
        return 'text/css; charset=utf-8';
      case 'js':
        return 'text/javascript; charset=utf-8';
      case 'json':
        return 'application/json; charset=utf-8';
      case 'svg':
        return 'image/svg+xml';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'woff2':
        return 'font/woff2';
      case 'woff':
        return 'font/woff';
      default:
        return 'application/octet-stream';
    }
  }

  Future<void> close() => _server.close(force: true);
}
