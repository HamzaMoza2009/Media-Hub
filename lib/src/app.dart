import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'prototype_server.dart';

/// The prototype's dark background, so the window never flashes white.
const Color _darkBackground = Color(0xFF08080B);

void runMediaHub() {
  runApp(const MediaHubApp());
}

class MediaHubApp extends StatelessWidget {
  const MediaHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Media Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _darkBackground,
        useMaterial3: false,
      ),
      home: const PrototypeScreen(),
    );
  }
}

/// Hosts the bundled prototype in a web view.
///
/// The screen is the prototype: every view, style and interaction in
/// `assets/web` is the original build, unmodified.
class PrototypeScreen extends StatefulWidget {
  const PrototypeScreen({super.key});

  @override
  State<PrototypeScreen> createState() => _PrototypeScreenState();
}

class _PrototypeScreenState extends State<PrototypeScreen> {
  PrototypeServer? _server;
  String? _error;

  /// The prototype's own page colour, read from the page so the status bar and
  /// navigation bar areas match whichever theme is showing.
  Color _pageColor = _darkBackground;

  /// Reports the page background and re-reports it whenever the theme changes.
  /// The prototype switches theme by rewriting `data-theme` on `<html>`.
  static const String _watchTheme = '''
(function () {
  function report() {
    try {
      var bg = getComputedStyle(document.body).backgroundColor;
      if (window.flutter_inappwebview && bg) {
        window.flutter_inappwebview.callHandler('pageColor', bg);
      }
    } catch (e) {}
  }
  report();
  if (!window.__mhThemeWatch) {
    window.__mhThemeWatch = new MutationObserver(report);
    window.__mhThemeWatch.observe(document.documentElement, {
      attributes: true,
      attributeFilter: ['data-theme']
    });
  }
})();
''';

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final server = await PrototypeServer.start();
      if (!mounted) {
        await server.close();
        return;
      }
      setState(() => _server = server);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = '$error');
    }
  }

  /// `rgb(r, g, b)` or `rgba(r, g, b, a)` from the page to a Flutter colour.
  void _readPageColor(Object? value) {
    if (value is! String) return;
    final match = RegExp(r'rgba?\(([^)]+)\)').firstMatch(value);
    if (match == null) return;
    final parts = match.group(1)!.split(',').map((p) => p.trim()).toList();
    if (parts.length < 3) return;
    final channels = <int>[];
    for (final part in parts.take(3)) {
      final number = double.tryParse(part);
      if (number == null) return;
      channels.add(number.round().clamp(0, 255));
    }
    final color = Color.fromARGB(255, channels[0], channels[1], channels[2]);
    if (color == _pageColor || !mounted) return;
    setState(() => _pageColor = color);
  }

  @override
  Widget build(BuildContext context) {
    final server = _server;
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Media Hub could not start.\n\n$_error',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF9393A1),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ),
      );
    }
    if (server == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      backgroundColor: _pageColor,
      body: SafeArea(
        child: InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri(server.entryUrl)),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            domStorageEnabled: true,
            databaseEnabled: true,
            transparentBackground: false,
            supportZoom: false,
            disableContextMenu: true,
            isInspectable: kDebugMode,
          ),
          onWebViewCreated: (controller) {
            controller.addJavaScriptHandler(
              handlerName: 'pageColor',
              callback: (args) {
                if (args.isNotEmpty) _readPageColor(args.first);
                return null;
              },
            );
          },
          onLoadStop: (controller, url) {
            controller.evaluateJavascript(source: _watchTheme);
          },
        ),
      ),
    );
  }
}
