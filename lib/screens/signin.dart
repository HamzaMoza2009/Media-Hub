import 'package:flutter/material.dart';

import '../app.dart';
import '../data/seed.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import '../shell/shell.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;

    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Kicker('School media team'),
        const SizedBox(height: 14),
        const _GradientHeadline(),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            'Tasks, footage and the shared asset library for the photo, design and editing crew.',
            style: sans(13, lh: 1.55, color: tok.muted),
          ),
        ),
      ],
    );

    final reel = Padding(
      padding: EdgeInsets.fromLTRB(22, isDesktop ? 26 : 22, isDesktop ? 30 : 22, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          height: isDesktop ? 200 : 158,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The prototype's poster image never paints (its `img.loaded`
              // class never lands), so what shows is the container's fallback
              // gradient from screens.css.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-0.5, -1),
                    end: const Alignment(0.5, 1),
                    colors: tok.dark
                        ? const [Color(0xFF2A1F2E), Color(0xFF151018), Color(0xFF241A2C)]
                        : const [Color(0xFFE9DFF0), Color(0xFFF6EEF7), Color(0xFFE6DCF2)],
                    stops: const [0, .55, 1],
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [Color(0x0F0A060E), Color(0x8C0A060E)],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  height: 26,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: const Color(0x750C0810),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0x38FFFFFF)),
                  ),
                  child: Row(
                    children: [
                      Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFFFF3B2F), shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text('REC', style: sans(9, weight: 700, em: .13, color: Colors.white)),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                bottom: 13,
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: const Color(0x38FFFFFF),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x66FFFFFF)),
                      ),
                      child: const Center(child: MhIcon('play', size: 11, color: Colors.white)),
                    ),
                    const SizedBox(width: 8),
                    Text('SHOWREEL · 1:12', style: sans(10, weight: 700, em: .12, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Everyone on the roster can sign in, in the order the team reads: the
    // admin, then the leads, then the members, then the guests. Anyone added
    // by an approved join request is on the roster, so they appear here too.
    final accounts = <List<String>>[
      for (final role in ['admin', 'lead', 'member', 'guest'])
        for (final p in state.roster.where((p) => p.role == role))
          [p.id, _accountHint(p.role, p.team)],
    ];

    final card = Padding(
      padding: EdgeInsets.fromLTRB(0, isDesktop ? 18 : 20, isDesktop ? 22 : 16, 0),
      child: Glass(
        radius: 28,
        blur: 30,
        color: tok.glassAuthCard,
        border: tok.dark ? const Color(0x17FFFFFF) : const Color(0xD9FFFFFF),
        shadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 60, offset: Offset(0, 26))],
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final account in accounts)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: _AccountRow(
                  id: account[0],
                  hint: account[1],
                  onTap: () => state.signIn(account[0]),
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Btn(
                    label: 'School email',
                    icon: 'mail',
                    onTap: () => state.signIn('omar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
          child: Row(
            children: [
              const Brand(),
              const Spacer(),
              IconBtn(icon: state.isDark ? 'sun' : 'moon', onTap: () => state.setTheme('toggle')),
            ],
          ),
        ),
        if (isDesktop)
          // `.auth-card` is `margin:30px 22px 0 0` from the top of the grid's
          // second row, and `.auth-head` adds its own 40px inside that row, so
          // the card starts about 22px above the eyebrow.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 105,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(padding: const EdgeInsets.only(left: 22, top: 40), child: head),
                    reel,
                  ],
                ),
              ),
              Expanded(flex: 95, child: card),
            ],
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 34, 22, 0),
            child: head,
          ),
          reel,
          card,
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 40),
          child: Text('Prototype build · mock data · nothing is sent anywhere.', style: sans(10.5, color: tok.dim)),
        ),
      ],
    );

    // The prototype's desktop `.auth` is a shrink-to-fit grid: 381.56 + 345.23
    // = 726.8px wide, centred, and vertically centred in the viewport.
    return LayoutBuilder(
      builder: (context, viewport) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: isDesktop ? viewport.maxHeight : 0),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isDesktop ? 727 : 460),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientHeadline extends StatelessWidget {
  const _GradientHeadline();

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final desktop = MhTheme.of(context).isDesktop;
    final base = display(desktop ? 40 : 44, weight: 700, em: -.05, lh: desktop ? 1.0 : .94, color: tok.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Where the', style: base),
        ShaderMask(
          shaderCallback: (bounds) => tok
              .grad(120, const [Color(0xFFFF7A3D), Color(0xFFFF3D76), Color(0xFFA855F7)], const [0, .48, 1])
              .createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: Text('media team', style: base),
        ),
        Text('ships.', style: base),
      ],
    );
  }
}

/// The line under a person's name on the sign-in card.
String _accountHint(String role, String team) {
  if (role == 'admin') return 'Admin · every team';
  if (role == 'guest') return 'Guest · course only';
  final name = Seed.teams[team]?.name ?? '';
  return '${role == 'lead' ? 'Lead' : 'Member'} · $name';
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.id, required this.hint, required this.onTap});

  final String id;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final person = state.person(id);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22)),
        child: Row(
          children: [
            Av(person),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.name, style: sans(13.5, weight: 600, color: tok.text)),
                  const SizedBox(height: 2),
                  Text(hint, style: sans(11, color: tok.dim)),
                ],
              ),
            ),
            MhIcon('chevR', size: 15, color: tok.dim),
          ],
        ),
      ),
    );
  }
}

/// The prototype's loading screen: shimmering blocks.
class SkeletonScreen extends StatefulWidget {
  const SkeletonScreen({super.key});

  @override
  State<SkeletonScreen> createState() => _SkeletonScreenState();
}

class _SkeletonScreenState extends State<SkeletonScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1250))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MhTheme.of(context).isDesktop;
    return ScreenFrame(
      slivers: [
        Padding(
          padding: EdgeInsets.fromLTRB(isDesktop ? 30 : 18, 22, isDesktop ? 30 : 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Shimmer(widthFactor: .56, height: 32, radius: 9, controller: _controller),
              const SizedBox(height: 10),
              _Shimmer(widthFactor: .34, height: 11, controller: _controller),
              const SizedBox(height: 18),
              _Shimmer(height: 300, radius: 28, controller: _controller),
              const SizedBox(height: 12),
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _Shimmer(height: 66, radius: 26, controller: _controller),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Shimmer extends StatelessWidget {
  const _Shimmer({required this.height, required this.controller, this.radius = 10, this.widthFactor});

  final double height;
  final double radius;
  final double? widthFactor;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final child = AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        return Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment(-1 + t * 2.4, 0),
              end: Alignment(t * 2.4 - 0.2, 0),
              colors: [
                tok.dark ? const Color(0x0AFFFFFF) : const Color(0x0B1A121E),
                tok.dark ? const Color(0x16FFFFFF) : const Color(0x1A1A121E),
                tok.dark ? const Color(0x0AFFFFFF) : const Color(0x0B1A121E),
              ],
            ),
          ),
        );
      },
    );
    if (widthFactor == null) return child;
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: child,
    );
  }
}
