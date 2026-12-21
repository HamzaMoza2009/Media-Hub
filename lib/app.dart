import 'package:flutter/material.dart';

import 'screens/admin.dart';
import 'screens/apply.dart';
import 'screens/assistant.dart';
import 'screens/course.dart';
import 'screens/create_task.dart';
import 'screens/home.dart';
import 'screens/library.dart';
import 'screens/profile.dart';
import 'screens/requests.dart';
import 'screens/signin.dart';
import 'screens/status.dart';
import 'screens/task_detail.dart';
import 'screens/tasks.dart';
import 'screens/team.dart';
import 'overlays/overlays.dart';
import 'shell/shell.dart';
import 'state/app_state.dart';
import 'theme/tokens.dart';

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope missing');
    return scope!.notifier!;
  }
}

class MediaHubApp extends StatefulWidget {
  const MediaHubApp({super.key});

  @override
  State<MediaHubApp> createState() => _MediaHubAppState();
}

class _MediaHubAppState extends State<MediaHubApp> {
  final AppState state = AppState();

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final tok = state.isDark ? Tok.darkTok : Tok.lightTok;
          return MaterialApp(
            title: 'Media Hub',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              brightness: state.isDark ? Brightness.dark : Brightness.light,
              fontFamily: kSans,
              scaffoldBackgroundColor: tok.bg,
              useMaterial3: false,
            ),
            home: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 1000;
                return MhTheme(
                  tok: tok,
                  isDesktop: isDesktop,
                  child: _Root(isDesktop: isDesktop),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root({required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final user = state.user;
    if (user == null) {
      return Material(
        color: tok.bg,
        child: Container(
          decoration: tok.ground(),
          child: Stack(
            children: [
              if (tok.dark) const _HeaderGlow(),
              const Positioned.fill(child: SignInScreen()),
              const _ToastLayer(),
            ],
          ),
        ),
      );
    }
    return Material(
      color: tok.bg,
      child: Container(
        decoration: tok.ground(),
        child: Stack(
          children: [
            if (tok.dark) const _HeaderGlow(),
            Positioned.fill(
              // The prototype calls window.scrollTo(0, 0) on every navigation,
              // so a fresh key per route keeps each page starting at the top.
              child: Shell(
                isDesktop: isDesktop,
                child: KeyedSubtree(key: ValueKey(state.route), child: _screenFor(context, state)),
              ),
            ),
            const Positioned.fill(child: OverlayHost()),
            const _ToastLayer(),
          ],
        ),
      ),
    );
  }

  Widget _screenFor(BuildContext context, AppState state) {
    if (state.loading) return const SkeletonScreen();
    final path = state.route;
    if (path == '/home') return const HomeScreen();
    if (path == '/tasks') return const TasksScreen();
    if (path == '/new-task') return const CreateTaskScreen();
    if (path.startsWith('/tasks/')) {
      final id = path.split('/')[2];
      if (isDesktop) return TaskDetailScreen(taskId: id);
      return const TasksScreen();
    }
    if (path == '/library') return const LibraryScreen();
    if (path == '/team') return const TeamScreen();
    if (path == '/assistant') return const AssistantScreen();
    if (path == '/admin') return const AdminScreen();
    if (path == '/requests') return const RequestsScreen();
    if (path == '/course') return const CourseScreen();
    if (path == '/status') return const StatusScreen();
    if (path == '/apply') return const ApplyScreen();
    if (path == '/profile') return const ProfileScreen();
    return const HomeScreen();
  }
}

class _ToastLayer extends StatelessWidget {
  const _ToastLayer();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final message = state.toastMessage;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 96,
      child: IgnorePointer(
        child: Center(
          child: AnimatedOpacity(
            opacity: message == null ? 0 : 1,
            duration: const Duration(milliseconds: 220),
            child: AnimatedSlide(
              offset: message == null ? const Offset(0, .45) : Offset.zero,
              duration: const Duration(milliseconds: 220),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 520),
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                decoration: BoxDecoration(
                  color: tok.dark ? const Color(0xF51C1C24) : const Color(0xF21C1C24),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tok.dark ? tok.line2 : const Color(0x26FFFFFF)),
                  boxShadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 34, offset: Offset(0, 14))],
                ),
                child: Text(
                  message ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: sans(12, weight: 500, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A faint warm glow behind the top of the page, so the header sits in light
/// rather than on flat black. It never reaches the content further down.
class _HeaderGlow extends StatelessWidget {
  const _HeaderGlow();

  @override
  Widget build(BuildContext context) {
    // Painted over the whole window rather than in a fixed box: a box has an
    // edge, and where the glow had not faded out yet that edge showed as a band
    // across the page.
    return const Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.92),
              radius: 0.75,
              colors: [Color(0x1F7C4DD6), Color(0x007C4DD6)],
            ),
          ),
        ),
      ),
    );
  }
}
