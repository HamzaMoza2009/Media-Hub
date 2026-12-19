import 'package:flutter/material.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../shell/shell.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import 'task_detail.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, this.sheetTaskId});

  final String? sheetTaskId;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final user = state.user!;
    final caps = state.capsFor;
    final all = state.taskScope();

    var list = all;
    if (state.filter == 'normal') list = all.where((t) => !t.isTree).toList();
    if (state.filter == 'tree') list = all.where((t) => t.isTree).toList();
    if (state.filter == 'mine') {
      list = all.where((t) => t.assignee == user.id || t.subtasks.any((s) => s.assignee == user.id)).toList();
    }
    final counts = {
      'all': all.length,
      'normal': all.where((t) => !t.isTree).length,
      'tree': all.where((t) => t.isTree).length,
      'mine': all.where((t) => t.assignee == user.id || t.subtasks.any((s) => s.assignee == user.id)).length,
    };
    final overdue = all.where((t) => t.deadline.startsWith('Overdue')).length;
    final today = all.where((t) => t.deadline == 'Today').length;
    final pool = list.where((t) => t.assignee == null && t.status != 'done').toList();
    final owned = list.where((t) => t.assignee != null).toList();
    final lanes = <List<Object>>[
      for (final entry in [
        ['progress', 'In progress'],
        ['review', 'In review'],
        ['todo', 'To do'],
        ['done', 'Done'],
      ])
        if (owned.where((t) => t.status == entry[0]).isNotEmpty)
          [entry[0], entry[1], owned.where((t) => t.status == entry[0]).toList()],
    ];

    // The mobile route `/tasks/<id>` shows the list with the detail sheet on top.
    final routeTaskId = state.route.startsWith('/tasks/') ? state.route.split('/')[2] : null;
    final sheetId = isDesktop ? null : routeTaskId;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Kicker(user.role == 'admin' ? 'All teams' : state.teamName(user)),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: display(34, weight: 700, em: -.035, lh: 1.02, color: tok.text),
            children: [
              const TextSpan(text: 'Tasks'),
              TextSpan(text: '.', style: TextStyle(color: tok.accent)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${all.length} tasks · $overdue overdue · $today due today',
          style: sans(12.5, em: -.01, color: tok.muted),
        ),
        const SizedBox(height: 16),
        _Segment(
          value: state.filter,
          items: [
            ['all', 'All', counts['all']!],
            ['normal', 'Normal', counts['normal']!],
            ['tree', 'Tree', counts['tree']!],
            ['mine', 'Mine', counts['mine']!],
          ],
          onChanged: state.setFilter,
        ),
        const SizedBox(height: 10),
        if (user.role == 'admin')
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in ['all', 'design', 'photo', 'edit'])
                _Chip(
                  label: k == 'all' ? 'All teams' : Seed.teams[k]!.name,
                  count: k == 'all' ? state.tasks.length : state.tasks.where((t) => t.team == k).length,
                  on: state.team == k,
                  onTap: () => state.setTeam(k),
                ),
            ],
          ),
        if (!isDesktop && caps.createTask) ...[
          const SizedBox(height: 14),
          Btn(label: 'New task', icon: 'plus', kind: BtnKind.primary, block: true, onTap: state.openCompose),
        ],
        if (user.role == 'lead' && state.leaderQueue.isNotEmpty) ...[
          const SizedBox(height: 16),
          const _LeaderStrip(),
        ],
        if (list.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
            ),
            child: Row(
              children: [
                MhIcon('swipe', size: 14, color: tok.accent),
                const SizedBox(width: 9),
                Text('Swipe a card to change its status', style: sans(12, lh: 1.35, color: tok.muted)),
                const Spacer(),
                MhIcon('arrowRight', size: 14, color: tok.accent),
              ],
            ),
          ),
        ],
        if (pool.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFF5A2E), shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text('OPEN · CLAIM ONE', style: sans(11, weight: 700, em: .1, color: tok.muted)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(
                  color: tok.dark ? const Color(0x0FFFFFFF) : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: tok.line),
                ),
                child: Text('${pool.length}', style: display(11, weight: 700, color: tok.text)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Nobody owns these yet. Claim one and it lands in your own work.', style: sans(11, color: tok.dim)),
          const SizedBox(height: 10),
          _Grid(children: [for (final t in pool) _TaskCard(task: t, pool: true)]),
        ],
        for (final lane in lanes) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: lane[0] == 'progress'
                      ? St.progress
                      : lane[0] == 'review'
                          ? St.review
                          : lane[0] == 'done'
                              ? St.done
                              : St.todo,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text((lane[1] as String).toUpperCase(), style: sans(11, weight: 700, em: .1, color: tok.muted)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(
                  color: tok.dark ? const Color(0x0FFFFFFF) : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: tok.line),
                ),
                child: Text('${(lane[2] as List<Task>).length}', style: display(11, weight: 700, color: tok.text)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Grid(children: [for (final t in (lane[2] as List<Task>)) _SwipeWrap(task: t)]),
        ],
        if (list.isEmpty) ...[
          const SizedBox(height: 16),
          EmptyState(
            icon: 'tasks',
            title: 'No tasks here',
            desc: 'Nothing matches this filter right now. Try all tasks or another team.',
            actionLabel: 'Show all tasks',
            onAction: () => state.setFilter('all'),
          ),
        ],
      ],
    );

    return Stack(
      children: [
        ScreenFrame(
          headPad: true,
          slivers: [content],
        ),
        if (sheetId != null) TaskDetailSheet(taskId: sheetId),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.value, required this.items, required this.onChanged});

  final String value;
  final List<List<Object>> items;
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
      child: Row(
        children: [
          for (final item in items)
            Flexible(
              child: GestureDetector(
                onTap: () => onChanged(item[0] as String),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  decoration: BoxDecoration(
                    color: value == item[0] ? (tok.dark ? const Color(0x17FFFFFF) : Colors.white) : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: value == item[0]
                        ? const [BoxShadow(color: Color(0x66000000), blurRadius: 2, offset: Offset(0, 1))]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item[1] as String,
                        style: sans(12, weight: 600, color: value == item[0] ? tok.text : tok.muted),
                      ),
                      const SizedBox(width: 4),
                      Text('${item[2]}', style: sans(12, weight: 600, color: tok.muted.withValues(alpha: .5))),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.count, required this.on, required this.onTap});

  final String label;
  final int count;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: on ? (tok.dark ? tok.text : const Color(0xFF17131A)) : (tok.dark ? Colors.transparent : Colors.white),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: on ? (tok.dark ? tok.text : const Color(0xFF17131A)) : tok.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: sans(12, weight: 600, color: on ? tok.bg : tok.muted)),
            const SizedBox(width: 6),
            Text('$count', style: sans(10, color: on ? tok.bg.withValues(alpha: .6) : tok.dim)),
          ],
        ),
      ),
    );
  }
}

class _SwipeWrap extends StatefulWidget {
  const _SwipeWrap({required this.task});

  final Task task;

  @override
  State<_SwipeWrap> createState() => _SwipeWrapState();
}

class _SwipeWrapState extends State<_SwipeWrap> {
  double _dx = 0;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final state = AppStateScope.of(context);
    final opacity = 1 - (_dx.abs() / 620).clamp(0.0, .22);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(R.taskCard),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                color: tok.dark ? const Color(0xFF0B0B10) : const Color(0xFFE8E2DC),
                child: Row(
                  children: [
                    Expanded(
                      child: Opacity(
                        opacity: _dragging && _dx > 0 ? 1 : 0,
                        child: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                tok.dark ? const Color(0x05FFFFFF) : Colors.transparent,
                                const Color(0x33FFB020),
                              ],
                            ),
                          ),
                          child: Row(
                            children: [
                              MhIcon('arrowLeft', size: 15, color: tok.dark ? const Color(0xFFFFD28A) : const Color(0xFF8A5A00)),
                              const SizedBox(width: 8),
                              Text('MOVE BACK', style: sans(11, weight: 700, em: .08, color: tok.dark ? const Color(0xFFFFD28A) : const Color(0xFF8A5A00))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Opacity(
                        opacity: _dragging && _dx < 0 ? 1 : 0,
                        child: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                const Color(0x3337D67A),
                                tok.dark ? const Color(0x05FFFFFF) : Colors.transparent,
                              ],
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text('MOVE FORWARD', style: sans(11, weight: 700, em: .08, color: tok.dark ? const Color(0xFF8EE8B4) : const Color(0xFF0F7A44))),
                              const SizedBox(width: 8),
                              MhIcon('arrowRight', size: 15, color: tok.dark ? const Color(0xFF8EE8B4) : const Color(0xFF0F7A44)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(_dx.clamp(-150.0, 150.0).toDouble(), 0),
              child: Opacity(
                opacity: opacity,
                child: GestureDetector(
                  onHorizontalDragStart: (_) => setState(() => _dragging = true),
                  onHorizontalDragUpdate: (details) => setState(() => _dx += details.delta.dx),
                  onHorizontalDragEnd: (_) {
                    final dx = _dx;
                    setState(() {
                      _dragging = false;
                      _dx = 0;
                    });
                    if (dx.abs() > 70) state.cycleStatus(widget.task.id, dx < 0 ? 1 : -1);
                  },
                  child: _TaskCard(task: widget.task),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MhTheme.of(context).isDesktop;
    if (!isDesktop) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final w = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: 12,
          children: [for (final c in children) SizedBox(width: w, child: c)],
        );
      },
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, this.pool = false});

  final Task task;
  final bool pool;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final who = state.person(task.assignee);
    final late = task.deadline.startsWith('Overdue');
    final depts = state.deptsOf(task);

    return GestureDetector(
      onTap: () => state.go('/tasks/${task.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x10FFFFFF) : Colors.white,
          borderRadius: BorderRadius.circular(R.taskCard),
          border: Border.all(color: tok.dark ? const Color(0x1FFFFFFF) : const Color(0x0E1A121E)),
          boxShadow: tok.dark
              ? const [BoxShadow(color: Color(0x80000000), blurRadius: 3, offset: Offset(0, 1))]
              : tok.shadow1,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(R.taskCard),
          child: Stack(
            children: [
              Positioned(left: 0, top: 0, bottom: 0, width: 4, child: Container(color: tok.team(task.team))),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 13, 13, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (task.image != null)
                          SizedBox(
                            width: 52,
                            height: 52,
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: Image.asset(task.image!, width: 52, height: 52, fit: BoxFit.cover),
                                ),
                                if (task.isTree)
                                  const Positioned.fill(
                                    child: Center(
                                      child: SizedBox(width: 20, height: 20, child: PlayDot(small: true)),
                                    ),
                                  ),
                              ],
                            ),
                          )
                        else
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0A1A121E),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: tok.line),
                            ),
                            child: Center(child: MhIcon('file', size: 19, color: tok.muted)),
                          ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 5,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (task.isTree) const TeamTag('', tree: true) else _TypeChip('Normal', tok.muted),
                                  _PriChip(task.priority),
                                  for (final d in depts.take(3)) TeamTag(d),
                                  if (late) const OverduePill(),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Text(
                                task.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: sans(15.5, weight: 650, em: -.015, lh: 1.28, color: tok.text),
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  if (task.assignee != null) ...[
                                    Av(who, size: 'xs'),
                                    const SizedBox(width: 6),
                                  ],
                                  Text(
                                    task.assignee == null ? 'Unowned' : who.firstName,
                                    style: sans(11, color: tok.dim),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    width: 2,
                                    height: 2,
                                    decoration: BoxDecoration(color: tok.dim, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(task.deadline, style: sans(11, color: tok.dim)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      children: [
                        Expanded(child: _Counts(task)),
                        const SizedBox(width: 8),
                        if (pool)
                          Btn(
                            label: 'Claim',
                            icon: 'plus',
                            small: true,
                            kind: BtnKind.primary,
                            onTap: () => state.claimTask(task.id),
                          )
                        else
                          StatusPill(task.status),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The four counts the review pipeline runs on. The card keeps these and the
/// status pill only: no progress bar and no fraction, so the maths is not
/// repeated three times the way the hunda-12 build does it.
class _Counts extends StatelessWidget {
  const _Counts(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final t = task;
    final int approved = t.subtasks.isEmpty
        ? (t.status == 'done' ? 1 : 0)
        : t.subtasks.where((s) => s.status == 'done').length;
    final int inProgress = t.subtasks.isEmpty
        ? (t.status == 'progress' ? 1 : 0)
        : t.subtasks.where((s) => s.status == 'progress').length;
    final int leaderReview = t.subtasks.isEmpty
        ? (t.leaderStatus == 'pending' ? 1 : 0)
        : t.subtasks.where((s) => s.status == 'review').length;
    final int finalReview = t.finalStatus == 'awaiting' ? 1 : 0;
    final items = <List<Object>>[
      ['approved', approved],
      ['in progress', inProgress],
      ['leader review', leaderReview],
      ['final review', finalReview],
    ];
    return Wrap(
      spacing: 9,
      runSpacing: 3,
      children: [
        for (final it in items)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${it[1]} ',
                  style: sans(11, weight: 700, color: (it[1] as int) == 0 ? tok.dim : tok.text),
                ),
                TextSpan(text: it[0] as String, style: sans(10.5, color: tok.dim)),
              ],
            ),
          ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tok.line),
      ),
      child: Text(text.toUpperCase(), style: sans(9, weight: 700, em: .1, color: color)),
    );
  }
}

class _PriChip extends StatelessWidget {
  const _PriChip(this.priority);

  final String priority;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    late Color color;
    switch (priority) {
      case 'high':
        color = const Color(0xFFE2542F);
        break;
      case 'low':
        color = tok.muted;
        break;
      default:
        color = const Color(0xFFB07D18);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: tok.dark ? .14 : .1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Text(
        priority[0].toUpperCase() + priority.substring(1),
        style: sans(9.5, weight: 600, color: color),
      ),
    );
  }
}

/// The team leader's own queue: submissions waiting on their review, with the
/// decision inline so the gate is real and not a screen they have to hunt for.
class _LeaderStrip extends StatelessWidget {
  const _LeaderStrip();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final queue = state.leaderQueue;
    if (queue.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tok.accent.withValues(alpha: tok.dark ? .1 : .05),
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: tok.accent.withValues(alpha: .32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MhIcon('check', size: 15, color: tok.accent),
              const SizedBox(width: 8),
              Text('AWAITING YOUR REVIEW', style: sans(10.5, weight: 700, em: .1, color: tok.accent)),
              const Spacer(),
              Text('${queue.length}', style: sans(11, weight: 700, color: tok.accent)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Your team submitted this work. Approve it to send it to Miss Maha, or send it back with a note.',
            style: sans(11.5, lh: 1.5, color: tok.muted),
          ),
          const SizedBox(height: 10),
          for (final t in queue) ...[
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => state.go('/tasks/${t.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title, style: sans(12.5, weight: 600, color: tok.text)),
                        const SizedBox(height: 3),
                        Text(
                          '${state.person(t.memberId.isEmpty ? (t.assignee ?? t.leaderId) : t.memberId).firstName} · v${t.versions} · ${t.submitted}',
                          style: sans(10.5, color: tok.dim),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Btn(
                  label: 'Approve',
                  small: true,
                  kind: BtnKind.primary,
                  onTap: () => state.leaderDecide(t.id, true),
                ),
                const SizedBox(width: 7),
                Btn(
                  label: 'Revision',
                  small: true,
                  kind: BtnKind.ghost,
                  onTap: () => askRevisionNote(context, state, t),
                ),
              ],
            ),
            if (t != queue.last) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// The leader writes the feedback themselves; a revision without a note is
/// refused here for the same reason it is refused on the admin side.
Future<void> askRevisionNote(BuildContext context, AppState state, Task t) async {
  final controller = TextEditingController();
  final member = state.person(t.memberId.isEmpty ? (t.assignee ?? t.leaderId) : t.memberId).firstName;
  final note = await showDialog<String>(
    context: context,
    barrierColor: const Color(0x99000000),
    builder: (ctx) => _RevisionNoteDialog(title: t.title, member: member, controller: controller),
  );
  if (note == null) return;
  state.leaderDecide(t.id, false, note: note);
  controller.dispose();
}

class _RevisionNoteDialog extends StatefulWidget {
  const _RevisionNoteDialog({required this.title, required this.member, required this.controller});

  final String title;
  final String member;
  final TextEditingController controller;

  @override
  State<_RevisionNoteDialog> createState() => _RevisionNoteDialogState();
}

class _RevisionNoteDialogState extends State<_RevisionNoteDialog> {
  bool _missing = false;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
      child: Container(
        width: 430,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: tok.surface2,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: tok.line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Send it back with a note', style: sans(15.5, weight: 700, color: tok.text)),
            const SizedBox(height: 6),
            Text(
              '${widget.title} goes back to ${widget.member} with your feedback.',
              style: sans(12, lh: 1.5, color: tok.muted),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: tok.field,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _missing ? tok.accent : tok.line),
              ),
              child: TextField(
                controller: widget.controller,
                autofocus: true,
                maxLines: 3,
                style: sans(12.5, lh: 1.5, color: tok.text),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'What has to change before this can go to Miss Maha?',
                  hintStyle: sans(12.5, lh: 1.5, color: tok.dim),
                ),
                onChanged: (_) {
                  if (_missing) setState(() => _missing = false);
                },
              ),
            ),
            if (_missing) ...[
              const SizedBox(height: 7),
              Text('A revision needs a note.', style: sans(11.5, weight: 600, color: tok.accent)),
            ],
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: Btn(
                    label: 'Cancel',
                    block: true,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Btn(
                    label: 'Send revision',
                    icon: 'undo',
                    kind: BtnKind.primary,
                    block: true,
                    onTap: () {
                      final text = widget.controller.text.trim();
                      if (text.isEmpty) {
                        setState(() => _missing = true);
                        return;
                      }
                      Navigator.of(context).pop(text);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
