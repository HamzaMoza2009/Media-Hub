import 'package:flutter/material.dart';

import '../app.dart';
import '../data/seed.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final mods = Seed.course.modules;
    final done = state.courseDone;
    final complete = state.courseComplete;
    final pct = ((done / mods.length) * 100).round();

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Padding(
            padding: EdgeInsets.only(bottom: isDesktop ? 56 : 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: isDesktop ? 300 : 158,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(isDesktop ? 20 : 0),
                    child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('assets/img/shoot-concert.jpg', fit: BoxFit.cover, opacity: const AlwaysStoppedAnimation(.9)),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0, .4, 1],
                            colors: const [Color(0x4008080B), Color(0x8C08080B), Color(0xFF08080B)],
                          ),
                        ),
                      ),
                      const ViewfinderCorners(inset: 10, size: 15),
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 14,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AccentPill('Guest course'),
                            const SizedBox(height: 9),
                            Text(Seed.course.title, style: display(27, weight: 700, em: -.035, lh: 1.05, color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      Text(Seed.course.blurb, style: sans(13.5, lh: 1.55, color: tok.muted)),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
                          borderRadius: BorderRadius.circular(R.card),
                          border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
                          boxShadow: tok.dark ? null : tok.shadow1,
                        ),
                        child: Row(
                          children: [
                            _Ring(pct: pct),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('$done of ${mods.length} modules', style: sans(13, weight: 600, color: tok.text)),
                                  if (!complete) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Finish the course to unlock the application.',
                                      style: sans(11.5, lh: 1.45, color: tok.muted),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Btn(
                        label: 'Apply to join the team',
                        icon: 'userPlus',
                        kind: BtnKind.primary,
                        block: true,
                        height: 46,
                        enabled: complete,
                        onTap: () => state.go('/apply'),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'Applications are reviewed by Miss Maha.',
                        textAlign: TextAlign.center,
                        style: sans(10.5, color: tok.dim),
                      ),
                      SectionHead(
                        label: 'Modules',
                        trailing: Text('~52 min', style: sans(12.5, color: tok.muted)),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
                          borderRadius: BorderRadius.circular(R.card),
                          border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
                          boxShadow: tok.dark ? null : tok.shadow1,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(R.card),
                          child: Column(
                            children: [
                              for (var i = 0; i < mods.length; i++)
                                _ModuleRow(
                                  n: mods[i].n,
                                  title: mods[i].title,
                                  meta: mods[i].meta,
                                  done: mods[i].done || (state.course[mods[i].n] ?? false),
                                  last: i == mods.length - 1,
                                  onTap: () => state.toggleModule(mods[i].n),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.pct});

  final int pct;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(46, 46),
            painter: _RingPainter(pct: pct, accent: tok.accent, track: const Color(0x14FFFFFF)),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: tok.dark ? tok.surface : Colors.white, shape: BoxShape.circle),
            child: Center(
              child: Text('$pct%', style: sans(11, weight: 700, color: tok.text)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.pct, required this.accent, required this.track});

  final int pct;
  final Color accent;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 4;
    paint.color = track;
    canvas.drawArc(rect.deflate(2), 0, 6.28318530718, false, paint);
    paint.shader = SweepGradient(
      colors: [accent, accent],
      endAngle: 6.28318530718,
    ).createShader(rect);
    canvas.drawArc(rect.deflate(2), -1.57079632679, 6.28318530718 * (pct / 100), false, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => oldDelegate.pct != pct;
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.n,
    required this.title,
    required this.meta,
    required this.done,
    required this.last,
    required this.onTap,
  });

  final int n;
  final String title;
  final String meta;
  final bool done;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: done && !tok.dark ? const Color(0xFFFBF9F7) : null,
          border: last ? null : Border(bottom: BorderSide(color: tok.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: done ? const Color(0x2437D67A) : (tok.dark ? const Color(0x0FFFFFFF) : const Color(0x0A1A121E)),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: done ? const Color(0x4037D67A) : tok.line),
              ),
              child: Center(
                child: done
                    ? MhIcon('check', size: 12, color: tok.ok)
                    : Text('$n', style: sans(11, weight: 700, color: tok.muted)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: sans(13, weight: 600, color: done ? const Color(0xFFD7D7DE) : tok.text)),
                  const SizedBox(height: 3),
                  Text(meta, style: sans(10.5, color: tok.dim)),
                ],
              ),
            ),
            MhIcon(done ? 'checkCircle' : 'play', size: 15, color: tok.dim),
          ],
        ),
      ),
    );
  }
}
