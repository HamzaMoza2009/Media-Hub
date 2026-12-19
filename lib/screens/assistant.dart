import 'package:flutter/material.dart';

import '../app.dart';
import '../state/app_state.dart';
import '../state/assistant.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(AppState state) {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    state.ask(q);
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final user = state.user!;
    final ctx = user.role == 'admin' ? 'All teams' : (user.role == 'guest' ? 'Course & application' : state.teamName(user));
    final scopeWord = user.role == 'guest' ? 'course' : (user.role == 'admin' ? 'program' : 'team');
    final hasUserMessage = state.chat.any((m) => m.role == 'user');
    final chatWidth = isDesktop ? 820.0 : MediaQuery.of(context).size.width - 36;

    final header = Padding(
      padding: EdgeInsets.fromLTRB(isDesktop ? 0 : 18, 8, isDesktop ? 0 : 18, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Kicker('Assistant', eyebrow: true),
                const SizedBox(height: 6),
                Text('Ask Media Hub', style: display(28, weight: 700, em: -.02, lh: 1.02, color: tok.text)),
              ],
            ),
          ),
          AccentPill(ctx),
        ],
      ),
    );

    final messages = <Widget>[];
    if (!hasUserMessage) {
      messages.add(
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
            borderRadius: BorderRadius.circular(R.card),
            border: Border.all(color: tok.dark ? const Color(0x13FFFFFF) : tok.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: tok.logoGradient,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Center(child: MhIcon('sparkle', size: 16, color: Colors.white)),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Ask about your $scopeWord's work", style: sans(13, weight: 600, color: tok.text)),
                    const SizedBox(height: 4),
                    Text(
                      'Deadlines, owners, captions, the course. Pick a question below or type your own.',
                      style: sans(12, lh: 1.45, color: tok.dim),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    for (final m in state.chat) {
      if (m.role == 'user') {
        messages.add(
          Align(
            alignment: Alignment.centerRight,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: chatWidth * .78),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                decoration: BoxDecoration(
                  gradient: tok.dark ? null : tok.gHot,
                  color: tok.dark ? tok.accent : null,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                    bottomLeft: Radius.circular(15),
                    bottomRight: Radius.circular(5),
                  ),
                ),
                child: Text(m.html, style: sans(13, lh: 1.5, em: -.005, color: Colors.white)),
              ),
            ),
          ),
        );
      } else {
        messages.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  gradient: tok.grad(145, const [Color(0xFFFF5A2E), Color(0xFFB8330F)]),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: MhIcon('sparkle', size: 13, color: Colors.white)),
              ),
              const SizedBox(width: 9),
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: chatWidth * .86),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                    decoration: BoxDecoration(
                      color: tok.dark ? const Color(0x0EFFFFFF) : Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                        bottomLeft: Radius.circular(5),
                        bottomRight: Radius.circular(15),
                      ),
                      border: Border.all(color: tok.line),
                    ),
                    child: HtmlBubble(m.html),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }

    final dock = Padding(
      padding: EdgeInsets.fromLTRB(isDesktop ? 0 : 18, 10, isDesktop ? 0 : 18, isDesktop ? 20 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final s in suggestions(user))
                GestureDetector(
                  onTap: () => state.ask(s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: tok.dark ? const Color(0x08FFFFFF) : Colors.white,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: tok.line),
                    ),
                    child: Text(s, style: sans(11, lh: 1.25, color: tok.muted)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0xF214141A) : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: tok.dark ? tok.line2 : tok.line),
              boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 34, offset: Offset(0, 14))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _send(state),
                    style: sans(13, color: tok.text),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: user.role == 'guest' ? 'Ask about the course…' : 'Ask about tasks, captions, the course…',
                      hintStyle: sans(13, color: tok.dim),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _send(state),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: tok.accent, borderRadius: BorderRadius.circular(10)),
                    child: const Center(child: MhIcon('send', size: 15, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'Mock assistant · answers are scripted from your $scopeWord data',
            textAlign: TextAlign.center,
            style: sans(10.5, color: tok.dim),
          ),
        ],
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isDesktop ? 820 : double.infinity),
        child: Column(
          children: [
            header,
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < messages.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      messages[i],
                    ],
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
            dock,
          ],
        ),
      ),
    );
  }
}
