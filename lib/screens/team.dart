import 'package:flutter/material.dart';

import '../app.dart';
import '../data/seed.dart';
import '../shell/shell.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final user = state.user!;
    final caps = state.capsFor;
    final order = caps.teamScope == 'all' ? ['design', 'photo', 'edit'] : [user.team];
    final total = Seed.people.where((p) => p.role != 'guest').length;
    final pool = state.tasks.where((t) => t.assignee == null && t.status != 'done' && (caps.teamScope == 'all' || t.team == user.team)).toList();

    return ScreenFrame(
      slivers: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Kicker(user.role == 'admin' ? 'Program' : 'My team'),
                  const SizedBox(height: 6),
                  Text('The team', style: display(34, weight: 700, em: -.035, lh: 1.02, color: tok.text)),
                  const SizedBox(height: 7),
                  Text(
                    caps.teamScope == 'all'
                        ? '$total people · 3 teams · one crew'
                        : 'Your team · ${Seed.people.where((p) => p.team == user.team).length} people',
                    style: sans(13, lh: 1.5, color: tok.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: tok.grad(140, const [Color(0x24FF5A2E), Color(0x1F7C4DD6)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x38FF5A2E)),
          ),
          child: Row(
            children: [
              Text('${pool.length}', style: display(40, weight: 700, em: -.05, lh: 1, color: tok.text)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Open in the pool', style: sans(15, weight: 650, color: tok.text)),
                    const SizedBox(height: 2),
                    Text('Unowned work anyone on the crew can claim.', style: sans(13, color: tok.muted)),
                  ],
                ),
              ),
              Btn(label: 'View', small: true, onTap: () => state.go('/tasks')),
            ],
          ),
        ),
        for (final key in order) _TeamBlock(teamKey: key, highlight: key == user.team && user.role != 'admin'),
        if (user.role == 'admin') ...[
          SectionHead(
            label: 'Guests in the course',
            trailing: Text('3 of 6 modules', style: sans(12.5, color: tok.muted)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
              borderRadius: BorderRadius.circular(R.card),
              border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
              boxShadow: tok.dark ? null : tok.shadow1,
            ),
            child: Column(
              children: [
                for (final id in ['hamza', 'laila'])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      children: [
                        Av(state.person(id), size: 'sm'),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(state.person(id).name, style: sans(12, weight: 600, color: tok.text)),
                              const SizedBox(height: 4),
                              Text('${state.person(id).title} · applied', style: sans(10.5, color: tok.dim)),
                            ],
                          ),
                        ),
                        const StatusPill('review'),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                MhIcon('lock', size: 12, color: tok.accent),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    "You see your own team's roster. Other teams stay with their leads.",
                    style: sans(13, color: tok.dim),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TeamBlock extends StatelessWidget {
  const _TeamBlock({required this.teamKey, required this.highlight});

  final String teamKey;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final team = Seed.teams[teamKey]!;
    final lead = state.person(team.lead);
    final members = Seed.people.where((p) => p.team == teamKey && p.id != lead.id).toList();
    return Container(
      margin: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x05FFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: highlight ? const Color(0x47FF5A2E) : (tok.dark ? const Color(0x12FFFFFF) : tok.line)),
        boxShadow: tok.dark ? null : tok.shadow1,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(R.card),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0xFAFAF7F4),
                border: Border(bottom: BorderSide(color: tok.line)),
              ),
              child: Row(
                children: [
                  Av(lead, size: 'lg'),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lead.name, style: display(14.5, weight: 600, em: -.01, color: tok.text)),
                        const SizedBox(height: 2),
                        Text(lead.title, style: sans(10.5, em: .03, color: tok.dim)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const AccentPill('Lead'),
                      const SizedBox(height: 6),
                      Text('${members.length + 1} people', style: sans(11, color: tok.dim)),
                    ],
                  ),
                ],
              ),
            ),
            for (var i = 0; i < members.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  border: i == members.length - 1 ? null : Border(bottom: BorderSide(color: tok.line)),
                ),
                child: Row(
                  children: [
                    Av(members[i]),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(members[i].name, style: sans(13, weight: 600, color: tok.text)),
                          const SizedBox(height: 2),
                          Text(members[i].title, style: sans(11, color: tok.dim)),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Container(width: 5, height: 5, decoration: BoxDecoration(color: tok.ok, shape: BoxShape.circle)),
                        const SizedBox(width: 5),
                        Text(
                          '${state.tasks.where((t) => (t.assignee == members[i].id || t.subtasks.any((s) => s.assignee == members[i].id)) && t.status != 'done').length} open',
                          style: sans(12, color: tok.dim),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
