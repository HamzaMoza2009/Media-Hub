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
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final awaiting = state.finalQueue;
    final revisions = state.revisionQueue;
    final approved = state.approvedQueue;

    final queue = _tab == 0
        ? awaiting
        : _tab == 1
        ? revisions
        : approved;

    return ScreenFrame(
      headPad: true,
      slivers: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Kicker('Admin'),
            const SizedBox(height: 8),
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
            const SizedBox(height: 10),
            Text(
              'Work that passed team leader review, and students asking to join. Only you give the final approval.',
              style: sans(12.5, lh: 1.5, color: tok.muted),
            ),
            const SizedBox(height: 16),
            _Seg(
              items: [
                [
                  'submissions',
                  'Submissions',
                  awaiting.length + revisions.length,
                ],
                ['joins', 'Join requests', state.requests.length],
              ],
              value: _section,
              onChanged: (v) => setState(() => _section = v),
            ),
            const SizedBox(height: 14),
            if (_section == 'submissions') ...[
              _Seg(
                items: [
                  ['0', 'Awaiting final approval', awaiting.length],
                  ['1', 'Revision requested', revisions.length],
                  ['2', 'Final approved', approved.length],
                ],
                value: '$_tab',
                onChanged: (v) => setState(() => _tab = int.parse(v)),
                wrap: true,
              ),
              const SizedBox(height: 14),
              if (queue.isEmpty)
                const EmptyState(
                  icon: 'check',
                  title: 'Nothing waiting here',
                  desc:
                      'When a team leader approves a submission it lands in this queue for your final call.',
                )
              else
                for (final t in queue)
                  _ReviewCard(
                    key: ValueKey('${t.id}-${t.versions}'),
                    task: t,
                    tab: _tab,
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
                  color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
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
    this.wrap = false,
  });

  final List<List<Object>> items;
  final String value;
  final void Function(String) onChanged;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0AFFFFFF) : const Color(0x0E1A121E),
        borderRadius: BorderRadius.circular(wrap ? 16 : 999),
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
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatefulWidget {
  const _ReviewCard({super.key, required this.task, required this.tab});

  final Task task;
  final int tab;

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
    final isDesktop = MhTheme.of(context).isDesktop;
    final t = widget.task;
    final leader = state.person(t.leaderId);
    final member = state.person(
      t.memberId.isEmpty ? (t.assignee ?? t.leaderId) : t.memberId,
    );
    final awaiting = widget.tab == 0;
    final revision = widget.tab == 1;

    final meta = [
      ['Team leader', leader.name],
      ['Member', member.name],
      ['Submitted', t.submitted.isEmpty ? 'Not submitted' : t.submitted],
      ['Versions', '${t.versions}'],
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TeamTag(t.team),
              if (t.isTree) const TeamTag('', tree: true),
              _Pill(
                text: awaiting
                    ? 'Awaiting Miss Maha'
                    : revision
                    ? 'Revision requested'
                    : 'Approved',
                color: awaiting
                    ? tok.accent
                    : revision
                    ? const Color(0xFFB07D18)
                    : tok.ok,
              ),
              GestureDetector(
                onTap: () => state.go('/tasks/${t.id}'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: tok.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Open task',
                        style: sans(11, weight: 600, color: tok.muted),
                      ),
                      const SizedBox(width: 3),
                      MhIcon('chevR', size: 11, color: tok.muted),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            t.title,
            style: sans(16, weight: 650, em: -.015, lh: 1.3, color: tok.text),
          ),
          const SizedBox(height: 12),
          if (isDesktop)
            Row(
              children: [
                for (var i = 0; i < meta.length; i++) ...[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meta[i][0].toUpperCase(),
                          style: sans(
                            9.5,
                            weight: 700,
                            em: .12,
                            color: tok.dim,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meta[i][1],
                          style: sans(12, weight: 600, color: tok.text),
                        ),
                      ],
                    ),
                  ),
                  if (i != meta.length - 1) const SizedBox(width: 10),
                ],
              ],
            )
          else
            Wrap(
              spacing: 22,
              runSpacing: 12,
              children: [
                for (final m in meta)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m[0].toUpperCase(),
                        style: sans(9.5, weight: 700, em: .12, color: tok.dim),
                      ),
                      const SizedBox(height: 4),
                      Text(m[1], style: sans(12, weight: 600, color: tok.text)),
                    ],
                  ),
              ],
            ),
          if (t.leaderNote.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Block(
              label: 'Team leader feedback (${leader.firstName})',
              text: t.leaderNote,
              accent: true,
            ),
          ],
          if (t.memberNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            _Block(
              label: 'Member submission (v${t.versions})',
              text: t.memberNote,
            ),
          ],
          if (t.attachments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in t.attachments)
                  Container(
                    width: 150,
                    height: 52,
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
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: sans(11, weight: 600, color: tok.text),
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
          if (awaiting) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: tok.dark
                    ? const Color(0x08FFFFFF)
                    : const Color(0x061A121E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tok.line),
              ),
              child: TextField(
                controller: _note,
                maxLines: 2,
                style: sans(12.5, lh: 1.5, color: tok.text),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText:
                      'Optional approval note, or the feedback a revision needs',
                  hintStyle: sans(12.5, lh: 1.5, color: tok.dim),
                ),
              ),
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: Btn(
                    label: 'Give final approval',
                    icon: 'check',
                    block: true,
                    kind: BtnKind.primary,
                    onTap: () =>
                        state.finalDecide(t.id, true, note: _note.text),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Btn(
                    label: 'Request revision',
                    block: true,
                    kind: BtnKind.ghost,
                    onTap: () {
                      if (_note.text.trim().isEmpty) {
                        state.toast(
                          'Add a note so the team knows what to change',
                        );
                        return;
                      }
                      state.finalDecide(t.id, false, note: _note.text);
                    },
                  ),
                ),
              ],
            ),
          ] else ...[
            if (t.finalNote.isNotEmpty) ...[
              const SizedBox(height: 10),
              _Block(label: 'Your note', text: t.finalNote, accent: true),
            ],
            const SizedBox(height: 10),
            Text(
              revision
                  ? 'Back with ${leader.firstName}, the team leader. They either send it to ${member.firstName} with your note or release it to the pool. It returns here once they approve it again.'
                  : 'Approved and marked done. It stays in the archive below the task list.',
              style: sans(11, lh: 1.5, color: tok.dim),
            ),
          ],
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.label, required this.text, this.accent = false});

  final String label;
  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
      decoration: BoxDecoration(
        color: accent
            ? tok.accent.withValues(alpha: tok.dark ? .1 : .06)
            : (tok.dark ? const Color(0x08FFFFFF) : const Color(0x051A121E)),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        border: Border(
          left: BorderSide(
            color: accent ? tok.accent.withValues(alpha: .6) : tok.line2,
            width: 2,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: sans(
              10.5,
              weight: 700,
              em: .04,
              color: accent ? tok.accent : tok.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: sans(
              12,
              lh: 1.5,
              color: tok.dark ? const Color(0xFFC9C9D2) : tok.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: tok.dark ? .16 : .1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(text, style: sans(10.5, weight: 600, color: color)),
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
