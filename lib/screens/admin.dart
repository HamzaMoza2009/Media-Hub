import 'package:flutter/material.dart';

import '../app.dart';
import '../data/seed.dart';
import '../shell/shell.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final all = state.tasks;
    final active = all.where((t) => t.status != 'done').length;
    final overdue = all.where((t) => t.deadline.startsWith('Overdue')).length;
    final done = all.where((t) => t.status == 'done').length;

    return ScreenFrame(
      headPad: true,
      slivers: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Kicker('Media program · Miss Maha'),
                  const SizedBox(height: 6),
                  Text('Overview', style: display(34, weight: 700, em: -.035, lh: 1.02, color: tok.text)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0D1A121E),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('Term 1 · 2026', style: sans(12, weight: 600, color: tok.muted)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Stats(active: active, overdue: overdue, done: done, requests: state.requests.length, isDesktop: isDesktop),
        SectionHead(
          label: 'Progress by team',
          trailing: LinkText('Team', onTap: () => state.go('/team')),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
            borderRadius: BorderRadius.circular(R.card),
            border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
            boxShadow: tok.dark ? null : tok.shadow1,
          ),
          child: Column(
            children: [
              for (var i = 0; i < 3; i++) _TeamStat(teamKey: ['design', 'photo', 'edit'][i], last: i == 2),
            ],
          ),
        ),
        SectionHead(
          label: 'Who finished what',
          trailing: Text('This week', style: sans(12.5, color: tok.muted)),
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
              for (final id in ['omar', 'nour', 'youssef', 'salma', 'jana', 'kareem'])
                _DoneRow(personId: id),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => state.go('/requests'),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
              borderRadius: BorderRadius.circular(R.card),
              border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
              boxShadow: tok.dark ? null : tok.shadow1,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tok.accentSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Center(child: MhIcon('userPlus', size: 17, color: Color(0xFFFF8A63))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${state.requests.length} join requests waiting', style: sans(13, weight: 600, color: tok.text)),
                      const SizedBox(height: 2),
                      Text('Hamza Moustafa · Laila Ibrahim', style: sans(10.5, color: tok.dim)),
                    ],
                  ),
                ),
                MhIcon('chevR', size: 15, color: tok.dim),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.active, required this.overdue, required this.done, required this.requests, required this.isDesktop});

  final int active;
  final int overdue;
  final int done;
  final int requests;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    Widget tile({
      required String value,
      required String label,
      required String delta,
      required String icon,
      Color? valueColor,
      bool gradient = false,
      Color deltaColor = const Color(0xFF37D67A),
    }) {
      return Container(
        padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
        decoration: BoxDecoration(
          gradient: gradient ? tok.gWarm : null,
          color: gradient ? null : (tok.dark ? const Color(0x0DFFFFFF) : Colors.white),
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: gradient ? Colors.transparent : (tok.dark ? const Color(0x14FFFFFF) : tok.line)),
          boxShadow: tok.dark ? null : tok.shadow1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: display(34, weight: 700, em: -.04, lh: 1, color: gradient ? Colors.white : (valueColor ?? tok.text)),
            ),
            const SizedBox(height: 8),
            Text(
              label.toUpperCase(),
              style: sans(11, weight: 600, em: .1, color: gradient ? const Color(0xE6FFFFFF) : tok.dim),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                MhIcon(icon, size: 12, color: gradient ? const Color(0xE6FFFFFF) : deltaColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    delta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sans(9.5, color: gradient ? const Color(0xE6FFFFFF) : tok.muted),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final tiles = [
      tile(value: '$active', label: 'Active tasks', delta: '4 added this week', icon: 'arrowUp', gradient: true),
      tile(value: '$overdue', label: 'Overdue', delta: '1 more than last week', icon: 'arrowDown', valueColor: const Color(0xFFFF7A5C), deltaColor: const Color(0xFFFF7A5C)),
      tile(value: '$done', label: 'Done this week', delta: 'on track', icon: 'check', valueColor: tok.ok),
      tile(value: '$requests', label: 'Join requests', delta: '1 waiting 5d', icon: 'clock', deltaColor: tok.muted),
    ];
    final columns = isDesktop ? 4 : 2;
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += columns)
          Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: Row(
              children: [
                for (var c = 0; c < columns; c++) ...[
                  if (c > 0) const SizedBox(width: 11),
                  Expanded(child: i + c < tiles.length ? tiles[i + c] : const SizedBox.shrink()),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _TeamStat extends StatelessWidget {
  const _TeamStat({required this.teamKey, required this.last});

  final String teamKey;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final ts = state.tasks.where((t) => t.team == teamKey).toList();
    final totalSubs = ts.fold<int>(0, (n, t) => n + (t.subtasks.isEmpty ? 1 : t.subtasks.length));
    final doneSubs = ts.fold<int>(0, (n, t) => n + (t.subtasks.isEmpty ? (t.status == 'done' ? 1 : 0) : t.subtasks.where((s) => s.status == 'done').length));
    final pct = totalSubs == 0 ? 0 : ((doneSubs / totalSubs) * 100).round();
    final lead = state.person(Seed.teams[teamKey]!.lead);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: tok.line))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Av(lead, size: 'sm'),
              const SizedBox(width: 9),
              Text(Seed.teams[teamKey]!.name, style: sans(12.5, weight: 600, color: tok.text)),
              const Spacer(),
              Text('$pct%', style: sans(11, color: tok.muted)),
            ],
          ),
          const SizedBox(height: 9),
          ProgressBar(pct: pct.toDouble(), tone: pct > 70 ? 'ok' : 'accent'),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('$doneSubs of $totalSubs steps done', style: sans(10, color: tok.dim)),
              const Spacer(),
              Text('${ts.where((t) => t.deadline.startsWith('Overdue')).length} overdue', style: sans(10, color: tok.dim)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DoneRow extends StatelessWidget {
  const _DoneRow({required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final p = state.person(personId);
    final mine = state.tasks.where((t) => t.assignee == personId).toList();
    final doneCount = mine.where((t) => t.status == 'done').length + (p.role == 'lead' ? 2 : 0);
    final late = mine.where((t) => t.deadline.startsWith('Overdue')).length;
    final filled = (doneCount + 2).clamp(0, 7);
    final parts = p.name.split(' ');
    final label = '${parts.first} ${parts.length > 1 ? '${parts[1][0]}.' : ''}';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tok.line))),
      child: Row(
        children: [
          Av(p, size: 'sm'),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: sans(12.5, weight: 600, color: tok.text)),
                const SizedBox(height: 2),
                Text(
                  '${Seed.teams[p.team]?.name ?? ''} · ${late > 0 ? '$late overdue' : 'nothing late'}',
                  style: sans(10.5, color: tok.dim),
                ),
              ],
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(left: 3),
                  decoration: BoxDecoration(
                    color: i < filled ? tok.ok : (tok.dark ? const Color(0x1AFFFFFF) : const Color(0x141A121E)),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
