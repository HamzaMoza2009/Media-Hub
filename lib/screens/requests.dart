import 'package:flutter/material.dart';

import '../app.dart';
import '../shell/shell.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);

    return ScreenFrame(
      slivers: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Kicker('Admin'),
            const SizedBox(height: 6),
            Text('Approvals', style: display(34, weight: 700, em: -.035, lh: 1.02, color: tok.text)),
            const SizedBox(height: 7),
            Text(
              'Guests who finished the course and asked to join.',
              style: sans(13, lh: 1.5, color: tok.muted),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (state.requests.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 34),
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
              borderRadius: BorderRadius.circular(R.card),
              border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
              boxShadow: tok.dark ? null : tok.shadow1,
            ),
            child: Column(
              children: [
                MhIcon('check', size: 18, color: tok.ok),
                const SizedBox(height: 8),
                Text('All clear', style: sans(13.5, weight: 600, color: tok.text)),
                const SizedBox(height: 6),
                Text('No requests waiting right now.', style: sans(13, color: tok.muted)),
              ],
            ),
          )
        else
          for (final r in state.requests) _RequestCard(request: r),
        SectionHead(
          label: 'Course completion',
          trailing: Text('6 modules', style: sans(12.5, color: tok.muted)),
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
                            Text(
                              '3 of 6 modules · last active ${id == 'hamza' ? 'yesterday' : '5 days ago'}',
                              style: sans(10.5, color: tok.dim),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 64, child: ProgressBar(pct: 50)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});

  final dynamic request;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final p = state.person(request.person as String);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
        boxShadow: tok.dark ? null : tok.shadow1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Av(p, size: 'lg'),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: sans(13.5, weight: 600, color: tok.text)),
                    const SizedBox(height: 3),
                    Text('${p.title.split(' · ').first} · applied ${request.when}', style: sans(11, color: tok.dim)),
                  ],
                ),
              ),
              TeamTag(request.team as String, label: _teamName(request.team as String)),
            ],
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0x08FFFFFF) : const Color(0x081A121E),
              border: const Border(left: BorderSide(color: Color(0x61FF5A2E), width: 2)),
              borderRadius: const BorderRadius.only(topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
            ),
            child: Text(request.note as String, style: sans(12, lh: 1.5, color: tok.dark ? const Color(0xFFC2C2CD) : tok.muted)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Btn(
                label: 'Approve',
                icon: 'check',
                small: true,
                kind: BtnKind.primary,
                onTap: () => state.resolveRequest(request.id as String, true),
              ),
              const SizedBox(width: 8),
              Btn(label: 'Decline', small: true, kind: BtnKind.ghost, onTap: () => state.resolveRequest(request.id as String, false)),
              const SizedBox(width: 8),
              Btn(label: 'View course', small: true, kind: BtnKind.ghost, onTap: () {}),
            ],
          ),
        ],
      ),
    );
  }

  String _teamName(String key) {
    switch (key) {
      case 'design':
        return 'Graphic Design';
      case 'photo':
        return 'Photography';
      case 'edit':
        return 'Editing';
    }
    return key;
  }
}
