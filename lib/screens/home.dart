import 'package:flutter/material.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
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
    final producing = <Task>[
      ...scope.where((t) => t.isTree && t.status != 'done'),
      ...scope.where((t) => !t.isTree && t.image != null && t.status != 'done'),
    ].take(4).toList();
    final hero = producing.isNotEmpty ? producing.first : (scope.isNotEmpty ? scope.first : null);
    final progress = hero == null ? null : state.progressOf(hero);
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
        if (hero != null) _Hero(hero: hero, progress: progress),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Text(
                '${open.length} open · ${overdue.length} overdue · ${today.length} due today · $doneWeek done',
                style: sans(12.5, em: -.01, color: tok.muted),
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

    final rail = isDesktop
        ? SizedBox(
            width: 330,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Btn(label: 'Ask the assistant', icon: 'sparkle', block: true, onTap: () => state.go('/assistant')),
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
        height: isDesktop ? (tok.dark ? 220 : 240) : (tok.dark ? 200 : 180),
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
                bottom: 22,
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
                    const SizedBox(height: 10),
                    RichText(
                      text: TextSpan(
                        style: display(26, weight: 700, em: -.035, lh: 1.02, color: Colors.white),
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
    final late = task.deadline.startsWith('Overdue');
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x0DFFFFFF) : Colors.white,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: tok.dark ? const Color(0x1AFFFFFF) : tok.line),
        ),
        child: Row(
          children: [
            Container(width: 4, height: 26, decoration: BoxDecoration(color: tok.team(task.team), borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                task.shortTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: sans(13.5, weight: 600, em: -.01, color: tok.text),
              ),
            ),
            const SizedBox(width: 10),
            Text(task.deadline, style: sans(11.5, color: late ? const Color(0xFFFF7A5C) : tok.muted)),
            const SizedBox(width: 10),
            StatusPill(task.status),
          ],
        ),
      ),
    );
  }
}
