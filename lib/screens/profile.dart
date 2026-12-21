import 'package:flutter/material.dart';

import '../app.dart';
import '../src/updates.dart';
import '../data/seed.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UpdateCheck? _update;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      final result = await checkForUpdate();
      if (!mounted) return;
      setState(() {
        _update = result;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _checking = false);
    }
  }

  Future<void> _runUpdate() async {
    final update = _update;
    if (update == null || !update.available) return;
    await runUpdate(update);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final user = state.user!;
    final mine = state.tasks.where((t) => t.assignee == user.id).toList();
    final open = mine.where((t) => t.status != 'done').length;
    final done = mine.where((t) => t.status == 'done').length;
    final guest = user.role == 'guest';

    Widget card({required Widget child, EdgeInsets? padding}) => Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
            borderRadius: BorderRadius.circular(R.card),
            border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
            boxShadow: tok.dark ? null : tok.shadow1,
          ),
          child: child,
        );

    Widget prow(String k, String v, {Color? color}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tok.line))),
          child: Row(
            children: [
              Expanded(child: Text(k, style: sans(13, color: tok.muted))),
              Text(v, style: sans(13, weight: 500, color: color ?? tok.text)),
            ],
          ),
        );

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 22, 18, isDesktop ? 56 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Kicker('Account', eyebrow: true),
                          const SizedBox(height: 6),
                          Text('Profile', style: display(40, weight: 700, em: -.035, lh: 1.02, color: tok.text)),
                        ],
                      ),
                    ),
                    IconBtn(icon: 'x', onTap: () => state.go(guest ? '/course' : '/home')),
                  ],
                ),
                const SizedBox(height: 14),
                Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        gradient: tok.grad(
                          145,
                          [
                            _parse(Seed.avatars[user.id]?[0] ?? '#555555'),
                            _parse(Seed.avatars[user.id]?[1] ?? '#222222'),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Center(
                        child: Text(user.initials, style: sans(26, weight: 700, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(user.name, style: display(24, weight: 700, em: -.03, color: tok.text)),
                    const SizedBox(height: 5),
                    Text(user.title, style: sans(12, color: tok.dim)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AccentPill(
                          user.role == 'admin'
                              ? 'Admin'
                              : user.role == 'lead'
                                  ? 'Team lead'
                                  : user.role == 'guest'
                                      ? 'Guest'
                                      : 'Member',
                        ),
                        if (!guest) ...[
                          const SizedBox(width: 6),
                          TeamTag(user.team, label: state.teamName(user)),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _PStat(
                        value: guest ? '3/6' : '$open',
                        label: guest ? 'Modules' : 'Open',
                        gradient: tok.gHot,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _PStat(
                        value: guest ? 'Review' : '$done',
                        label: guest ? 'Application' : 'Done',
                        valueColor: guest ? const Color(0xFFFFCF7A) : tok.ok,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _PStat(
                        value: guest ? 'Design' : '${state.roster.where((x) => x.team == user.team).length}',
                        label: guest ? 'Applied to' : 'Team',
                      ),
                    ),
                  ],
                ),
                SectionHead(label: 'Appearance'),
                card(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Theme', style: sans(13, weight: 600, color: tok.text)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: tok.dark ? const Color(0x0AFFFFFF) : const Color(0x0E1A121E),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: tok.dark ? tok.line : Colors.transparent),
                        ),
                        child: Row(
                          children: [
                            for (final entry in [
                              ['dark', 'Dark', 'moon'],
                              ['light', 'Light', 'sun'],
                            ])
                              GestureDetector(
                                onTap: () => state.setTheme(entry[0]),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: state.theme == entry[0]
                                        ? (tok.dark ? const Color(0x17FFFFFF) : Colors.white)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    children: [
                                      MhIcon(entry[2], size: 12, color: state.theme == entry[0] ? tok.text : tok.muted),
                                      const SizedBox(width: 5),
                                      Text(
                                        entry[1],
                                        style: sans(12, weight: 600, color: state.theme == entry[0] ? tok.text : tok.muted),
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
                SectionHead(label: 'Details'),
                card(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: Column(
                    children: [
                      prow('School email', '${user.id}@school.edu'),
                      prow(guest ? 'Course' : 'Team', guest ? 'Media Team Foundations' : state.teamName(user)),
                      prow('Joined', guest ? 'This term' : 'September 2026'),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
                        child: Row(
                          children: [
                            Expanded(child: Text('Notifications', style: sans(13, color: tok.muted))),
                            Text('On', style: sans(13, weight: 500, color: tok.ok)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SectionHead(label: 'App'),
                card(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: (_update?.available ?? false) ? _runUpdate : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
                      child: Row(
                        children: [
                          Expanded(child: Text('Updates', style: sans(13, color: tok.muted))),
                          Text(
                            _checking
                                ? 'Checking'
                                : (_update?.available ?? false)
                                    ? 'Update'
                                    : _update == null
                                        ? 'Unavailable'
                                        : 'Up to date',
                            style: sans(
                              13,
                              weight: (_update?.available ?? false) ? 600 : 500,
                              color: (_update?.available ?? false) ? tok.accent : tok.dim,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SectionHead(label: 'Session'),
                // Signing out is the quietest thing on this page, not the
                // loudest: it carries the danger treatment instead of the brand
                // gradient, so it stops competing with the real content.
                Btn(
                  label: 'Sign out',
                  icon: 'arrowLeft',
                  block: true,
                  height: 46,
                  kind: BtnKind.danger,
                  onTap: state.signOut,
                ),
                const SizedBox(height: 9),
                Btn(label: 'Switch account', kind: BtnKind.ghost, block: true, onTap: state.signOut),
                const SizedBox(height: 12),
                Text(
                  'Prototype · no real accounts, no stored data.',
                  textAlign: TextAlign.center,
                  style: sans(10.5, color: tok.dim),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color _parse(String hex) {
  final value = int.parse(hex.replaceFirst('#', ''), radix: 16);
  return Color(0xFF000000 | value);
}

class _PStat extends StatelessWidget {
  const _PStat({required this.value, required this.label, this.gradient, this.valueColor});

  final String value;
  final String label;
  final Gradient? gradient;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? (tok.dark ? const Color(0x0DFFFFFF) : Colors.white) : null,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: gradient == null ? (tok.dark ? const Color(0x14FFFFFF) : tok.line) : Colors.transparent),
        boxShadow: gradient == null && !tok.dark ? tok.shadow1 : null,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: display(24, weight: 700, em: -.04, color: gradient != null ? Colors.white : (valueColor ?? tok.text)),
          ),
          const SizedBox(height: 3),
          Text(
            label.toUpperCase(),
            style: sans(9.5, weight: 600, em: .07, color: gradient != null ? const Color(0xD9FFFFFF) : tok.dim),
          ),
        ],
      ),
    );
  }
}
