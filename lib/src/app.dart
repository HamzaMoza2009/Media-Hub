import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'prototype_server.dart';

/// The prototype's own background colour, so the window never flashes white.
const Color _background = Color(0xFF08080B);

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
        scaffoldBackgroundColor: _background,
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
              style: const TextStyle(color: Color(0xFF9393A1), fontSize: 13, height: 1.5),
            ),
          ),
        ),
      );
    }
    if (server == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      body: InAppWebView(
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
      ),
    );
  }
}
