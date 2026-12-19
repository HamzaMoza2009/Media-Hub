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
    int rank(Task t) => t.deadline.startsWith('Overdue') ? 0 : (t.status == 'review' ? 1 : (t.status == 'progress' ? 2 : 3));
    final sorted = List<Task>.of(open)..sort((a, b) => rank(a).compareTo(rank(b)));
    final rows = sorted.take(4).toList();
    final overdue = scope.where((t) => t.deadline.startsWith('Overdue')).toList();
    final today = scope.where((t) => t.deadline == 'Today').toList();
    final doneWeek = scope.where((t) => t.status == 'done').length;
    final producing = <Task>[
      ...scope.where((t) => t.isTree && t.status != 'done'),
      ...scope.where((t) => !t.isTree && t.image != null && t.status != 'done'),
    ].take(4).toList();
    final hero = producing.isNotEmpty ? producing.first : (scope.isNotEmpty ? scope.first : null);
    final rest = producing.skip(1).toList();
    final next = sorted.isNotEmpty ? sorted.first : null;
    final progress = hero == null ? null : state.progressOf(hero);
    final pulse = Seed.activity.where((a) => state.person(a.who).team == user.team).toList();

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
        if (hero != null) _Hero(hero: hero, progress: progress),
        if (hero != null) _Overlap(hero: hero, progress: progress),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Mosaic(
                open: open.length,
                overdue: overdue.length,
                done: doneWeek,
                today: today.length,
                rows: rows,
                next: next,
                lead: user.role == 'lead',
                onOpenTasks: () => state.go('/tasks'),
                onOpenNext: () => state.go(next == null ? '/tasks' : '/tasks/${next.id}'),
                overdueTitle: overdue.isEmpty ? null : overdue.first.shortTitle,
              ),
              SecHead(
                num: '01',
                label: 'In production',
                link: 'All',
                onLink: () => state.go('/tasks'),
              ),
              if (rest.isEmpty)
                const SizedBox.shrink()
              else
                _ShootGrid(tasks: rest),
              SecHead(
                num: '02',
                label: user.role == 'lead' ? 'My team' : 'My tasks',
                link: '${open.length} open',
                onLink: () => state.go('/tasks'),
              ),
              for (final t in rows)
                _TaskRow(task: t, onOpen: () => state.go('/tasks/${t.id}'), onComplete: () => state.toggleComplete(t.id)),
              _ReelSection(onOpenLibrary: () => state.go('/library')),
              if (!isDesktop) _TeamPulse(pulse: pulse, onAsk: () => state.go('/assistant')),
            ],
          ),
        ),
      ],
    );

    final rail = isDesktop
        ? SizedBox(
            width: 330,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _RailDeadlines(rows: rows, onOpen: (t) => state.go('/tasks/${t.id}')),
                _RailActivity(onAsk: () => state.go('/assistant')),
              ],
            ),
          )
        : null;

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
                        rail!,
                      ],
                    ),
                  )
                else
                  main,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.hero, required this.progress});

  final Task hero;
  final Progress? progress;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final bits = hero.shortTitle.split(' ');
    final lastWord = bits.length > 1 ? bits.removeLast() : '';

    return GestureDetector(
      onTap: () => state.go('/tasks/${hero.id}'),
      child: Container(
        // overhaul.css wins over screens.css here: 360 light / 320 dark on
        // desktop, 260 light / 320 dark on phones, and the radius follows the
        // same theme split.
        height: isDesktop ? (tok.dark ? 320 : 360) : (tok.dark ? 320 : 260),
        margin: isDesktop ? const EdgeInsets.only(top: 4) : EdgeInsets.zero,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isDesktop ? (tok.dark ? 34 : 28) : 30),
          boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 70, offset: Offset(0, 30))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isDesktop ? (tok.dark ? 34 : 28) : 30),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hero.image != null) Image.asset(hero.image!, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, .34, .78, 1],
                    colors: const [Color(0x570A060E), Color(0x050A060E), Color(0xB80A060E), Color(0xE60A060E)],
                  ),
                ),
              ),
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _EdChip(
                      label: hero.status == 'progress' ? 'In production' : 'In review',
                      dot: true,
                    ),
                    _EdChip(label: Seed.durations[hero.id] ?? '00:42'),
                  ],
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 56,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        TeamTag(hero.team),
                        if (hero.isTree) ...[
                          const SizedBox(width: 6),
                          const TeamTag('', tree: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    RichText(
                      text: TextSpan(
                        style: display(30, weight: 700, em: -.035, lh: 1.02, color: Colors.white),
                        children: [
                          TextSpan(text: bits.join(' ')),
                          if (lastWord.isNotEmpty)
                            TextSpan(
                              text: ' $lastWord',
                              style: const TextStyle(
                                color: Color(0xB8FFFFFF),
                                fontVariations: [FontVariation('wght', 500)],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(state.person(hero.assignee).firstName, style: sans(13, weight: 600, color: Colors.white)),
                        const SizedBox(width: 8),
                        Text('·', style: sans(13, color: const Color(0xC7FFFFFF))),
                        const SizedBox(width: 8),
                        Text(hero.deadline, style: sans(13, color: const Color(0xC7FFFFFF))),
                        const SizedBox(width: 8),
                        Text('·', style: sans(13, color: const Color(0xC7FFFFFF))),
                        const SizedBox(width: 8),
                        Text(
                          progress == null ? '1 file' : '${progress!.done}/${progress!.total} subtasks',
                          style: sans(13, color: const Color(0xC7FFFFFF)),
                        ),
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

class _EdChip extends StatelessWidget {
  const _EdChip({required this.label, this.dot = false});

  final String label;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: const Color(0x750C0810),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x38FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFFFF3B2F), shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Text(label.toUpperCase(), style: sans(9, weight: 700, em: .13, color: Colors.white)),
        ],
      ),
    );
  }
}

class _Overlap extends StatelessWidget {
  const _Overlap({required this.hero, required this.progress});

  final Task hero;
  final Progress? progress;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0xFF14141A) : tok.surface,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: tok.dark ? const Color(0x1AFFFFFF) : tok.line),
        boxShadow: tok.shadow1,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: sans(13, weight: 550, color: tok.text),
                    children: [
                      TextSpan(
                        text: progress == null
                            ? 'Production in progress'
                            : '${progress!.done}/${progress!.total} subtasks done',
                      ),
                      TextSpan(
                        text: ' · ${hero.shortTitle}',
                        style: sans(13, weight: 450, color: tok.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ProgressBar(pct: (progress?.pct ?? 40).toDouble(), height: 6),
              ],
            ),
          ),
          const SizedBox(width: 14),
          GestureDetector(
            onTap: () => state.go('/tasks'),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: tok.text, borderRadius: BorderRadius.circular(999)),
              child: Row(
                children: [
                  Text('Open', style: sans(11.5, weight: 650, color: tok.bg)),
                  const SizedBox(width: 5),
                  MhIcon('chevR', size: 12, color: tok.bg),
                ],
              ),
            ),
          ),
        ],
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
    final rowHeights = isDesktop ? [104.0, 104.0, 84.0] : [110.0, 110.0, 44.0];
    final cols = isDesktop ? 6 : 4;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final col = (width - gap * (cols - 1)) / cols;
        final totalHeight = rowHeights[0] + rowHeights[1] + rowHeights[2] + gap * 2;
        double x(int c) => c * (col + gap);
        return SizedBox(
          height: totalHeight,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                width: isDesktop ? col * 3 + gap * 2 : col * 2 + gap,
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
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: sans(11, color: const Color(0xE6FFFFFF)),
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
                left: isDesktop ? x(3) : x(2),
                top: 0,
                width: isDesktop ? col * 3 + gap * 2 : col * 2 + gap,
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
                left: x(isDesktop ? 3 : 2),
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
                left: x(isDesktop ? 4 : 3),
                top: rowHeights[0] + gap,
                width: col,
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
              Positioned(
                left: isDesktop ? x(5) : 0,
                top: rowHeights[0] + gap,
                width: isDesktop ? col : width,
                height: isDesktop ? rowHeights[1] : rowHeights[2],
                child: GestureDetector(
                  onTap: onOpenNext,
                  child: _Tile(
                    color: tok.mosaicE,
                    border: tok.mosaicCBorder,
                    foreground: tok.text,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: isDesktop
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('NEXT DEADLINE', style: sans(8.5, weight: 700, em: .13, color: tok.muted)),
                              const SizedBox(height: 6),
                              Text(
                                next == null ? 'Nothing scheduled' : '${next!.shortTitle} · ${next!.deadline}',
                                maxLines: 2,
                                style: sans(10.5, weight: 600, color: tok.text),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Text('Next deadline', style: sans(8.5, weight: 700, em: .13, color: tok.muted)),
                              ),
                              Flexible(
                                flex: 3,
                                child: Text(
                                  next == null ? 'Nothing scheduled' : '${next!.shortTitle} · ${next!.deadline}',
                                  textAlign: TextAlign.right,
                                  style: sans(12, weight: 600, color: tok.text),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              if (isDesktop)
                Positioned(
                  left: 0,
                  top: rowHeights[0] * 2 + gap * 2,
                  width: width,
                  height: rowHeights[2],
                  child: GestureDetector(
                    onTap: onOpenNext,
                    child: _Tile(
                      color: tok.mosaicE,
                      border: tok.mosaicCBorder,
                      foreground: tok.text,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Text('NEXT DEADLINE', style: sans(8.5, weight: 700, em: .13, color: tok.muted)),
                          const Spacer(),
                          Text(
                            next == null ? 'Nothing scheduled' : '${next!.shortTitle} · ${next!.deadline}',
                            style: sans(12, weight: 600, color: tok.text),
                          ),
                        ],
                      ),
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
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final Color foreground;
  final Gradient? gradient;
  final Color? color;
  final Color? border;
  final List<BoxShadow>? shadow;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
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

class _ShootGrid extends StatelessWidget {
  const _ShootGrid({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MhTheme.of(context).isDesktop;
    final cards = [for (final t in tasks) _ShootCard(task: t)];
    if (!isDesktop) {
      return SizedBox(
        height: 236,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) => SizedBox(width: 236, child: cards[i]),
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
                        Text(progress == null ? 'Normal task' : '${progress.done}/${progress.total} subtasks', style: sans(11, color: tok.dim)),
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

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.onOpen, required this.onComplete});

  final Task task;
  final VoidCallback onOpen;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final progress = state.progressOf(task);
    final late = task.deadline.startsWith('Overdue');
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x09FFFFFF) : Colors.white,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: tok.dark ? const Color(0x14FFFFFF) : tok.line),
          boxShadow: tok.dark ? null : tok.shadow1,
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onComplete,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: task.status == 'done' ? tok.ok : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: task.status == 'done' ? tok.ok : const Color(0x33FFFFFF), width: 1.5),
                ),
                child: task.status == 'done'
                    ? const Center(child: MhIcon('check', size: 11, color: Color(0xFF08130C)))
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sans(13.5, weight: 600, em: -.01, color: tok.text),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      TeamTag(task.team),
                      const SizedBox(width: 7),
                      Container(width: 2, height: 2, decoration: BoxDecoration(color: tok.dim, shape: BoxShape.circle)),
                      const SizedBox(width: 7),
                      Text(progress == null ? 'Normal' : '${progress.done} of ${progress.total} subtasks', style: sans(11, color: tok.dim)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(task.deadline, style: sans(11, color: late ? const Color(0xFFFF7A5C) : tok.muted)),
          ],
        ),
      ),
    );
  }
}

class _ReelSection extends StatelessWidget {
  const _ReelSection({required this.onOpenLibrary});

  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    const frames = [
      ['shoot-track', 'Sports day'],
      ['shoot-concert', 'Winter concert'],
      ['shoot-basketball', 'Semifinal'],
      ['shoot-portrait', 'Portraits'],
      ['shoot-bookfair', 'Book fair'],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecHead(num: '03', label: 'Latest from the crew', link: 'Library', onLink: onOpenLibrary),
        FilmStrip(
          children: [
            for (final frame in frames)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: SizedBox(
                    height: 68,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset('assets/img/${frame[0]}.jpg', fit: BoxFit.cover),
                          Positioned(
                            left: 6,
                            bottom: 5,
                            child: Text(
                              frame[1].toUpperCase(),
                              style: sans(8, weight: 700, em: .06, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TeamPulse extends StatelessWidget {
  const _TeamPulse({required this.pulse, required this.onAsk});

  final List<ActivityItem> pulse;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SecHead(num: '04', label: 'Team pulse'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
            borderRadius: BorderRadius.circular(R.card),
            border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
            boxShadow: tok.dark ? null : tok.shadow1,
          ),
          child: Column(
            children: [
              for (final item in pulse.take(3))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Av(state.person(item.who), size: 'sm'),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(state.person(item.who).firstName, style: sans(12, weight: 600, color: tok.text)),
                                const SizedBox(width: 6),
                                Text(item.when, style: sans(10.5, color: tok.dim)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(item.text, style: sans(12.5, lh: 1.45, color: tok.dark ? const Color(0xFFC9C9D3) : tok.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Btn(label: 'Ask the assistant', icon: 'sparkle', block: true, onTap: onAsk),
      ],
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
          Text('Next deadlines',
              style: sans(9.5, weight: 700, em: .14, color: tok.muted).copyWith(height: 1.2)),
          const SizedBox(height: 6),
          for (final t in rows)
            GestureDetector(
              onTap: () => onOpen(t),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(t.shortTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: sans(12.5, weight: 500, color: tok.text)),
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

class _RailActivity extends StatelessWidget {
  const _RailActivity({required this.onAsk});

  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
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
              Text('Crew activity',
                  style: sans(9.5, weight: 700, em: .14, color: tok.muted).copyWith(height: 1.2)),
              const SizedBox(height: 6),
              for (final item in Seed.activity.take(4))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Av(state.person(item.who), size: 'sm'),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(state.person(item.who).firstName, style: sans(12, weight: 600, color: tok.text)),
                            const SizedBox(height: 2),
                            Text(item.text, style: sans(11, lh: 1.35, color: tok.dim)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(item.when, style: sans(10.5, color: tok.dim)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Btn(label: 'Ask the assistant', icon: 'sparkle', block: true, onTap: onAsk),
      ],
    );
  }
}
