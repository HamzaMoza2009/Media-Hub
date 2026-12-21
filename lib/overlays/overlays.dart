import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

/// The modal layer: the create-task sheet, the share sheet and the inbox.
class OverlayHost extends StatelessWidget {
  const OverlayHost({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    if (state.revisionTaskId != null) return const _RevisionSheet();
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
    // The app draws edge to edge with no Scaffold, so nothing shrinks when the
    // keyboard opens: the sheet would sit behind it and the page would read as a
    // black screen. Lift the sheet above the keyboard instead.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: Container(color: tok.overlay),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: (isDesktop ? 26 : 0) + keyboard,
          child: isDesktop
              ? Center(
                  child: SizedBox(width: 452, child: _glass(context, tok, child)),
                )
              : _glass(context, tok, child),
        ),
      ],
    );
  }

  Widget _glass(BuildContext context, Tok tok, Widget child) {
    // Only the part of the screen the keyboard leaves visible counts.
    final height = MediaQuery.sizeOf(context).height - MediaQuery.viewInsetsOf(context).bottom;
    final wide = MediaQuery.of(context).size.width >= 1000;
    const sheetRadius = Radius.circular(22);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height * maxHeightFactor),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: sheetRadius,
          topRight: sheetRadius,
          bottomLeft: wide ? sheetRadius : Radius.zero,
          bottomRight: wide ? sheetRadius : Radius.zero,
        ),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0xE6100F16) : tok.glassSheet,
              border: wide
                  ? Border.all(color: tok.dark ? const Color(0x1FFFFFFF) : const Color(0x1A1A121E))
                  : Border(top: BorderSide(color: tok.dark ? const Color(0x1FFFFFFF) : const Color(0x1A1A121E))),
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

class _RevisionSheet extends StatefulWidget {
  const _RevisionSheet();

  @override
  State<_RevisionSheet> createState() => _RevisionSheetState();
}

class _RevisionSheetState extends State<_RevisionSheet> {
  final TextEditingController _note = TextEditingController();
  bool _missing = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final task = state.task(state.revisionTaskId ?? '');
    final member = task == null
        ? 'the team'
        : state.person(task.memberId.isEmpty ? (task.assignee ?? task.leaderId) : task.memberId).firstName;
    return _SheetFrame(
      onClose: state.closeRevisionNote,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Grab(),
            Text('SEND IT BACK', style: sans(9.5, weight: 700, em: .12, color: tok.dim)),
            const SizedBox(height: 6),
            Text('Revision note', style: display(19, color: tok.text)),
            const SizedBox(height: 6),
            Text(
              task == null ? 'This goes back to the team.' : '${task.title} goes back to $member with your feedback.',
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
                controller: _note,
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
                  child: Btn(label: 'Cancel', block: true, onTap: state.closeRevisionNote),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Btn(
                    label: 'Send revision',
                    kind: BtnKind.primary,
                    block: true,
                    onTap: () {
                      if (_note.text.trim().isEmpty) {
                        setState(() => _missing = true);
                        return;
                      }
                      state.sendRevisionNote(_note.text);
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
