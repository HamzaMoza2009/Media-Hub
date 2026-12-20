import 'package:flutter/material.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MhTheme.of(context).isDesktop;
    return _TaskDetailBody(
      taskId: taskId,
      inSheet: false,
      isDesktop: isDesktop,
    );
  }
}

/// The same content in the prototype's bottom sheet, used on phones.
class TaskDetailSheet extends StatelessWidget {
  const TaskDetailSheet({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final task = state.task(taskId);
    if (task == null) return const SizedBox.shrink();
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: state.closeTaskSheet,
            child: Container(
              color: tok.dark
                  ? const Color(0x9E040406)
                  : const Color(0x4D30222C),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          top: 70,
          child: Glass(
            radius: 28,
            blur: 28,
            color: tok.glassSheet,
            border: const Color(0x1FFFFFFF),
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: Container(
                      width: 46,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0x38FFFFFF),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${Seed.teams[task.team]!.name} · ${task.isTree ? 'Tree task' : 'Normal task'}'
                              .toUpperCase(),
                          style: sans(12, weight: 600, em: .1, color: tok.dim),
                        ),
                      ),
                      IconBtn(icon: 'x', size: 34, onTap: state.closeTaskSheet),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _TaskDetailBody(
                      taskId: taskId,
                      inSheet: true,
                      isDesktop: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskDetailBody extends StatelessWidget {
  const _TaskDetailBody({
    required this.taskId,
    required this.inSheet,
    required this.isDesktop,
  });

  final String taskId;
  final bool inSheet;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final task = state.task(taskId);
    if (task == null || !state.taskScope().any((t) => t.id == taskId)) {
      return Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          'This task is not in your workspace.',
          style: sans(13.5, color: tok.muted),
        ),
      );
    }
    final user = state.user!;
    final progress = state.progressOf(task);
    final who = state.person(task.assignee);
    final team = Seed.teams[task.team]!;

    final hero = SizedBox(
      height: inSheet ? 210 : (isDesktop ? 300 : 186),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(inSheet ? 20 : (isDesktop ? 20 : 0)),
              bottomRight: Radius.circular(inSheet ? 20 : (isDesktop ? 20 : 0)),
              topLeft: Radius.circular(inSheet ? 20 : (isDesktop ? 20 : 0)),
              topRight: Radius.circular(inSheet ? 20 : (isDesktop ? 20 : 0)),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (task.image != null)
                  Image.asset(task.image!, fit: BoxFit.cover),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, .35, 1],
                      colors: const [
                        Color(0x5908080B),
                        Color(0x1A08080B),
                        Color(0xFA08080B),
                      ],
                    ),
                  ),
                ),
                const ViewfinderCorners(inset: 10, size: 18, topOnly: true),
              ],
            ),
          ),
          MetaChip(Seed.durations[task.id] ?? '00:30', top: 10, right: 10),
          if (!inSheet)
            Positioned(
              top: 14,
              left: 18,
              child: GestureDetector(
                onTap: () => state.go('/tasks'),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0x9908080B),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0x29FFFFFF)),
                  ),
                  child: const Center(
                    child: MhIcon('arrowLeft', size: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final titleCard = Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: tok.glassTitleCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: tok.dark ? const Color(0x17FFFFFF) : const Color(0xE6FFFFFF),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 40,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TeamTag(task.team),
              const SizedBox(width: 6),
              if (task.isTree)
                const TeamTag('', tree: true, label: 'Tree task')
              else
                const TeamTag('', label: 'Normal task'),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            task.title,
            style: display(
              24,
              weight: 700,
              em: -.035,
              lh: 1.06,
              color: tok.text,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(task.status),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MhIcon('clock', size: 12, color: tok.muted),
                  const SizedBox(width: 4),
                  Text(task.deadline, style: sans(11, color: tok.muted)),
                ],
              ),
              Text(
                task.priority == 'high' ? 'High priority' : 'Normal',
                style: sans(
                  11,
                  weight: 600,
                  color: task.priority == 'high' ? tok.accent : tok.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    // The leader gets the same two moves the swipe gives them, as buttons,
    // because there is no swipe on desktop.
    final isTeamLead = user.role == 'lead' && task.team == user.team;
    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (task.status == 'done')
          Btn(
            label: 'Share',
            icon: 'share',
            kind: BtnKind.primary,
            onTap: () => state.openShare('task', task.id),
          )
        // The member's single move: submit their own work for the lead's review.
        else if (!task.isTree && task.assignee == user.id && task.status != 'review')
          Btn(
            label: 'Submit for review',
            icon: 'upload',
            onTap: () => state.deliverFiles(task.id),
          ),
        if (isTeamLead) ...[
          Btn(
            label: 'Move back',
            icon: 'arrowLeft',
            onTap: () => state.moveBack(task.id),
          ),
          Btn(
            label: 'Move forward',
            icon: 'arrowRight',
            kind: BtnKind.primary,
            onTap: () => state.moveForward(task.id),
          ),
        ],
        if (task.assignee == null && !task.isTree) ...[
          // Miss Maha administers and a guest only watches: neither takes work.
          if (state.canClaimWork)
            Btn(
              label: 'Claim this task',
              icon: 'plus',
              kind: BtnKind.primary,
              onTap: () => state.claimTask(task.id),
            ),
        ] else if (task.assignee == user.id ||
            user.role == 'admin' ||
            isTeamLead)
          Btn(
            label: 'Release to pool',
            icon: 'arrowLeft',
            onTap: () => state.releaseTask(task.id),
          ),
      ],
    );

    final kv = LayoutBuilder(
      builder: (context, constraints) {
        final columns = isDesktop ? 4 : 2;
        final cells = [
          _KvCell(
            label: 'Owner',
            child: task.assignee == null
                ? Text(
                    'Unowned',
                    style: sans(12.5, weight: 600, color: tok.muted),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Av(who, size: 'sm'),
                      const SizedBox(width: 7),
                      Text(
                        who.firstName,
                        style: sans(12.5, weight: 600, color: tok.text),
                      ),
                    ],
                  ),
          ),
          _KvCell(
            label: 'Team',
            child: Text(
              team.name,
              style: sans(12.5, weight: 600, color: tok.text),
            ),
          ),
          _KvCell(
            label: 'Priority',
            child: Text(
              task.priority == 'high' ? 'High' : 'Normal',
              style: sans(
                12.5,
                weight: 600,
                color: task.priority == 'high'
                    ? const Color(0xFFFF8A63)
                    : tok.text,
              ),
            ),
          ),
          _KvCell(
            label: 'Due',
            child: Text(
              task.deadline,
              style: sans(12.5, weight: 600, color: tok.text),
            ),
          ),
        ];
        return Column(
          children: [
            for (var i = 0; i < cells.length; i += columns)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  children: [
                    for (var c = 0; c < columns; c++) ...[
                      if (c > 0) const SizedBox(width: 9),
                      Expanded(
                        child: i + c < cells.length
                            ? cells[i + c]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );

    final subtasks = progress != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead(
                label: 'Subtasks',
                trailing: Text(
                  '${progress.done} of ${progress.total} done',
                  style: sans(12.5, color: tok.muted),
                ),
              ),
              _Timeline(task: task),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: tok.line),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    children: [
                      for (var i = 0; i < task.subtasks.length; i++)
                        _SubtaskRow(
                          task: task,
                          subtask: task.subtasks[i],
                          last: i == task.subtasks.length - 1,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead(
                label: 'Checklist',
                trailing: Text('1 of 2', style: sans(12.5, color: tok.muted)),
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: tok.line),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    children: [
                      _ChecklistRow(
                        title: 'Export final files',
                        who: who.firstName,
                        done: true,
                        last: false,
                      ),
                      _ChecklistRow(
                        title: 'Post to the school account',
                        who: who.firstName,
                        done: false,
                        last: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );

    final attachments = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(
          label: 'Attachments',
          trailing: Text(
            '${task.attachments.length} files',
            style: sans(12.5, color: tok.muted),
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: task.attachments.length,
            separatorBuilder: (_, _) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final a = task.attachments[index];
              return SizedBox(
                width: 112,
                child: Container(
                  decoration: BoxDecoration(
                    color: tok.surface2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tok.line),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: a.type == 'img'
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                height: 72,
                                child: Image.asset(a.src!, fit: BoxFit.cover),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 7,
                                ),
                                child: Text(
                                  a.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: sans(10, color: tok.muted),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              MhIcon('file', size: 20, color: tok.dim),
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  a.name,
                                  textAlign: TextAlign.center,
                                  style: sans(9.5, lh: 1.25, color: tok.muted),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );

    final comments = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(
          label: 'Comments',
          trailing: Text(
            '${task.comments.length}',
            style: sans(12.5, color: tok.muted),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
              if (task.comments.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Text(
                    'No comments yet.',
                    style: sans(12.5, color: tok.dim),
                  ),
                )
              else
                for (var i = 0; i < task.comments.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      border: i == task.comments.length - 1
                          ? null
                          : Border(bottom: BorderSide(color: tok.line)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Av(state.person(task.comments[i].who), size: 'sm'),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    state
                                        .person(task.comments[i].who)
                                        .firstName,
                                    style: sans(
                                      12,
                                      weight: 600,
                                      color: tok.text,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    task.comments[i].when,
                                    style: sans(10.5, color: tok.dim),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                task.comments[i].text,
                                style: sans(
                                  12.5,
                                  lh: 1.45,
                                  color: tok.dark
                                      ? const Color(0xFFC9C9D3)
                                      : tok.muted,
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
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(13, 8, 8, 8),
          decoration: BoxDecoration(
            color: tok.dark ? const Color(0x08FFFFFF) : Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: tok.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  style: sans(12.5, color: tok.text),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Write a comment…',
                    hintStyle: sans(12.5, color: tok.dim),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => state.toast('Comment added'),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: tok.accent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Center(
                    child: MhIcon('send', size: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        hero,
        Padding(
          padding: EdgeInsets.only(
            left: inSheet ? 4 : (isDesktop ? 24 : 12),
            right: inSheet ? 4 : (isDesktop ? 24 : 12),
          ),
          child: OverlapUp(
            dy: inSheet ? 24 : (isDesktop ? 40 : 30),
            child: titleCard,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop && !inSheet ? 0 : 18,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Text(task.desc, style: sans(13.5, lh: 1.55, color: tok.muted)),
              const SizedBox(height: 14),
              kv,
              const SizedBox(height: 12),
              actions,
              subtasks,
              attachments,
              comments,
            ],
          ),
        ),
      ],
    );

    if (inSheet) return body;
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Padding(
            padding: EdgeInsets.only(bottom: isDesktop ? 56 : 112),
            child: body,
          ),
        ),
      ),
    );
  }
}

class _KvCell extends StatelessWidget {
  const _KvCell({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x07FFFFFF) : const Color(0x091A121E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tok.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: sans(9.5, weight: 600, em: .12, color: tok.dim),
          ),
          const SizedBox(height: 5),
          child,
        ],
      ),
    );
  }
}

class _SubtaskRow extends StatelessWidget {
  const _SubtaskRow({
    required this.task,
    required this.subtask,
    required this.last,
  });

  final Task task;
  final Subtask subtask;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final done = subtask.status == 'done';
    // The real task behind this row: tapping a row opens it, and the lead's
    // approve and reopen are explicit actions on the row itself.
    final pos = task.subtasks.indexOf(subtask) + 1;
    Task? child;
    for (final k in state.subtasksOf(task.id)) {
      if (k.treePos == pos) child = k;
    }
    final u = state.user;
    final label = done
        ? 'done'
        : subtask.status == 'progress'
        ? 'in progress'
        : subtask.status == 'review'
        ? 'in review'
        : 'in progress';
    return GestureDetector(
      onTap: () => child != null
          ? state.go('/tasks/${child.id}')
          : state.toggleSubtask(task.id, subtask.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x05FFFFFF) : Colors.white,
          border: last ? null : Border(bottom: BorderSide(color: tok.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: done ? tok.ok : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: done ? tok.ok : const Color(0x33FFFFFF),
                  width: 1.5,
                ),
              ),
              child: done
                  ? const Center(
                      child: MhIcon(
                        'check',
                        size: 11,
                        color: Color(0xFF08130C),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subtask.title,
                    style: sans(
                      13,
                      weight: 500,
                      lh: 1.3,
                      color: done ? tok.muted : tok.text,
                      decoration: done ? TextDecoration.lineThrough : null,
                      decorationColor: const Color(0x40FFFFFF),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${state.person(subtask.assignee).firstName} · $label',
                    style: sans(10.5, color: tok.dim),
                  ),
                ],
              ),
            ),
            if (child != null && state.isLead && (u?.role == 'admin' || child.team == u?.team)) ...[
              const SizedBox(width: 6),
              if (child.leaderStatus == 'pending')
                Btn(
                  label: 'Approve',
                  small: true,
                  kind: BtnKind.primary,
                  onTap: () => state.leaderDecide(child!.id, true),
                )
              else if (child.status == 'done')
                Btn(
                  label: 'Reopen',
                  small: true,
                  onTap: () => state.openRevisionNote(child!.id),
                ),
            ],
            const SizedBox(width: 8),
            StatusPill(subtask.status),
          ],
        ),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.title,
    required this.who,
    required this.done,
    required this.last,
  });

  final String title;
  final String who;
  final bool done;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x05FFFFFF) : Colors.white,
        border: last ? null : Border(bottom: BorderSide(color: tok.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: done ? tok.ok : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: done ? tok.ok : const Color(0x33FFFFFF),
                width: 1.5,
              ),
            ),
            child: done
                ? const Center(
                    child: MhIcon('check', size: 11, color: Color(0xFF08130C)),
                  )
                : null,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: sans(
                    13,
                    weight: 500,
                    color: done ? tok.muted : tok.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  done ? '$who · done' : who,
                  style: sans(10.5, color: tok.dim),
                ),
              ],
            ),
          ),
          // An unticked step carries no status word at all: the empty circle
          // already says it is not done.
          if (done) StatusPill('done'),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 28,
          child: Row(
            children: [
              for (var i = 0; i < task.subtasks.length; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Expanded(child: _Segment(status: task.subtasks[i].status)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('DAY 1 · 08:00', style: sans(9, em: .06, color: tok.dim)),
            const Spacer(),
            Text('DELIVERY · MON 21', style: sans(9, em: .06, color: tok.dim)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _Legend(color: const Color(0xFFFF5A3D), label: 'Done'),
            const SizedBox(width: 12),
            _Legend(
              hatched: true,
              color: const Color(0xFFFF5A3D),
              label: 'In progress',
            ),
            const SizedBox(width: 12),
            _Legend(color: const Color(0x80FFB020), label: 'In review'),
          ],
        ),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    if (status == 'progress') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: CustomPaint(
          painter: _HatchPainter(),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x6BFF5A2E)),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      );
    }
    late Color color;
    Color? border;
    switch (status) {
      case 'done':
        color = Colors.transparent;
        break;
      case 'review':
        color = const Color(0x42FFB020);
        border = const Color(0x6BFFB020);
        break;
      default:
        color = const Color(0x0EFFFFFF);
        border = const Color(0x17FFFFFF);
    }
    return Container(
      decoration: BoxDecoration(
        gradient: status == 'done'
            ? mhGradient(180, const [Color(0xFFFF6A3D), Color(0xFFC23C14)])
            : null,
        color: status == 'done' ? null : color,
        borderRadius: BorderRadius.circular(4),
        border: border == null ? null : Border.all(color: border),
      ),
    );
  }
}

class _HatchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x9EFF5A2E);
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4)),
    );
    for (var x = -size.height; x < size.width + size.height; x += 8) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + 4, size.height)
        ..lineTo(x + 4 + size.height, 0)
        ..lineTo(x + size.height, 0)
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.label,
    required this.color,
    this.hatched = false,
  });

  final String label;
  final Color color;
  final bool hatched;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 8,
          height: 8,
          child: hatched
              ? CustomPaint(painter: _HatchPainter())
              : Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
        ),
        const SizedBox(width: 5),
        Text(label, style: sans(9.5, em: .02, color: tok.dim)),
      ],
    );
  }
}
