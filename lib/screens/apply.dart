import 'package:flutter/material.dart';

import '../app.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class ApplyScreen extends StatelessWidget {
  const ApplyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final team = state.applyTeam;

    Widget field({required String label, required Widget child}) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label.toUpperCase(), style: sans(10.5, weight: 600, em: .1, color: tok.dim)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      );
    }

    Widget input({required String value, int minHeight = 46}) {
      return Container(
        constraints: BoxConstraints(minHeight: minHeight.toDouble()),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x09FFFFFF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tok.line),
        ),
        child: Text(value, style: sans(13, lh: 1.5, color: tok.text)),
      );
    }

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
                            const Kicker('Application'),
                            const SizedBox(height: 6),
                            Text('Join the team', style: display(34, weight: 700, em: -.035, lh: 1.02, color: tok.text)),
                          ],
                        ),
                      ),
                      IconBtn(icon: 'x', onTap: () => state.go('/course')),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        state.courseComplete
                            ? 'You finished Media Team Foundations. Pick the team you want to join and tell Miss Maha why.'
                            : 'Pick the team you want to join and tell Miss Maha why.',
                        style: sans(13.5, lh: 1.55, color: tok.muted),
                      ),
                      field(
                        label: 'Team',
                        child: Row(
                          children: [
                            for (final entry in [
                              ['design', 'Design', 'pen'],
                              ['photo', 'Photo', 'camera'],
                              ['edit', 'Editing', 'film'],
                            ]) ...[
                              if (entry[0] != 'design') const SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => state.setApplyTeam(entry[0]),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: team == entry[0]
                                          ? (tok.dark ? tok.accentSoft : const Color(0xFFFFECE6))
                                          : (tok.dark ? const Color(0x08FFFFFF) : Colors.white),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: team == entry[0]
                                            ? (tok.dark ? tok.accent : const Color(0xFFFFB9A3))
                                            : tok.line,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        MhIcon(
                                          entry[2],
                                          size: 17,
                                          color: team == entry[0]
                                              ? (tok.dark ? const Color(0xFFFF9D7D) : const Color(0xFFB83C14))
                                              : tok.muted,
                                        ),
                                        const SizedBox(height: 7),
                                        Text(
                                          entry[1],
                                          style: sans(
                                            11,
                                            weight: 600,
                                            color: team == entry[0]
                                                ? (tok.dark ? const Color(0xFFFF9D7D) : const Color(0xFFB83C14))
                                                : tok.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      field(
                        label: 'Why you',
                        child: input(
                          value:
                              'I shoot and edit on my phone and I built the multimedia class site. I want to work on match day graphics and learn the design system from Omar.',
                          minHeight: 92,
                        ),
                      ),
                      field(
                        label: 'Sample work',
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                          decoration: BoxDecoration(
                            color: tok.dark ? const Color(0x05FFFFFF) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: tok.line2),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0A1A121E),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Center(child: MhIcon('upload', size: 15, color: tok.muted)),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('2 files attached', style: sans(12, weight: 600, color: tok.text)),
                                    const SizedBox(height: 2),
                                    // The page's global .m rule puts 14px of padding on
                                    // the filename line, which is what makes the drop
                                    // 89px tall rather than 56px.
                                    Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Text('poster-draft.png · matchday-carousel.jpg', style: sans(10.5, color: tok.dim)),
                                    ),
                                  ],
                                ),
                              ),
                              const StatusPill('done', labelOverride: 'Ready'),
                            ],
                          ),
                        ),
                      ),
                      field(label: 'Availability', child: input(value: 'Weekdays after 3pm, Fridays')),
                      const SizedBox(height: 20),
                      Btn(
                        label: 'Send application',
                        icon: 'send',
                        kind: BtnKind.primary,
                        block: true,
                        height: 46,
                        onTap: state.apply,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Miss Maha reviews applications weekly.',
                        textAlign: TextAlign.center,
                        style: sans(10.5, color: tok.dim),
                      ),
                      const SizedBox(height: 18),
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
                            const Kicker('After you send'),
                            const SizedBox(height: 10),
                            for (final step in [
                              ['1', 'Miss Maha reviews your work and your samples'],
                              ['2', 'You get a trial task with the team lead'],
                              ['3', 'Two weeks of trial, then the role is yours'],
                            ])
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: tok.dark ? const Color(0x0FFFFFFF) : const Color(0x0A1A121E),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Center(
                                        child: Text(step[0], style: sans(10, weight: 700, color: tok.muted)),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        step[1],
                                        style: sans(12, lh: 1.45, color: tok.dark ? const Color(0xFFC9C9D3) : tok.muted),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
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
