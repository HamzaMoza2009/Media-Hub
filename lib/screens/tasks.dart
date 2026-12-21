import 'dart:async';

import 'package:flutter/material.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../shell/shell.dart';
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
    // One list, in the order the team works through it: the pool anyone can
    // claim, then work already under way, then what is waiting for review, and
    // last the tasks that are assigned but not started. Inside a group the
    // soonest deadline comes first, so anything overdue leads its group.
    // Finished work folds away at the bottom behind its count.
    final open = list.where((t) => t.status != 'done').toList();
    final doneList = list.where((t) => t.status == 'done').toList();
    // Nobody can claim a tree, so a tree is never in the open pool.
    bool inPool(Task t) => t.assignee == null && !t.isTree;
    int groupOf(Task t) {
      if (inPool(t)) return 0;
      if (t.status == 'progress') return 1;
      if (t.status == 'review') return 2;
      return 3;
    }
    int byGroup(Task a, Task b) {
      final g = groupOf(a).compareTo(groupOf(b));
      if (g != 0) return g;
      final d = a.due.compareTo(b.due);
      if (d != 0) return d;
      return a.title.compareTo(b.title);
    }
    final ordered = List<Task>.of(open)..sort(byGroup);

    // The mobile route `/tasks/<id>` shows the list with the detail sheet on top.
    final routeTaskId = state.route.startsWith('/tasks/') ? state.route.split('/')[2] : null;
    final sheetId = isDesktop ? null : routeTaskId;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The admin's team chips already say which teams are in view, so the
        // kicker would only repeat them. A lead and a member keep their own
        // team name here: nothing else on their page says it.
        if (user.role != 'admin') ...[
          Kicker(state.teamName(user)),
          const SizedBox(height: 8),
        ],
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
          '${all.length} · $overdue overdue',
          style: sans(12.5, em: -.01, color: tok.muted),
        ),
      ],
    );

    // On a phone the page is a header and a list: the title keeps the left, a
    // compact New task sits on the right, and the cards start right below the
    // filters so the first one is on screen without scrolling.
    final header = isDesktop
        ? heading
        : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: heading),
              if (caps.createTask) ...[
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Btn(label: 'New task', icon: 'plus', small: true, onTap: state.openCompose),
                ),
              ],
            ],
          );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        SizedBox(height: isDesktop ? 16 : 14),
        _Segment(
          value: state.filter,
          items: [
            ['all', 'All', counts['all']!],
            ['normal', 'Normal', counts['normal']!],
            ['tree', 'Tree', counts['tree']!],
            if (counts['mine']! > 0) ['mine', 'Mine', counts['mine']!],
          ],
          onChanged: state.setFilter,
        ),
        // The two filter rows read as one block, so they sit closer to each
        // other than to anything above or below them.
        if (user.role == 'admin') ...[
          SizedBox(height: isDesktop ? 10 : 8),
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
        ],
        if (user.role == 'lead' && state.leaderQueue.isNotEmpty) ...[
          SizedBox(height: isDesktop ? 16 : 12),
          const _LeaderStrip(),
        ],
        // Each state gets its own band with a quiet header, so the list reads as
        // three groups instead of one run of identical cards.
        for (final group in [
          ('Pool', ordered.where((t) => groupOf(t) == 0).toList()),
          ('In progress', ordered.where((t) => groupOf(t) == 1).toList()),
          ('In review', ordered.where((t) => groupOf(t) == 2).toList()),
          ('Not started', ordered.where((t) => groupOf(t) == 3).toList()),
        ])
          if (group.$2.isNotEmpty) ...[
            SizedBox(height: isDesktop ? 18 : 13),
            _GroupHead(label: group.$1, count: group.$2.length),
            SizedBox(height: isDesktop ? 10 : 8),
            _Grid(children: [for (final t in group.$2) _SwipeWrap(task: t, pool: inPool(t))]),
          ],
        if (doneList.isNotEmpty) ...[
          SizedBox(height: isDesktop ? 20 : 14),
          _DoneFold(
            count: doneList.length,
            cards: [for (final t in doneList) _SwipeWrap(task: t)],
          ),
        ],
        if (list.isEmpty) ...[
          const SizedBox(height: 16),
          EmptyState(
            icon: 'tasks',
            title: 'No tasks match',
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
        if (state.undoLabel != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: isDesktop ? 26 : 92,
            child: Center(child: _UndoBar(label: state.undoLabel!)),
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

/// A card that moves when swiped: right for the step forward, left to send it
/// back. A card with nothing to do for this person stays still.
class _Swipeable extends StatefulWidget {
  const _Swipeable({
    required this.child,
    this.forward,
    this.back,
    this.onForward,
    this.onBack,
    this.radius = 16,
    this.backing,
  });

  final Widget child;
  final String? forward;
  final String? back;
  final VoidCallback? onForward;
  final VoidCallback? onBack;
  final double radius;
  final Color? backing;

  @override
  State<_Swipeable> createState() => _SwipeableState();
}

class _SwipeableState extends State<_Swipeable> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.forward == null && widget.back == null) return widget.child;
    final tok = MhTheme.colors(context);
    final dx = _dx.clamp(-170.0, 170.0).toDouble();
    final forwardSide = dx >= 0;
    final label = forwardSide ? widget.forward : widget.back;
    final tint = forwardSide
        ? (tok.dark ? const Color(0xFF8EE8B4) : const Color(0xFF0F7A44))
        : (tok.dark ? const Color(0xFFFFB020) : const Color(0xFF8A5A00));
    final glow = forwardSide ? const Color(0x332ECC71) : const Color(0x33FFB020);

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              color:
                  widget.backing ??
                  (tok.dark ? const Color(0xFF0B0B10) : const Color(0xFFE8E2DC)),
              child: Align(
                alignment: forwardSide
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Opacity(
                  opacity: dx.abs() < 6 ? 0 : 1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: forwardSide
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        end: forwardSide
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        colors: [
                          tok.dark ? const Color(0x05FFFFFF) : Colors.transparent,
                          glow,
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (forwardSide) ...[
                          Text(
                            label ?? '',
                            style: sans(11, weight: 700, em: .08, color: tint),
                          ),
                          const SizedBox(width: 8),
                          MhIcon('arrowRight', size: 15, color: tint),
                        ] else ...[
                          MhIcon('arrowLeft', size: 15, color: tint),
                          const SizedBox(width: 8),
                          Text(
                            label ?? '',
                            style: sans(11, weight: 700, em: .08, color: tint),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(dx, 0),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (details) {
                final d = details.delta.dx;
                if (d > 0 && widget.forward == null) return;
                if (d < 0 && widget.back == null) return;
                setState(() => _dx += d);
              },
              onHorizontalDragEnd: (_) {
                final moved = _dx;
                setState(() => _dx = 0);
                if (moved > 70) {
                  widget.onForward?.call();
                } else if (moved < -70) {
                  widget.onBack?.call();
                }
              },
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeWrap extends StatelessWidget {
  const _SwipeWrap({required this.task, this.pool = false});

  final Task task;
  final bool pool;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final t = task;
    String? forward;
    String? back;
    VoidCallback? onForward;
    VoidCallback? onBack;
    if (state.canDecideSwipe(t)) {
      forward = 'Approve';
      back = 'Request revision';
      onForward = () => state.swipeApprove(t.id);
      onBack = () => state.swipeRevision(t.id);
    } else if (state.isTeamLeadOf(t)) {
      if (state.canMoveForwardSwipe(t)) {
        forward = 'Move forward';
        onForward = () => state.swipeMoveForward(t.id);
      }
      if (state.canMoveBackSwipe(t)) {
        back = 'Move back';
        onBack = () => state.swipeMoveBack(t.id);
      }
    } else {
      if (state.canSubmitSwipe(t)) {
        forward = 'Submit for review';
        onForward = () => state.swipeSubmit(t.id);
      }
      if (state.canReleaseSwipe(t)) {
        back = 'Release';
        onBack = () => state.swipeRelease(t.id);
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _Swipeable(
        forward: forward,
        back: back,
        onForward: onForward,
        onBack: onBack,
        radius: R.taskCard,
        child: _TaskCard(task: t, pool: pool),
      ),
    );
  }
}


class _DoneFold extends StatefulWidget {
  const _DoneFold({required this.count, required this.cards});

  final int count;
  final List<Widget> cards;

  @override
  State<_DoneFold> createState() => _DoneFoldState();
}

class _DoneFoldState extends State<_DoneFold> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => setState(() => _open = !_open),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: tok.line),
            ),
            child: Row(
              children: [
                MhIcon(_open ? 'arrowUp' : 'arrowDown', size: 13, color: tok.dim),
                const SizedBox(width: 8),
                Text('Done', style: sans(12, weight: 600, color: tok.muted)),
                const Spacer(),
                Text('${widget.count}', style: display(11, weight: 700, color: tok.text)),
              ],
            ),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: 10),
          _Grid(children: widget.cards),
        ],
      ],
    );
  }
}

class _GroupHead extends StatelessWidget {
  const _GroupHead({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Row(
      children: [
        Text(
          label.toUpperCase(),
          style: sans(10, weight: 700, em: .13, color: tok.muted),
        ),
        const SizedBox(width: 7),
        Text('$count', style: sans(10, weight: 700, em: .06, color: tok.dim)),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: tok.line)),
      ],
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

class _Thumb extends StatelessWidget {
  const _Thumb({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    // One tile whatever the card holds: same size, same radius, same edge. An
    // image without a usable preview falls back to the icon rather than showing
    // a blur.
    const size = 52.0;
    const radius = 12.0;
    final hasImage = task.image != null;
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasImage)
              Image.asset(task.image!, width: size, height: size, fit: BoxFit.cover)
            else
              Container(
                decoration: BoxDecoration(
                  color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0A1A121E),
                  borderRadius: BorderRadius.circular(radius),
                ),
                child: Center(child: MhIcon(task.isTree ? 'tasks' : 'file', size: 19, color: tok.muted)),
              ),
            if (hasImage)
              // A single quiet wash keeps every photo at the same depth, so the
              // row of tiles reads as one set.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0x33000000)],
                  ),
                ),
              ),
            if (task.isTree)
              const Positioned.fill(
                child: Center(child: SizedBox(width: 20, height: 20, child: PlayDot(small: true))),
              ),
          ],
        ),
      ),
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

    return GestureDetector(
      onTap: () => state.go('/tasks/${task.id}'),
      child: Container(
        // Claimable work is the one thing on this page that is asking for a
        // person, so it is the one card that carries the accent.
        decoration: BoxDecoration(
          color: pool
              ? (tok.dark ? const Color(0x14FF6A2E) : const Color(0x0FFF6A2E))
              : (tok.dark ? const Color(0x0DFFFFFF) : Colors.white),
          borderRadius: BorderRadius.circular(R.taskCard),
          border: Border.all(
            color: pool
                ? (tok.dark ? const Color(0x4DFF6A2E) : const Color(0x33FF6A2E))
                : (tok.dark ? const Color(0x17FFFFFF) : const Color(0x0E1A121E)),
          ),
          boxShadow: tok.dark
              ? const [BoxShadow(color: Color(0x80000000), blurRadius: 3, offset: Offset(0, 1))]
              : tok.shadow1,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(R.taskCard),
          child: Stack(
            children: [
              Positioned(left: 0, top: 0, bottom: 0, width: 4, child: Container(color: pool ? tok.accent : tok.team(task.team).withValues(alpha: .85))),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 13, 13, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Thumb(task: task),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: sans(15.5, weight: 650, em: -.015, lh: 1.28, color: tok.text),
                              ),
                              if (task.isSubtask) ...[
                                const SizedBox(height: 5),
                                Text(
                                  '${state.task(task.parentId)?.shortTitle ?? 'Tree task'} · ${task.treePos} of ${state.subtasksOf(task.parentId).length}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: sans(11, weight: 600, color: tok.muted),
                                ),
                              ],
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  if (!pool && task.assignee != null) ...[
                                    Av(who, size: 'xs'),
                                    const SizedBox(width: 6),
                                    Text(who.firstName, style: sans(11, color: tok.dim)),
                                    const SizedBox(width: 6),
                                    Container(
                                      width: 2,
                                      height: 2,
                                      decoration: BoxDecoration(color: tok.dim, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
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
                        const Spacer(),
                        if (pool && !task.isTree && state.canClaimWork)
                          Btn(
                            label: 'Claim',
                            icon: 'plus',
                            small: true,
                            kind: BtnKind.primary,
                            onTap: () => state.claimTask(task.id),
                          )
                        // Nobody owns a pool card, so it has no status to show:
                        // being in the pool is the state.
                        else if (!pool)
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
          const SizedBox(height: 10),
          for (final t in queue) ...[
            _Swipeable(
              forward: 'Approve',
              back: 'Revision',
              onForward: () => state.swipeApprove(t.id),
              onBack: () => state.swipeRevision(t.id),
              radius: 12,
              backing: Colors.transparent,
              // On a phone the decision gets its own row: sharing the line with
              // the title pushed the meta text underneath the buttons.
              child: MhTheme.of(context).isDesktop
                  ? Row(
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
                    onTap: () => state.openRevisionNote(t.id),
                  ),
                ],
              )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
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
                        const SizedBox(height: 9),
                        Row(
                          children: [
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
                              onTap: () => state.openRevisionNote(t.id),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            if (t != queue.last) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// The few seconds after a swipe in which it can still be taken back.
class _UndoBar extends StatefulWidget {
  const _UndoBar({required this.label});

  final String label;

  @override
  State<_UndoBar> createState() => _UndoBarState();
}

class _UndoBarState extends State<_UndoBar> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(covariant _UndoBar old) {
    super.didUpdateWidget(old);
    if (old.label != widget.label) _arm();
  }

  void _arm() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 5), () {
      if (mounted) AppStateScope.of(context).clearUndo();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0xFF1C1C21) : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tok.line),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.label, style: sans(12.5, weight: 600, color: tok.text)),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: state.undoLast,
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: tok.text, borderRadius: BorderRadius.circular(999)),
              child: Center(child: Text('Undo', style: sans(11.5, weight: 650, color: tok.bg))),
            ),
          ),
        ],
      ),
    );
  }
}
