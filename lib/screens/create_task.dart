import 'package:flutter/material.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../shell/shell.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

/// The full create-task page. A task is always created unowned and lands in
/// the open pool, so the routing summary below the form says exactly that.
class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  late TextEditingController _title;
  late TextEditingController _desc;
  ComposeDraft? _draft;
  final List<TextEditingController> _subtasks = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    final draft = state.compose ?? (state.compose = ComposeDraft());
    if (!identical(draft, _draft)) {
      _draft = draft;
      _title = TextEditingController(text: draft.title);
      _desc = TextEditingController(text: draft.desc);
      for (final c in _subtasks) {
        c.dispose();
      }
      _subtasks
        ..clear()
        ..addAll(draft.subtasks.map((t) => TextEditingController(text: t)));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    for (final c in _subtasks) {
      c.dispose();
    }
    super.dispose();
  }

  void _addSubtask() {
    setState(() => _subtasks.add(TextEditingController()));
  }

  void _removeSubtask(int i) {
    setState(() => _subtasks.removeAt(i).dispose());
    _syncSubtasks();
  }

  void _syncSubtasks() {
    _draft?.subtasks = [for (final c in _subtasks) c.text];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final draft = _draft!;
    final user = state.user!;
    final canPickTeam = user.role == 'admin';
    final teamName = Seed.teams[draft.team]?.name ?? 'team';

    return ScreenFrame(
      headPad: true,
      slivers: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Kicker(canPickTeam ? 'Create & assign' : 'Create for your team'),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                style: display(34, weight: 700, em: -.035, lh: 1.02, color: tok.text),
                children: [
                  const TextSpan(text: 'New task'),
                  TextSpan(text: '.', style: TextStyle(color: tok.accent)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              canPickTeam
                  ? 'Normal or Tree, a priority and a deadline. It goes to the open pool for the department you pick.'
                  : 'Normal or Tree, a priority and a deadline. It goes to your team\u2019s open pool.',
              style: sans(12.5, lh: 1.5, color: tok.muted),
            ),
            const SizedBox(height: 18),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _label(tok, 'Task title'),
                  _field(
                    tok,
                    TextField(
                      controller: _title,
                      onChanged: (v) => draft.title = v,
                      style: sans(13.5, color: tok.text),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'e.g. Awards night — stage and lighting test',
                        hintStyle: sans(13.5, color: tok.dim),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label(tok, 'Description / instructions'),
                  _field(
                    tok,
                    TextField(
                      controller: _desc,
                      onChanged: (v) => draft.desc = v,
                      maxLines: isDesktop ? 4 : 3,
                      style: sans(13, lh: 1.55, color: tok.text),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'What needs doing, sizes, locations, and what counts as finished',
                        hintStyle: sans(13, lh: 1.55, color: tok.dim),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _label(tok, 'Task type'),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _TypeCard(
                          selected: draft.type == 'normal',
                          icon: 'file',
                          title: 'Normal task',
                          desc: 'One job with one owner and one status.',
                          onTap: () => setState(() => draft.type = 'normal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TypeCard(
                          selected: draft.type == 'tree',
                          icon: 'tasks',
                          title: 'Tree task',
                          desc: 'A big job that splits into subtasks across teams.',
                          onTap: () => setState(() => draft.type = 'tree'),
                        ),
                      ),
                    ],
                  ),
                  if (draft.type == 'tree') ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _label(tok, 'Subtasks'),
                        const Spacer(),
                        GestureDetector(
                          onTap: _addSubtask,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: tok.dark
                                  ? const Color(0x0DFFFFFF)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: tok.accent.withValues(alpha: .45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MhIcon('plus', size: 12, color: tok.accent),
                                const SizedBox(width: 5),
                                Text(
                                  'Add subtask',
                                  style: sans(
                                    11.5,
                                    weight: 600,
                                    color: tok.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_subtasks.isEmpty)
                      Text(
                        'This task gets a progress bar and holds subtasks. Add the first one here.',
                        style: sans(11.5, lh: 1.45, color: tok.dim),
                      )
                    else
                      for (var i = 0; i < _subtasks.length; i++) ...[
                        Row(
                          children: [
                            Expanded(
                              child: _field(
                                tok,
                                TextField(
                                  controller: _subtasks[i],
                                  onChanged: (_) => _syncSubtasks(),
                                  style: sans(13, color: tok.text),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    hintText: 'Subtask title',
                                    hintStyle: sans(13, color: tok.dim),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => _removeSubtask(i),
                              child: Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: tok.dark
                                      ? const Color(0x08FFFFFF)
                                      : const Color(0x061A121E),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: tok.line),
                                ),
                                child: MhIcon('x', size: 13, color: tok.muted),
                              ),
                            ),
                          ],
                        ),
                        if (i != _subtasks.length - 1)
                          const SizedBox(height: 8),
                      ],
                  ],
                  const SizedBox(height: 18),
                  _label(tok, 'Priority'),
                  Row(
                    children: [
                      for (final p in ['high', 'medium', 'low']) ...[
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => draft.priority = p),
                            child: Container(
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: draft.priority == p
                                    ? (tok.dark ? const Color(0x1FFFFFFF) : Colors.white)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: draft.priority == p ? tok.accent.withValues(alpha: .55) : tok.line,
                                ),
                              ),
                              child: Text(
                                p[0].toUpperCase() + p.substring(1),
                                style: sans(12.5, weight: 600, color: draft.priority == p ? tok.text : tok.muted),
                              ),
                            ),
                          ),
                        ),
                        if (p != 'low') const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  _label(tok, 'Deadline'),
                  GestureDetector(
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.tryParse('${draft.due}T12:00:00') ?? now,
                        firstDate: DateTime(now.year, now.month, now.day),
                        lastDate: DateTime(now.year + 2),
                      );
                      if (picked == null) return;
                      final iso =
                          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                      setState(() => draft.due = iso);
                    },
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      decoration: BoxDecoration(
                        color: tok.dark ? const Color(0x08FFFFFF) : const Color(0x061A121E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: tok.line),
                      ),
                      child: Row(
                        children: [
                          MhIcon('clock', size: 15, color: tok.muted),
                          const SizedBox(width: 9),
                          Text(
                            draft.due.isEmpty ? 'No deadline' : AppState.fmtDue(draft.due),
                            style: sans(12.5, color: draft.due.isEmpty ? tok.dim : tok.text),
                          ),
                          const Spacer(),
                          Text('Pick a date', style: sans(11, color: tok.dim)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _label(tok, 'Brief attachments (optional)'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in Seed.library.take(6))
                        _FileChip(
                          name: a.name,
                          size: a.size,
                          on: draft.files.any((f) => f.name == a.name),
                          onTap: () {
                            setState(() {
                              if (draft.files.any((f) => f.name == a.name)) {
                                draft.files = draft.files.where((f) => f.name != a.name).toList();
                              } else {
                                draft.files = [
                                  ...draft.files,
                                  Attachment(
                                    name: a.name,
                                    type: a.type == 'img' ? 'img' : 'file',
                                    src: a.type == 'img' ? a.img : null,
                                    size: a.size,
                                  ),
                                ];
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _label(tok, canPickTeam ? 'Department' : 'Your department'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in ['design', 'photo', 'edit'])
                        if (canPickTeam || k == user.team)
                          GestureDetector(
                            onTap: canPickTeam ? () => setState(() => draft.team = k) : null,
                            child: Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: draft.team == k
                                    ? (tok.dark ? tok.text : const Color(0xFF17131A))
                                    : (tok.dark ? Colors.transparent : Colors.white),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: draft.team == k ? (tok.dark ? tok.text : const Color(0xFF17131A)) : tok.line,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(color: tok.team(k), shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    Seed.teams[k]!.name,
                                    style: sans(12, weight: 600, color: draft.team == k ? tok.bg : tok.muted),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0AFF5A2E),
                borderRadius: BorderRadius.circular(R.card),
                border: Border.all(color: tok.accent.withValues(alpha: .3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MhIcon('users', size: 16, color: tok.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Goes to the $teamName open pool, unowned',
                          style: sans(12.5, weight: 600, color: tok.text),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Anyone on $teamName can claim it. It is not assigned to a leader or a member until someone picks it up.',
                          style: sans(11.5, lh: 1.5, color: tok.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (isDesktop)
              Row(
                children: [
                  SizedBox(width: 150, child: Btn(label: 'Cancel', block: true, onTap: state.closeCompose)),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 240,
                    child: Btn(
                      label: 'Create task',
                      icon: 'plus',
                      block: true,
                      kind: BtnKind.primary,
                      onTap: () {
                        if (draft.title.trim().isEmpty) {
                          state.toast('Give the task a title first');
                          return;
                        }
                        state.createTask();
                      },
                    ),
                  ),
                ],
              )
            else ...[
              Btn(
                label: 'Create task',
                icon: 'plus',
                block: true,
                kind: BtnKind.primary,
                onTap: () {
                  if (draft.title.trim().isEmpty) {
                    state.toast('Give the task a title first');
                    return;
                  }
                  state.createTask();
                },
              ),
              const SizedBox(height: 9),
              Btn(label: 'Cancel', block: true, onTap: state.closeCompose),
            ],
          ],
        ),
      ],
    );
  }

  Widget _label(Tok tok, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(text.toUpperCase(), style: sans(10.5, weight: 700, em: .1, color: tok.dim)),
      );

  Widget _field(Tok tok, Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x08FFFFFF) : const Color(0x061A121E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tok.line),
        ),
        child: child,
      );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: tok.dark ? const Color(0x14FFFFFF) : tok.line),
        boxShadow: tok.dark ? null : tok.shadow1,
      ),
      child: child,
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  final bool selected;
  final String icon;
  final String title;
  final String desc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? tok.accent.withValues(alpha: tok.dark ? .16 : .06)
              : (tok.dark ? const Color(0x0EFFFFFF) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? tok.accent.withValues(alpha: .6) : tok.line2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tok.accent.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: MhIcon(icon, size: 14, color: tok.accent),
                ),
                const Spacer(),
                Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? tok.accent : Colors.transparent,
                    border: Border.all(color: selected ? tok.accent : tok.line2),
                  ),
                  child: selected ? const Center(child: MhIcon('check', size: 9, color: Colors.white)) : null,
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(title, style: sans(12.5, weight: 650, color: tok.text)),
            const SizedBox(height: 3),
            Text(desc, style: sans(11, lh: 1.4, color: tok.muted)),
          ],
        ),
      ),
    );
  }
}

class _FileChip extends StatelessWidget {
  const _FileChip({required this.name, required this.size, required this.on, required this.onTap});

  final String name;
  final String size;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: on ? tok.accent.withValues(alpha: .12) : (tok.dark ? const Color(0x08FFFFFF) : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: on ? tok.accent.withValues(alpha: .5) : tok.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MhIcon(on ? 'check' : 'file', size: 13, color: on ? tok.accent : tok.muted),
            const SizedBox(width: 7),
            Text(name, style: sans(11.5, weight: 500, color: tok.text)),
            const SizedBox(width: 6),
            Text(size, style: sans(10, color: tok.dim)),
          ],
        ),
      ),
    );
  }
}
