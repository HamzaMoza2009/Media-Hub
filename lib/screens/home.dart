import 'package:flutter/material.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import 'admin.dart';
import 'course.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.user!;
    if (user.role == 'admin') return const AdminScreen();
    if (user.role == 'guest') return const CourseScreen();
    return const _MemberHome();
  }
}

class _MemberHome extends StatelessWidget {
  const _MemberHome();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final user = state.user!;

    final scope = state.taskScope();
    final mine = scope.where((t) => t.assignee == user.id || t.subtasks.any((s) => s.assignee == user.id)).toList();
    final base = user.role == 'lead' ? scope : (mine.isNotEmpty ? mine : scope);
    final open = base.where((t) => t.status != 'done').toList();
    final overdue = scope.where((t) => t.deadline.startsWith('Overdue')).toList();
    final today = scope.where((t) => t.deadline == 'Today').toList();
    final doneWeek = scope.where((t) => t.status == 'done').length;
    int rank(Task t) => t.deadline.startsWith('Overdue') ? 0 : (t.status == 'review' ? 1 : (t.status == 'progress' ? 2 : 3));
    final sorted = List<Task>.of(open)..sort((a, b) => rank(a).compareTo(rank(b)));
    final deadlineRows = sorted.take(3).toList();
    // The three things that make today today, each task once.
    final needsToday = <Task>[];
    for (final t in [...overdue, ...today, ...scope.where((t) => t.status == 'review')]) {
      if (!needsToday.any((x) => x.id == t.id)) needsToday.add(t);
    }
    final cards = open.take(4).toList();

    final header = Padding(
      padding: EdgeInsets.fromLTRB(isDesktop ? 30 : 18, 2, isDesktop ? 30 : 18, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Kicker('Friday, 18 December'),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: display(26, weight: 700, em: -.03, lh: 1.05, color: tok.text),
                    children: [
                      const TextSpan(text: 'Morning, '),
                      TextSpan(text: '${user.firstName}.', style: TextStyle(color: tok.muted, fontVariations: const [FontVariation('wght', 500)], fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: TeamTag(user.team, label: state.teamName(user)),
          ),
        ],
      ),
    );

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              _Mosaic(
                open: open.length,
                overdue: overdue.length,
                done: doneWeek,
                today: today.length,
                rows: open.take(4).toList(),
                next: sorted.isNotEmpty ? sorted.first : null,
                lead: user.role == 'lead',
                onOpenTasks: () => state.go('/tasks'),
                onOpenNext: () => state.go(sorted.isEmpty ? '/tasks' : '/tasks/${sorted.first.id}'),
                overdueTitle: overdue.isEmpty ? null : overdue.first.shortTitle,
              ),

              if (needsToday.isNotEmpty) ...[
                SecHead(
                  num: '01',
                  label: 'Needs you today',
                  link: 'All',
                  onLink: () => state.go('/tasks'),
                ),
                for (final t in needsToday.take(4))
                  _NeedRow(task: t, onOpen: () => state.go('/tasks/${t.id}')),
              ],
              if (cards.isNotEmpty) ...[
                SecHead(
                  num: '02',
                  label: 'Your work',
                  link: '${open.length} open',
                  onLink: () => state.go('/tasks'),
                ),
                _ShootGrid(tasks: cards),
              ],
            ],
          ),
        ),
      ],
    );

    final rail = SizedBox(
      width: 330,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RailDeadlines(rows: deadlineRows, onOpen: (t) => state.go('/tasks/${t.id}')),
        ],
      ),
    );

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                if (isDesktop)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: main),
                        const SizedBox(width: 22),
                        rail,
                      ],
                    ),
                  )
                else ...[
                  main,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 4),
                        _RailDeadlines(rows: deadlineRows, onOpen: (t) => state.go('/tasks/${t.id}')),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Mosaic extends StatelessWidget {
  const _Mosaic({
    required this.open,
    required this.overdue,
    required this.done,
    required this.today,
    required this.rows,
    required this.next,
    required this.lead,
    required this.onOpenTasks,
    required this.onOpenNext,
    this.overdueTitle,
  });

  final int open;
  final int overdue;
  final int done;
  final int today;
  final List<Task> rows;
  final Task? next;
  final bool lead;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenNext;
  final String? overdueTitle;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    const gap = 10.0;
    // screens.css / overhaul.css / fixes.css: phones get two 110px rows with
    // "a a b b" / "a a c d" and the deadline strip hidden (m-e display:none);
    // desktop adds the full-width strip as a third 84px row.
    final rowHeights = [104.0, 104.0];
    // The prototype switches grid shape on the window width: four columns with
    // half-width lead tiles on phones and from 1180px up (overhaul.css), six
    // columns with three-column lead tiles between 1000 and 1179 (screens.css).
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final fourCol = !isDesktop || viewportWidth >= 1180;
    final cols = fourCol ? 4 : 6;
    final spanLead = fourCol ? 2 : 3;
    final spanToday = fourCol ? 1 : 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final col = (width - gap * (cols - 1)) / cols;
        final totalHeight = rowHeights.reduce((a, b) => a + b) + gap * (rowHeights.length - 1);
        double x(int c) => c * (col + gap);
        return SizedBox(
          height: totalHeight,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                width: col * spanLead + gap * (spanLead - 1),
                height: rowHeights[0] * 2 + gap,
                child: _Tile(
                  gradient: tok.mosaicA,
                  shadow: const [BoxShadow(color: Color(0x42FF4F7D), blurRadius: 36, offset: Offset(0, 16))],
                  foreground: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('$open', style: display(56, weight: 700, em: -.05, lh: .86, color: Colors.white)),
                                const SizedBox(height: 8),
                                Text(
                                  (lead ? 'Team open' : 'My tasks').toUpperCase(),
                                  style: sans(11, weight: 700, em: .1, color: const Color(0xD9FFFFFF)),
                                ),
                              ],
                            ),
                          ),
                          const MhIcon('tasks', size: 18, color: Color(0xB3FFFFFF)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final t in rows.take(3))
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Row(
                                children: [
                                  Container(width: 3, height: 3, decoration: const BoxDecoration(color: Color(0xB3FFFFFF), shape: BoxShape.circle)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      t.shortTitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: sans(11, lh: 1.25, color: const Color(0xE6FFFFFF)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: x(spanLead),
                top: 0,
                width: col * spanLead + gap * (spanLead - 1),
                height: rowHeights[0],
                child: _Tile(
                  gradient: tok.mosaicB,
                  shadow: const [BoxShadow(color: Color(0x3DFF2D55), blurRadius: 36, offset: Offset(0, 16))],
                  foreground: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('$overdue', style: display(34, weight: 700, em: -.05, lh: .92, color: Colors.white)),
                                const SizedBox(height: 8),
                                Text('OVERDUE', style: sans(10, weight: 700, em: .1, color: const Color(0xD9FFFFFF))),
                              ],
                            ),
                          ),
                          const MhIcon('clock', size: 18, color: Color(0xB3FFFFFF)),
                        ],
                      ),
                      if (overdueTitle != null)
                        Text(
                          overdueTitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: sans(11, color: const Color(0xE6FFFFFF)),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: x(spanLead),
                top: rowHeights[0] + gap,
                width: col,
                height: rowHeights[1],
                child: _Tile(
                  color: tok.mosaicC,
                  border: tok.mosaicCBorder,
                  foreground: tok.text,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('$done', style: display(30, weight: 700, em: -.05, lh: .86, color: tok.text)),
                      const SizedBox(height: 8),
                      Text('DONE', style: sans(8.5, weight: 700, em: .13, color: tok.muted)),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: x(spanLead + 1),
                top: rowHeights[0] + gap,
                width: col * spanToday + gap * (spanToday - 1),
                height: rowHeights[1],
                child: _Tile(
                  gradient: tok.mosaicD,
                  shadow: const [BoxShadow(color: Color(0x3D4F7CFF), blurRadius: 36, offset: Offset(0, 16))],
                  foreground: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('$today', style: display(30, weight: 700, em: -.05, lh: .86, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text('TODAY', style: sans(8.5, weight: 700, em: .13, color: const Color(0xD9FFFFFF))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.child,
    required this.foreground,
    this.gradient,
    this.color,
    this.border,
    this.shadow,

  });

  final Widget child;
  final Color foreground;
  final Gradient? gradient;
  final Color? color;
  final Color? border;
  final List<BoxShadow>? shadow;


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? color : null,
        borderRadius: BorderRadius.circular(24),
        border: border == null ? null : Border.all(color: border!),
        boxShadow: shadow,
      ),
      child: child,
    );
  }
}

class _RailDeadlines extends StatelessWidget {
  const _RailDeadlines({required this.rows, required this.onOpen});

  final List<Task> rows;
  final void Function(Task) onOpen;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
        boxShadow: tok.dark ? null : tok.shadow1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Next deadlines', style: sans(9.5, weight: 700, em: .14, color: tok.muted).copyWith(height: 1.2)),
          const SizedBox(height: 6),
          for (final t in rows)
            GestureDetector(
              onTap: () => onOpen(t),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.shortTitle,
                        maxLines: MhTheme.of(context).isDesktop ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: sans(12.5, weight: 500, color: tok.text),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      t.deadline,
                      style: sans(11, color: t.deadline.startsWith('Overdue') ? const Color(0xFFFF7A5C) : tok.muted),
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

class _ShootGrid extends StatelessWidget {
  const _ShootGrid({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MhTheme.of(context).isDesktop;
    final cards = [for (final t in tasks) _ShootCard(task: t)];
    if (!isDesktop) {
      // The row is a carousel on a phone: the next card shows its edge, so the
      // row reads as continuing, but no word is ever cut in half by the screen.
      const peek = 16.0;
      return SizedBox(
        height: 236,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth - peek;
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.hardEdge,
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => SizedBox(width: cardWidth, child: cards[i]),
            );
          },
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < cards.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: cards[i]),
                const SizedBox(width: 12),
                Expanded(child: i + 1 < cards.length ? cards[i + 1] : const SizedBox.shrink()),
              ],
            ),
          ),
      ],
    );
  }
}

class _ShootCard extends StatelessWidget {
  const _ShootCard({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final progress = state.progressOf(task);
    final label = task.status == 'progress' ? 'In progress' : (task.status == 'review' ? 'In review' : 'Queued');
    return GestureDetector(
      onTap: () => state.go('/tasks/${task.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x0BFFFFFF) : Colors.white,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: tok.dark ? const Color(0x14FFFFFF) : tok.line),
          boxShadow: tok.dark ? null : tok.shadow1,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(R.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 150,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (task.image != null) Image.asset(task.image!, fit: BoxFit.cover),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, .3, 1],
                          colors: const [Color(0x0008080B), Color(0x0008080B), Color(0xD908080B)],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        height: 21,
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xA808080B),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: task.status == 'progress' ? tok.accentLine : const Color(0x29FFFFFF)),
                        ),
                        child: Center(
                          child: Text(
                            label.toUpperCase(),
                            style: sans(9.5, weight: 700, em: .1, color: task.status == 'progress' ? const Color(0xFFFF8A63) : Colors.white),
                          ),
                        ),
                      ),
                    ),
                    MetaChip(Seed.durations[task.id] ?? '00:24', bottom: 9, right: 9),
                    if (task.isTree) const PlayDot(small: true),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title, style: sans(14.5, weight: 600, em: -.015, lh: 1.3, color: tok.text)),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Text(progress == null ? '' : '${progress.done}/${progress.total} subtasks', style: sans(11, color: tok.dim)),
                        const Spacer(),
                        Text(task.deadline, style: sans(11, color: tok.dim)),
                      ],
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: 10),
                      ProgressBar(pct: progress.pct.toDouble()),
                    ],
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

/// One thing that needs the person today: what it is, when it is due, and where
/// it stands.
class _NeedRow extends StatelessWidget {
  const _NeedRow({required this.task, required this.onOpen});

  final Task task;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final late = task.deadline.startsWith('Overdue');
    final due = Text(task.deadline, style: sans(11.5, color: late ? const Color(0xFFFF7A5C) : tok.muted));
    final title = Text(
      task.shortTitle,
      maxLines: isDesktop ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: sans(13.5, weight: 600, em: -.01, color: tok.text),
    );
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x0DFFFFFF) : Colors.white,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: tok.dark ? const Color(0x17FFFFFF) : tok.line),
        ),
        // On a phone the title takes the whole row and the deadline and status
        // sit under it: sharing one line cut every title to "Book fair pos...".
        child: isDesktop
            ? Row(
                children: [
                  Container(width: 4, height: 26, decoration: BoxDecoration(color: tok.team(task.team), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 12),
                  Expanded(child: title),
                  const SizedBox(width: 10),
                  due,
                  const SizedBox(width: 10),
                  StatusPill(task.status),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 4, height: 38, decoration: BoxDecoration(color: tok.team(task.team), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        title,
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            due,
                            const SizedBox(width: 10),
                            StatusPill(task.status),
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
