import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app.dart';
import '../data/seed.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

/// The modal layer: the create-task sheet, the share sheet and the inbox.
class OverlayHost extends StatelessWidget {
  const OverlayHost({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    if (state.compose != null) return const _ComposeSheet();
    if (state.share != null) return const _ShareSheet();
    if (state.notifOpen) return const _NotifSheet();
    return const SizedBox.shrink();
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.child, required this.onClose, this.maxHeightFactor = .94});

  final Widget child;
  final VoidCallback onClose;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: Container(color: tok.overlay),
          ),
        ),
        Positioned(
          left: isDesktop ? null : 0,
          right: isDesktop ? null : 0,
          bottom: isDesktop ? 26 : 0,
          width: isDesktop ? 452 : null,
          child: isDesktop
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 452),
                    child: _glass(context, tok, child),
                  ),
                )
              : _glass(context, tok, child),
        ),
      ],
    );
  }

  Widget _glass(BuildContext context, Tok tok, Widget child) {
    final height = MediaQuery.of(context).size.height;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height * maxHeightFactor),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(R.screen),
          topRight: const Radius.circular(R.screen),
          bottomLeft: Radius.circular(MediaQuery.of(context).size.width >= 1000 ? R.screen : 0),
          bottomRight: Radius.circular(MediaQuery.of(context).size.width >= 1000 ? R.screen : 0),
        ),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0xE6100F16) : tok.glassSheet,
              border: Border(top: BorderSide(color: tok.dark ? const Color(0x1FFFFFFF) : const Color(0x1A1A121E))),
              boxShadow: const [BoxShadow(color: Color(0xA6000000), blurRadius: 60, offset: Offset(0, -24))],
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 18),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _Grab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38,
        height: 4,
        margin: const EdgeInsets.only(top: 10, bottom: 14),
        decoration: BoxDecoration(color: const Color(0x38FFFFFF), borderRadius: BorderRadius.circular(99)),
      ),
    );
  }
}

class _SheetHead extends StatelessWidget {
  const _SheetHead({required this.eyebrow, required this.title, required this.onClose});

  final String eyebrow;
  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker(eyebrow),
                const SizedBox(height: 4),
                Text(title, style: display(19, weight: 700, em: -.02, lh: 1.15, color: tok.text)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconBtn(icon: 'x', onTap: onClose),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ create task
class _ComposeSheet extends StatefulWidget {
  const _ComposeSheet();

  @override
  State<_ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends State<_ComposeSheet> {
  TextEditingController? _title;
  TextEditingController? _desc;
  TextEditingController? _due;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_title != null) return;
    final draft = AppStateScope.of(context).compose;
    _title = TextEditingController(text: draft?.title ?? '');
    _desc = TextEditingController(text: draft?.desc ?? '');
    _due = TextEditingController(text: draft?.due ?? '');
  }

  @override
  void dispose() {
    _title?.dispose();
    _desc?.dispose();
    _due?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final draft = state.compose;
    if (draft == null) return const SizedBox.shrink();

    Widget label(String text, {String? hint}) => Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 16),
          child: Row(
            children: [
              Text(text.toUpperCase(), style: sans(10, weight: 600, em: .11, color: tok.dim)),
              if (hint != null) ...[
                const SizedBox(width: 6),
                Text(hint, style: sans(10, color: tok.dim)),
              ],
            ],
          ),
        );

    Widget field(Widget child) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: tok.dark ? const Color(0x09FFFFFF) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tok.line),
          ),
          child: child,
        );

    Widget hintRow(String icon, String text) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MhIcon(icon, size: 12, color: tok.accent),
              const SizedBox(width: 7),
              Expanded(child: Text(text, style: sans(13, lh: 1.45, color: tok.muted))),
            ],
          ),
        );

    Widget typeCard(String key, String icon, String title, String desc) {
      final on = draft.type == key;
      return Expanded(
        child: GestureDetector(
          onTap: () {
            draft.type = key;
            state.notify();
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: on
                  ? (tok.dark ? tok.accentSoft : const Color(0xFFFFECE6))
                  : (tok.dark ? const Color(0x07FFFFFF) : Colors.white),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: on ? tok.accent : tok.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MhIcon(icon, size: 16, color: on ? tok.accent : tok.muted),
                const SizedBox(height: 8),
                Text(title, style: sans(12.5, weight: 600, color: tok.text)),
                const SizedBox(height: 4),
                Text(desc, style: sans(11, lh: 1.35, color: tok.dim)),
              ],
            ),
          ),
        ),
      );
    }

    return _SheetFrame(
      onClose: state.closeCompose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Grab(),
          _SheetHead(eyebrow: 'New', title: 'Create task', onClose: state.closeCompose),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label('Title'),
                field(
                  TextField(
                    controller: _title,
                    onChanged: (v) {
                      draft.title = v;
                      state.notify();
                    },
                    style: sans(13, color: tok.text),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'e.g. Courtside set, second half',
                      hintStyle: sans(13, color: tok.dim),
                    ),
                  ),
                ),
                label('Description'),
                field(
                  TextField(
                    controller: _desc,
                    onChanged: (v) => draft.desc = v,
                    maxLines: 3,
                    style: sans(13, lh: 1.5, color: tok.text),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'What needs to be done — add links, sizes or notes for the owner',
                      hintStyle: sans(13, lh: 1.5, color: tok.dim),
                    ),
                  ),
                ),
                label('Task type'),
                Row(
                  children: [
                    typeCard('normal', 'file', 'Normal task', 'One clear job with one status.'),
                    const SizedBox(width: 9),
                    typeCard('tree', 'tasks', 'Tree task', 'A big job that splits into subtasks with a progress bar.'),
                  ],
                ),
                hintRow(
                  draft.type == 'tree' ? 'tasks' : 'file',
                  draft.type == 'tree'
                      ? 'This task gets a progress bar and holds subtasks. Add the first one after it is created.'
                      : 'One owner, one status. Best for a single deliverable.',
                ),
                label('Team'),
                Row(
                  children: [
                    for (final key in ['design', 'photo', 'edit']) ...[
                      if (key != 'design') const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            draft.team = key;
                            state.notify();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: draft.team == key
                                  ? (tok.dark ? const Color(0x17FFFFFF) : const Color(0x0F1A121E))
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: draft.team == key ? tok.line2 : tok.line),
                            ),
                            child: Center(
                              child: Text(
                                Seed.teams[key]!.name,
                                style: sans(11.5, weight: 600, color: draft.team == key ? tok.text : tok.muted),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                hintRow('users', 'This task starts unowned. It lands in the open pool and anyone on the team can claim it.'),
                label('Due date', hint: 'optional'),
                field(
                  TextField(
                    controller: _due,
                    onChanged: (v) => draft.due = v,
                    style: sans(13, color: tok.text),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'YYYY-MM-DD',
                      hintStyle: sans(13, color: tok.dim),
                    ),
                  ),
                ),
                hintRow('clock', 'Leave it empty if the task has no deadline.'),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: Btn(label: 'Cancel', block: true, onTap: state.closeCompose)),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Btn(
                        label: 'Create task',
                        block: true,
                        kind: BtnKind.primary,
                        onTap: draft.title.trim().isEmpty ? null : state.createTask,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ share
class _ShareSheet extends StatefulWidget {
  const _ShareSheet();

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  TextEditingController? _captionController;
  bool _copied = false;

  TextEditingController get _caption => _captionController!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _captionController ??= TextEditingController(text: AppStateScope.of(context).share?.caption ?? '');
  }

  @override
  void dispose() {
    _captionController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final share = state.share;
    if (share == null) return const SizedBox.shrink();

    return _SheetFrame(
      onClose: state.closeCompose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Grab(),
          _SheetHead(eyebrow: 'Share to social', title: share.title, onClose: state.closeShare),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 14),
                SizedBox(
                  height: 168,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(share.img, fit: BoxFit.cover),
                        const ViewfinderCorners(inset: 10, size: 15),
                        if (share.isVideo) const PlayDot(small: true),
                        MetaChip(share.res, top: 9, left: 9),
                        if (share.dur.isNotEmpty) MetaChip(share.dur, bottom: 9, right: 9),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Text('CAPTION', style: sans(10, weight: 600, em: .11, color: tok.dim)),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tok.dark ? const Color(0x09FFFFFF) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tok.line),
                  ),
                  child: TextField(
                    controller: _caption,
                    maxLines: 4,
                    onChanged: (v) {
                      share.caption = v;
                      setState(() {});
                    },
                    style: sans(12.5, lh: 1.5, color: tok.text),
                    decoration: const InputDecoration(isDense: true, border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('${_caption.text.length} characters', style: sans(10.5, color: tok.dim)),
                    const Spacer(),
                    Btn(
                      label: _copied ? 'Copied' : 'Copy caption',
                      icon: _copied ? 'check' : 'copy',
                      small: true,
                      onTap: () {
                        setState(() => _copied = true);
                        state.toast('Caption copied');
                      },
                    ),
                  ],
                ),
                if (share.sent != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0x1A37D67A),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: const Color(0x4237D67A)),
                    ),
                    child: Row(
                      children: [
                        MhIcon('checkCircle', size: 14, color: tok.ok),
                        const SizedBox(width: 8),
                        Text('Shared to ${share.sent}', style: sans(12, weight: 600, color: tok.ok)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Btn(
                        label: 'Share sheet',
                        icon: 'share',
                        kind: BtnKind.primary,
                        block: true,
                        onTap: () => state.toast('Share sheet opens on a phone — caption copied'),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      flex: 5,
                      child: Btn(label: 'Download', icon: 'download', block: true, onTap: () => state.toast('Image downloaded')),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final app in [
                      ['Instagram', 'instagram'],
                      ['Facebook', 'facebook'],
                      ['TikTok', 'tiktok'],
                      ['X', 'xsocial'],
                    ]) ...[
                      if (app[0] != 'Instagram') const SizedBox(width: 9),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => state.shareTo(app[0]),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
                            decoration: BoxDecoration(
                              color: tok.dark ? const Color(0x08FFFFFF) : Colors.white,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(color: tok.line),
                            ),
                            child: Column(
                              children: [
                                MhIcon(app[1], size: 19, color: tok.muted),
                                const SizedBox(height: 7),
                                Text(app[0], style: sans(9.5, weight: 600, color: tok.muted)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Prototype · copy and download are real, the platform shortcuts are simulated.',
                  textAlign: TextAlign.center,
                  style: sans(10, color: tok.dim),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ inbox
class _NotifSheet extends StatelessWidget {
  const _NotifSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final list = state.notifications();
    return _SheetFrame(
      onClose: state.closeNotifications,
      maxHeightFactor: .82,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Grab(),
          _SheetHead(eyebrow: 'Inbox', title: 'Notifications', onClose: state.closeNotifications),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (list.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (var i = 0; i < list.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        border: i == list.length - 1 ? null : Border(bottom: BorderSide(color: tok.line)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: list[i].unread
                                  ? tok.accentSoft
                                  : (tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0A1A121E)),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: MhIcon(
                                list[i].icon,
                                size: 15,
                                color: list[i].unread ? const Color(0xFFFF8A63) : tok.muted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(list[i].title, style: sans(12.5, lh: 1.4, color: tok.text)),
                                const SizedBox(height: 3),
                                Text(list[i].meta, style: sans(10.5, color: tok.dim)),
                              ],
                            ),
                          ),
                          if (list[i].unread)
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(top: 6),
                              decoration: BoxDecoration(color: tok.accent, shape: BoxShape.circle),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  Btn(label: 'Mark all as read', block: true, onTap: state.markNotificationsRead),
                ] else ...[
                  const SizedBox(height: 14),
                  Column(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0A1A121E),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(child: MhIcon('bell', size: 22, color: tok.muted)),
                      ),
                      const SizedBox(height: 14),
                      Text("You're all caught up", style: sans(14.5, weight: 600, em: -.01, color: tok.text)),
                      const SizedBox(height: 6),
                      Text(
                        'New comments, assignments and deadlines land here.',
                        textAlign: TextAlign.center,
                        style: sans(12.5, lh: 1.5, color: tok.dim),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
