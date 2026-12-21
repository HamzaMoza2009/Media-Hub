import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app.dart';
import '../data/seed.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class Shell extends StatelessWidget {
  const Shell({super.key, required this.isDesktop, required this.child});

  final bool isDesktop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Android draws the app edge to edge, so without this the system status
    // bar sits on top of the topbar and the page starts under it. On the web
    // and on desktop the inset is zero, so nothing moves there.
    return SafeArea(
      top: true,
      bottom: false,
      child: _chrome(context),
    );
  }

  /// The tab bar floats over the page instead of taking a slice of it, so the
  /// page area keeps that much room at the bottom: the last card on every
  /// scrolling screen has to be able to clear the bar. Height 64, gap 14 above
  /// and below, plus whatever the device keeps for its own navigation strip.
  static const double _tabBarHeight = 64;
  static const double _tabBarGap = 14;

  Widget _chrome(BuildContext context) {
    if (!isDesktop) {
      final bottomInset = MediaQuery.of(context).padding.bottom;
      final barSpace = _tabBarHeight + _tabBarGap * 2 + bottomInset;
      return Stack(
        children: [
          Column(
            children: [
              const TopBar(isDesktop: false),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: barSpace),
                  child: child,
                ),
              ),
            ],
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: _tabBarGap + bottomInset,
            child: const TabBar(),
          ),
        ],
      );
    }
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Column(
            children: [
              const TopBar(isDesktop: true),
              Expanded(child: child),
            ],
          ),
        ),
      ],
    );
  }
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.onTap, this.white = false});

  final VoidCallback? onTap;
  final bool white;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              gradient: tok.logoGradient,
              borderRadius: BorderRadius.circular(9),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x52FF5A2E),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Center(
              child: MhIcon('aperture', size: 16, color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MEDIA',
                style: display(
                  14.5,
                  weight: 700,
                  em: .17,
                  color: white ? Colors.white : tok.text,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  'HUB',
                  style: display(14.5, weight: 700, em: .17, color: tok.accent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final user = state.user!;
    final items = state.navFor(user);
    final counts = state.capsFor;
    return Container(
      width: 236,
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x990A0A0D) : const Color(0xB8FFFFFF),
        border: Border(right: BorderSide(color: tok.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Brand(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: GestureDetector(
              onTap: () => state.go('/profile'),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment(-0.64, -0.77),
                    end: Alignment(0.64, 0.77),
                    colors: [Color(0x29FF5A2E), Color(0x247C4DD6)],
                  ),
                  border: Border.all(color: const Color(0x1AFFFFFF)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Av(user, size: 'sm'),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.firstName,
                            style: sans(
                              13.5,
                              weight: 650,
                              lh: 1.2,
                              color: tok.text,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              user.title,
                              style: sans(11.5, color: tok.muted),
                            ),
                          ),
                        ],
                      ),
                    ),
                    MhIcon('chevR', size: 14, color: tok.dim),
                  ],
                ),
              ),
            ),
          ),
          if (user.team.isNotEmpty && Seed.teams.containsKey(user.team))
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: tok.dark
                          ? const Color(0x24E0336B)
                          : const Color(0x1AC8265A),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: tok.dark
                                ? const Color(0xFFFF7FA5)
                                : const Color(0xFFC8265A),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          Seed.teams[user.team]!.name,
                          style: sans(
                            11.5,
                            weight: 600,
                            color: tok.dark
                                ? const Color(0xFFFF7FA5)
                                : const Color(0xFFC8265A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                for (final item in items)
                  _NavRow(
                    item: item,
                    active: item.path == '/tasks'
                        ? state.route.startsWith('/tasks')
                        : state.route == item.path,
                    count: item.path == '/requests'
                        ? (state.requests.isEmpty
                              ? null
                              : state.requests.length)
                        : item.path == '/tasks'
                        ? state.taskScope().length
                        : null,
                    caps: counts,
                    onTap: () => state.go(item.path),
                  ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: tok.line)),
            ),
            child: Text(
              'Prototype build · mock data',
              style: sans(11.5, color: tok.dim),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.item,
    required this.active,
    required this.onTap,
    this.count,
    required this.caps,
  });

  final NavItem item;
  final bool active;
  final VoidCallback onTap;
  final int? count;
  final Caps caps;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: active
              ? (tok.dark ? const Color(0x12FFFFFF) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active && tok.dark
                ? const Color(0x17FFFFFF)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            MhIcon(item.icon, size: 18, color: active ? tok.accent : tok.muted),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                item.label,
                style: sans(
                  14,
                  weight: 500,
                  em: -.01,
                  color: active ? tok.text : tok.muted,
                ),
              ),
            ),
            if (count != null) Text('$count', style: sans(11, color: tok.dim)),
          ],
        ),
      ),
    );
  }
}

class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final caps = state.capsFor;
    final path = state.route;
    Widget? action;
    // Below the desktop breakpoint the page carries its own full-width action,
    // so the topbar keeps one primary action per screen instead of repeating it.
    if (isDesktop && path == '/tasks' && caps.createTask) {
      action = Btn(
        label: 'New task',
        icon: 'plus',
        small: true,
        kind: BtnKind.primary,
        onTap: state.openCompose,
      );
    } else if (isDesktop &&
        path == '/library' &&
        (caps.manageLibrary || caps.createTask)) {
      action = Btn(
        label: 'Upload',
        icon: 'upload',
        small: true,
        onTap: () => state.toast('Upload is disabled in the prototype'),
      );
    }
    // The page ground runs behind the bar: no fill, no blur and no bottom
    // rule, so the gradient is continuous from the top edge down.
    return Container(
          padding: EdgeInsets.fromLTRB(
            isDesktop ? 30 : 18,
            isDesktop ? 18 : 14,
            isDesktop ? 30 : 18,
            isDesktop ? 14 : 12,
          ),
          child: Row(
            children: [
              if (!isDesktop && MediaQuery.sizeOf(context).width >= 700)
                const Brand(),
              Text(
                state.pageTitle(path),
                style: sans(
                  MediaQuery.sizeOf(context).width < 700 ? 17 : 15,
                  weight: 650,
                  em: -.01,
                  color: tok.text,
                ),
              ),
              const Spacer(),
              if (action != null) ...[action, const SizedBox(width: 8)],
              GestureDetector(
                onTap: () => state.setTheme('toggle'),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tok.dark
                        ? const Color(0x0FFFFFFF)
                        : const Color(0x99FFFFFF),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: tok.dark
                          ? const Color(0x1AFFFFFF)
                          : const Color(0xCCFFFFFF),
                    ),
                  ),
                  child: Center(
                    child: MhIcon(
                      state.isDark ? 'sun' : 'moon',
                      size: 17,
                      color: tok.dark ? tok.muted : tok.text,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Ask lives here now, so the bar carries one tab fewer.
              IconBtn(icon: 'sparkle', onTap: () => state.go('/assistant')),
              const SizedBox(width: 8),
              IconBtn(
                icon: 'bell',
                dot: !state.notifRead,
                onTap: state.openNotifications,
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => state.go('/profile'),
                child: Av(state.user!, size: 'sm'),
              ),
            ],
          ),
    );
  }
}

class TabBar extends StatelessWidget {
  const TabBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final items = state.navFor(state.user);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: tok.dark ? const Color(0xB8121218) : const Color(0xB3FFFFFF),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: tok.dark
                  ? const Color(0x1AFFFFFF)
                  : const Color(0x121A121E),
            ),
            boxShadow: tok.dark
                ? const [
                    BoxShadow(
                      color: Color(0x8C000000),
                      blurRadius: 50,
                      offset: Offset(0, 18),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x2E462846),
                      blurRadius: 40,
                      offset: Offset(0, 16),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final item in items)
                _TabItem(
                  item: item,
                  active: item.path == '/tasks'
                      ? state.route.startsWith('/tasks')
                      : state.route == item.path,
                  onTap: () => state.go(item.path),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final NavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Semantics(
      label: item.label,
      button: true,
      selected: active,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 50,
          padding: EdgeInsets.symmetric(horizontal: active ? 16 : 0),
          width: active ? null : 46,
          decoration: BoxDecoration(
            gradient: active ? tok.gHot : null,
            borderRadius: BorderRadius.circular(999),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x52FF4D6D),
                      blurRadius: 22,
                      offset: Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MhIcon(
                item.icon,
                size: active ? 18 : 20,
                color: active ? Colors.white : tok.muted,
              ),
              if (active) ...[
                const SizedBox(width: 7),
                Text(
                  item.label,
                  style: sans(11.5, weight: 650, color: Colors.white),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The page frame: the prototype's `.screen` padding, plus the max width the
/// editorial layout uses on wide windows.
class ScreenFrame extends StatelessWidget {
  const ScreenFrame({
    super.key,
    required this.slivers,
    this.flush = false,
    this.controller,
    this.headPad = false,
  });

  final List<Widget> slivers;
  final bool flush;
  final ScrollController? controller;

  /// Screens that open with a `.page-head` get the page's extra
  /// `margin:8px` + `padding:24px` (22px on phones) above the eyebrow.
  final bool headPad;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MhTheme.of(context).isDesktop;
    final double headTop = headPad ? 32 : 0;
    final EdgeInsets pad = isDesktop
        ? EdgeInsets.fromLTRB(
            flush ? 0 : 30,
            flush ? 0 : 8 + headTop,
            flush ? 0 : 30,
            56,
          )
        : EdgeInsets.fromLTRB(
            flush ? 0 : 18,
            flush ? 0 : 6 + headTop,
            flush ? 0 : 18,
            112,
          );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1140),
        child: CustomScrollView(
          controller: controller,
          slivers: [
            SliverPadding(
              padding: pad,
              sliver: SliverList(delegate: SliverChildListDelegate(slivers)),
            ),
          ],
        ),
      ),
    );
  }
}
