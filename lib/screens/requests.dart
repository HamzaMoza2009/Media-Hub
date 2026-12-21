import 'package:flutter/material.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../shell/shell.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

/// Approvals holds the two admin queues: leader-approved work waiting on the
/// final decision, and students asking to join. Keeping both here means the
/// five-item nav still reaches every screen on a phone.
class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _section = 'submissions';

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final awaiting = state.finalQueue;

    return ScreenFrame(
      headPad: true,
      slivers: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RichText(
              text: TextSpan(
                style: display(
                  34,
                  weight: 700,
                  em: -.035,
                  lh: 1.02,
                  color: tok.text,
                ),
                children: [
                  const TextSpan(text: 'Approvals'),
                  TextSpan(
                    text: '.',
                    style: TextStyle(color: tok.accent),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Seg(
              items: [
                ['submissions', 'Pending', ''],
                ['joins', 'Join requests', state.requests.length],
              ],
              value: _section,
              onChanged: (v) => setState(() => _section = v),
            ),
            const SizedBox(height: 14),
            if (_section == 'submissions') ...[
              if (awaiting.isEmpty)
                const EmptyState(icon: 'check', title: 'Nothing waiting')
              else
                for (final t in awaiting)
                  _ReviewCard(
                    key: ValueKey('${t.id}-${t.versions}'),
                    task: t,
                  ),
            ] else ...[
              if (state.requests.isEmpty)
                const EmptyState(
                  icon: 'check',
                  title: 'All clear',
                  desc: 'No requests waiting right now.',
                )
              else
                for (final r in state.requests) _JoinCard(request: r),
              SectionHead(
                label: 'Course completion',
                trailing: Text(
                  '6 modules',
                  style: sans(12.5, color: tok.muted),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: tok.dark ? const Color(0x0DFFFFFF) : Colors.white,
                  borderRadius: BorderRadius.circular(R.card),
                  border: Border.all(
                    color: tok.dark ? const Color(0x13FFFFFF) : tok.line,
                  ),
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
                                  Text(
                                    state.person(id).name,
                                    style: sans(
                                      12,
                                      weight: 600,
                                      color: tok.text,
                                    ),
                                  ),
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
          ],
        ),
      ],
    );
  }
}

class _Seg extends StatelessWidget {
  const _Seg({
    required this.items,
    required this.value,
    required this.onChanged,
  });

  final List<List<Object>> items;
  final String value;
  final void Function(String) onChanged;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0AFFFFFF) : const Color(0x0E1A121E),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tok.dark ? tok.line : Colors.transparent),
      ),
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        children: [
          for (final item in items)
            GestureDetector(
              onTap: () => onChanged(item[0] as String),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: value == item[0]
                      ? (tok.dark ? const Color(0x1AFFFFFF) : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: value == item[0]
                      ? const [
                          BoxShadow(
                            color: Color(0x66000000),
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item[1] as String,
                      style: sans(
                        12,
                        weight: 600,
                        color: value == item[0] ? tok.text : tok.muted,
                      ),
                    ),
                    if ('${item[2]}'.isNotEmpty) ...[
                      const SizedBox(width: 5),
                      Text(
                        '${item[2]}',
                        style: sans(
                          11.5,
                          weight: 600,
                          color: tok.muted.withValues(alpha: .55),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatefulWidget {
  const _ReviewCard({super.key, required this.task});

  final Task task;

  @override
  State<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<_ReviewCard> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final t = widget.task;
    final member = state.person(
      t.memberId.isEmpty ? (t.assignee ?? t.leaderId) : t.memberId,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(
          color: tok.dark ? const Color(0x17FFFFFF) : tok.line,
        ),
        boxShadow: tok.dark ? null : tok.shadow1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () => state.go('/tasks/${t.id}'),
            child: Text(
              t.title,
              style: sans(17.5, weight: 700, em: -.02, lh: 1.25, color: tok.text),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.submitted.isEmpty
                ? member.name
                : '${member.name} · ${t.submitted}',
            style: sans(12, color: tok.muted),
          ),
          if (t.attachments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in t.attachments)
                  Container(
                    width: 168,
                    height: 56,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: tok.dark
                          ? const Color(0x08FFFFFF)
                          : const Color(0x051A121E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tok.line),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (a.src != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: Image.asset(
                              a.src!,
                              width: 30,
                              height: 30,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: tok.dark
                                  ? const Color(0x12FFFFFF)
                                  : const Color(0x0A1A121E),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: MhIcon('file', size: 13, color: tok.muted),
                          ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: sans(11, weight: 600, lh: 1.2, color: tok.text),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                a.size.isEmpty ? a.ext : '${a.ext} · ${a.size}',
                                style: sans(9.5, color: tok.dim),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: tok.dark
                  ? const Color(0x08FFFFFF)
                  : const Color(0x061A121E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tok.line),
            ),
            child: TextField(
              controller: _note,
              maxLines: 1,
              style: sans(12.5, lh: 1.4, color: tok.text),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Note',
                hintStyle: sans(12.5, lh: 1.4, color: tok.dim),
              ),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: Btn(
                  label: 'Approve',
                  icon: 'check',
                  block: true,
                  kind: BtnKind.primary,
                  onTap: () => state.finalDecide(t.id, true, note: _note.text),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Btn(
                  label: 'Revision',
                  block: true,
                  kind: BtnKind.ghost,
                  onTap: () {
                    if (_note.text.trim().isEmpty) {
                      state.toast('Add a note');
                      return;
                    }
                    state.finalDecide(t.id, false, note: _note.text);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JoinCard extends StatefulWidget {
  const _JoinCard({required this.request});

  final JoinRequest request;

  @override
  State<_JoinCard> createState() => _JoinCardState();
}

class _JoinCardState extends State<_JoinCard> {
  late String _team = widget.request.team;
  String _role = 'member';

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final p = state.person(widget.request.person);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(
          color: tok.dark ? const Color(0x14FFFFFF) : tok.line,
        ),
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
                    Text(
                      p.name,
                      style: sans(13.5, weight: 600, color: tok.text),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${p.title.split(' · ').first} · applied ${widget.request.when}',
                      style: sans(11, color: tok.dim),
                    ),
                  ],
                ),
              ),
              TeamTag(
                widget.request.team,
                label: Seed.teams[widget.request.team]?.name,
              ),
            ],
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: tok.dark
                  ? const Color(0x08FFFFFF)
                  : const Color(0x081A121E),
              border: const Border(
                left: BorderSide(color: Color(0x61FF5A2E), width: 2),
              ),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: Text(
              widget.request.note,
              style: sans(
                12,
                lh: 1.5,
                color: tok.dark ? const Color(0xFFC2C2CD) : tok.muted,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'ASSIGN DEPARTMENT',
            style: sans(9.5, weight: 700, em: .12, color: tok.dim),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in ['design', 'photo', 'edit'])
                _Choice(
                  label: Seed.teams[k]!.name,
                  on: _team == k,
                  onTap: () => setState(() => _team = k),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'ASSIGN ROLE',
            style: sans(9.5, weight: 700, em: .12, color: tok.dim),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Choice(
                label: 'Team Member',
                on: _role == 'member',
                onTap: () => setState(() => _role = 'member'),
              ),
              _Choice(
                label: 'Team Leader',
                on: _role == 'lead',
                onTap: () => setState(() => _role = 'lead'),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: Btn(
                  label: 'Approve & assign',
                  icon: 'check',
                  block: true,
                  kind: BtnKind.primary,
                  onTap: () => state.resolveRequest(
                    widget.request.id,
                    true,
                    team: _team,
                    role: _role,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Btn(
                  label: 'Reject',
                  block: true,
                  kind: BtnKind.ghost,
                  onTap: () => state.resolveRequest(widget.request.id, false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: on
              ? (tok.dark ? tok.text : const Color(0xFF17131A))
              : (tok.dark ? Colors.transparent : Colors.white),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: on
                ? (tok.dark ? tok.text : const Color(0xFF17131A))
                : tok.line,
          ),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: sans(12, weight: 600, color: on ? tok.bg : tok.muted),
          ),
        ),
      ),
    );
  }
}
