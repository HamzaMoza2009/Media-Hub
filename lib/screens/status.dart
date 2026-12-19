import 'package:flutter/material.dart';

import '../app.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final user = state.user!;
    final stage = state.applied ? 0 : 1;
    final steps = [
      ['Application sent', state.applied ? 'just now' : '2 days ago'],
      ['Review by Miss Maha', state.applied ? 'next' : 'in progress'],
      ['Trial task with the lead', 'after review'],
      ['Decision', 'within a week'],
    ];

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Padding(
            padding: EdgeInsets.only(bottom: isDesktop ? 56 : 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Kicker('Guest'),
                            const SizedBox(height: 6),
                            Text('Application', style: display(34, weight: 700, em: -.035, lh: 1.02, color: tok.text)),
                          ],
                        ),
                      ),
                      StatusPill('review'),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                            Av(user, size: 'lg'),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user.name, style: sans(14, weight: 600, color: tok.text)),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Graphic Design · Media Team Foundations complete',
                                    style: sans(11.5, lh: 1.45, color: tok.muted),
                                  ),
                                ],
                              ),
                            ),
                            const TeamTag('design', label: 'Design'),
                          ],
                        ),
                      ),
                      SectionHead(
                        label: 'Where it is',
                        trailing: Text('Step ${stage + 1} of 4', style: sans(12.5, color: tok.muted)),
                      ),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
                          borderRadius: BorderRadius.circular(R.card),
                          border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
                          boxShadow: tok.dark ? null : tok.shadow1,
                        ),
                        child: Column(
                          children: [
                            for (var i = 0; i < steps.length; i++)
                              _Step(
                                title: steps[i][0],
                                meta: steps[i][1],
                                state: i < stage ? 'done' : (i == stage ? 'now' : 'todo'),
                                last: i == steps.length - 1,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
                          borderRadius: BorderRadius.circular(R.card),
                          border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
                          boxShadow: tok.dark ? null : tok.shadow1,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Kicker('Note from Miss Maha'),
                            const SizedBox(height: 8),
                            Text(
                              'Strong samples. I will send a trial task for the book fair poster this week — keep an eye on your school email.',
                              style: sans(12.5, lh: 1.5, color: tok.dark ? const Color(0xFFC9C9D3) : tok.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Btn(label: 'Back to the course', icon: 'play', block: true, onTap: () => state.go('/course')),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          MhIcon('lock', size: 12, color: tok.accent),
                          const SizedBox(width: 7),
                          Text(
                            'Guests see the course and this application only.',
                            style: sans(13, color: tok.dim),
                          ),
                        ],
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

class _Step extends StatelessWidget {
  const _Step({required this.title, required this.meta, required this.state, required this.last});

  final String title;
  final String meta;
  final String state;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 18,
            child: Column(
              children: [
                Container(
                  width: 11,
                  height: 11,
                  margin: const EdgeInsets.only(top: 3),
                  decoration: BoxDecoration(
                    color: state == 'done'
                        ? tok.ok
                        : state == 'now'
                            ? tok.accent
                            : const Color(0x24FFFFFF),
                    shape: BoxShape.circle,
                    boxShadow: state == 'now' ? const [BoxShadow(color: Color(0x29FF5A2E), spreadRadius: 4)] : null,
                  ),
                ),
                if (!last)
                  Container(width: 1, height: 26, margin: const EdgeInsets.only(top: 4), color: const Color(0x1AFFFFFF)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: sans(12.5, weight: 600, color: state == 'todo' ? tok.muted : tok.text),
                ),
                const SizedBox(height: 2),
                Text(meta, style: sans(10.5, color: tok.dim)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
