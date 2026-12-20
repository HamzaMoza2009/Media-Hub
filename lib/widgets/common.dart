import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../data/models.dart';
import '../data/seed.dart';
import '../theme/tokens.dart';
import 'icons.dart';

// ---------------------------------------------------------------- avatar
class Av extends StatelessWidget {
  const Av(this.person, {super.key, this.size});

  final Person person;
  final String? size;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final colors = Seed.avatars[person.id] ?? const ['#555555', '#222222'];
    double dim = 34;
    double font = 12;
    if (size == 'xs') {
      dim = 22;
      font = 9;
    } else if (size == 'sm') {
      dim = 26;
      font = 10;
    } else if (size == 'lg') {
      dim = 46;
      font = 15;
    }
    return Container(
      width: dim,
      height: dim,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: mhGradient(145, [_parse(colors[0]), _parse(colors[1])]),
        shape: BoxShape.circle,
        border: Border.all(color: tok.dark ? const Color(0x1FFFFFFF) : const Color(0x1A1A121E)),
      ),
      child: Text(
        person.initials,
        style: sans(font, weight: 700, em: .02, color: Colors.white),
      ),
    );
  }
}

Color _parse(String hex) {
  final value = int.parse(hex.replaceFirst('#', ''), radix: 16);
  return Color(0xFF000000 | value);
}

// ---------------------------------------------------------------- pills and tags
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key, this.labelOverride});

  final String status;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    late Color fg;
    late Color bg;
    late Color border;
    late String label;
    switch (status) {
      case 'progress':
        fg = tok.dark ? tok.info : const Color(0xFF1C4ED8);
        bg = tok.dark ? const Color(0x1F5B9CFF) : const Color(0xFFE9F0FF);
        border = tok.dark ? const Color(0x385B9CFF) : Colors.transparent;
        label = 'In progress';
        break;
      case 'review':
        fg = tok.dark ? tok.warn : const Color(0xFF8A5A00);
        bg = tok.dark ? const Color(0x1FFFB020) : const Color(0xFFFFF4E0);
        border = tok.dark ? const Color(0x38FFB020) : Colors.transparent;
        label = 'In review';
        break;
      case 'done':
        fg = tok.dark ? tok.ok : const Color(0xFF0F7A44);
        bg = tok.dark ? const Color(0x1F37D67A) : const Color(0xFFE7F7EE);
        border = tok.dark ? const Color(0x3837D67A) : Colors.transparent;
        label = 'Done';
        break;
      default:
        fg = tok.dark ? const Color(0xFF9A9AA8) : const Color(0xFF5D5563);
        bg = tok.dark ? const Color(0x0EFFFFFF) : const Color(0xFFF1EEF2);
        border = tok.dark ? const Color(0x14FFFFFF) : Colors.transparent;
        label = 'In progress';
    }
    return Container(
      height: 23,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(color: bg, border: Border.all(color: border), borderRadius: BorderRadius.circular(7)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(labelOverride ?? label, style: sans(12, weight: 600, em: .01, color: fg)),
        ],
      ),
    );
  }
}

class TeamTag extends StatelessWidget {
  const TeamTag(this.team, {super.key, this.tree = false, this.label});

  final String team;
  final bool tree;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    late Color fg;
    late Color bg;
    late Color border;
    var text = label ?? Seed.teams[team]?.shortName ?? team;
    if (tree) {
      text = label ?? 'Tree';
      fg = tok.dark ? const Color(0xFFFFD166) : const Color(0xFF8A5A00);
      bg = tok.dark ? const Color(0x17FFD166) : const Color(0xFFFFF4E0);
      border = tok.dark ? const Color(0x33FFD166) : Colors.transparent;
    } else if (team == 'design') {
      fg = tok.dark ? const Color(0xFFFF7FA5) : tok.teamDesign;
      bg = tok.dark ? const Color(0x2EE0336B) : const Color(0x1FE0336B);
      border = Colors.transparent;
    } else if (team == 'photo') {
      fg = tok.dark ? const Color(0xFF4FD6C7) : tok.teamPhoto;
      bg = tok.dark ? const Color(0x330F9B8E) : const Color(0x1F0F9B8E);
      border = Colors.transparent;
    } else if (team == 'edit') {
      fg = tok.dark ? const Color(0xFFB79BFF) : tok.teamEdit;
      bg = tok.dark ? const Color(0x387C4DD6) : const Color(0x1F7C4DD6);
      border = Colors.transparent;
    } else {
      fg = tok.dark ? const Color(0xFF5D5563) : tok.muted;
      bg = tok.dark ? const Color(0x0DFFFFFF) : const Color(0xFFF1EEF2);
      border = tok.dark ? const Color(0x13FFFFFF) : Colors.transparent;
    }
    return Container(
      height: 21,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: bg, border: Border.all(color: border), borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text(text.toUpperCase(), style: sans(12, weight: 600, em: .05, color: fg))],
      ),
    );
  }
}

class OverduePill extends StatelessWidget {
  const OverduePill({super.key});

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      height: 23,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: const Color(0x1FE0342F),
        border: Border.all(color: const Color(0x4DE0342F)),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text('Overdue', style: sans(12, weight: 600, em: .01, color: tok.dark ? const Color(0xFFFF8A72) : const Color(0xFFC0392B)))],
      ),
    );
  }
}

class AccentPill extends StatelessWidget {
  const AccentPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      height: 23,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: tok.dark ? tok.accentSoft : const Color(0xFFFFECE6),
        border: Border.all(color: tok.dark ? tok.accentLine : const Color(0xFFFFD6C8)),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: sans(12, weight: 600, em: .01, color: tok.dark ? const Color(0xFFFF8A63) : const Color(0xFFC2410C))),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- progress
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.pct, this.tone = 'accent', this.height = 5});

  final double pct;
  final String tone;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: height,
        color: const Color(0x14FFFFFF),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: (pct.clamp(0, 100)) / 100,
          child: Container(
            decoration: BoxDecoration(
              gradient: tone == 'ok' ? tok.barOk : (tone == 'info' ? tok.barInfo : tok.barGradient),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- buttons
enum BtnKind { plain, primary, ghost, danger }

class Btn extends StatelessWidget {
  const Btn({
    super.key,
    required this.label,
    this.onTap,
    this.kind = BtnKind.plain,
    this.small = false,
    this.block = false,
    this.icon,
    this.height,
    this.fontSize,
    this.gradient,
  });

  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final bool small;
  final bool block;
  final String? icon;
  final double? height;
  final double? fontSize;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final h = height ?? (small ? 34 : 42);
    final size = fontSize ?? (small ? 12 : 13);
    Color fg = tok.text;
    BoxDecoration deco;
    if (kind == BtnKind.primary) {
      deco = gradient == null
          ? tok.primaryButton()
          : BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(999));
      fg = Colors.white;
    } else if (kind == BtnKind.ghost) {
      deco = BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: tok.line));
      fg = tok.muted;
    } else if (kind == BtnKind.danger) {
      deco = BoxDecoration(
        color: const Color(0x1AFF5A2E),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x4DFF5A2E)),
      );
      fg = const Color(0xFFFF7A5C);
    } else {
      deco = BoxDecoration(
        color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0D1A121E),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tok.line),
      );
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: h,
        width: block ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: small ? 12 : 16),
        decoration: deco,
        child: Row(
          mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              MhIcon(icon!, size: small ? 12 : 14, color: fg),
              const SizedBox(width: 6),
            ],
            Text(label, style: sans(size, weight: 600, color: fg)),
          ],
        ),
      ),
    );
  }
}

class IconBtn extends StatelessWidget {
  const IconBtn({super.key, required this.icon, this.onTap, this.size = 40, this.dot = false});

  final String icon;
  final VoidCallback? onTap;
  final double size;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0x0EFFFFFF) : const Color(0xB3FFFFFF),
              shape: BoxShape.circle,
              border: Border.all(color: tok.dark ? const Color(0x17FFFFFF) : tok.line),
            ),
            child: Center(child: MhIcon(icon, size: size * 0.44, color: tok.dark ? tok.muted : tok.text)),
          ),
          if (dot)
            Positioned(
              top: size * 0.2,
              right: size * 0.22,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: tok.accent,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: tok.bg, spreadRadius: 2)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- text bits
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.color, this.eyebrow = false});

  final String text;
  final Color? color;

  /// The prototype's `.eyebrow` variant, used on the team and profile heads.
  final bool eyebrow;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    if (eyebrow) {
      return Text(text.toUpperCase(), style: sans(9.5, weight: 600, em: .14, color: color ?? tok.muted));
    }
    return Text(text.toUpperCase(), style: sans(10.5, weight: 700, em: .14, color: color ?? tok.muted));
  }
}

class SecHead extends StatelessWidget {
  const SecHead({
    super.key,
    required this.num,
    required this.label,
    this.link,
    this.onLink,
    this.trailing,
  });

  final String num;
  final String label;
  final String? link;
  final VoidCallback? onLink;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 13),
      child: Row(
        children: [
          Text(num, style: display(10.5, weight: 700, em: .14, color: tok.accent)),
          const SizedBox(width: 10),
          Text(label, style: display(15.5, weight: 700, em: -.02, color: tok.text)),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [tok.line2, Colors.transparent]),
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          if (link != null) ...[
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onLink,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(link!, style: sans(11, weight: 600, color: tok.muted)),
                  const SizedBox(width: 3),
                  MhIcon('chevR', size: 12, color: tok.muted),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionHead extends StatelessWidget {
  const SectionHead({super.key, required this.label, this.trailing});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 13),
      child: Row(
        children: [
          Text(label, style: display(12.5, weight: 600, em: .01, color: tok.text)),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

class LinkText extends StatelessWidget {
  const LinkText(this.text, {super.key, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: sans(12.5, color: tok.muted)),
          const SizedBox(width: 4),
          MhIcon('chevR', size: 13, color: tok.muted),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
    this.actionLabel,
    this.onAction,
  });

  final String icon;
  final String title;
  final String desc;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 38, 24, 38),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x04FFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: tok.dark ? const Color(0x21FFFFFF) : tok.line),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: tok.dark ? const Color(0x0DFFFFFF) : const Color(0x0A1A121E),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(child: MhIcon(icon, size: 22, color: tok.muted)),
          ),
          const SizedBox(height: 14),
          Text(title, style: sans(14.5, weight: 600, em: -.01, color: tok.text)),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 250),
            child: Text(desc, textAlign: TextAlign.center, style: sans(12.5, lh: 1.5, color: tok.dim)),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            Btn(label: actionLabel!, small: true, onTap: onAction),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- media bits
class ViewfinderCorners extends StatelessWidget {
  const ViewfinderCorners({super.key, this.inset = 10, this.size = 15, this.color = const Color(0x73FFFFFF), this.topOnly = false});

  final double inset;
  final double size;
  final Color color;
  final bool topOnly;

  @override
  Widget build(BuildContext context) {
    Widget corner({required bool left, required bool top}) {
      const side = BorderSide(color: Color(0x73FFFFFF));
      return Positioned(
        left: left ? inset : null,
        right: left ? null : inset,
        top: top ? inset : null,
        bottom: top ? null : inset,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            border: Border(
              top: top ? side : BorderSide.none,
              bottom: top ? BorderSide.none : side,
              left: left ? side : BorderSide.none,
              right: left ? BorderSide.none : side,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
    }

    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            corner(left: true, top: true),
            corner(left: false, top: true),
            if (!topOnly) corner(left: true, top: false),
            if (!topOnly) corner(left: false, top: false),
          ],
        ),
      ),
    );
  }
}

class MetaChip extends StatelessWidget {
  const MetaChip(this.text, {super.key, this.top, this.right, this.bottom, this.left, this.color});

  final String text;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: Container(
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 7),
        decoration: BoxDecoration(
          color: const Color(0x9E08080B),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0x29FFFFFF)),
        ),
        child: Center(
          child: Text(
            text.toUpperCase(),
            style: sans(9, weight: 700, em: .09, color: color ?? const Color(0xFFE9E9EE)),
          ),
        ),
      ),
    );
  }
}

class PlayDot extends StatelessWidget {
  const PlayDot({super.key, this.small = false});

  final bool small;

  @override
  Widget build(BuildContext context) {
    final dim = small ? 30.0 : 46.0;
    return Center(
      child: Container(
        width: dim,
        height: dim,
        decoration: BoxDecoration(
          color: const Color(0x7508080B),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x57FFFFFF)),
        ),
        child: Padding(
          padding: EdgeInsets.only(left: small ? 1 : 2),
          child: Center(child: MhIcon('play', size: small ? 11 : 15, color: Colors.white)),
        ),
      ),
    );
  }
}

/// The film strip with its sprocket holes, as the stylesheets draw it.
class FilmStrip extends StatelessWidget {
  const FilmStrip({super.key, required this.children, this.height});

  final List<Widget> children;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x07FFFFFF) : const Color(0x0A1A121E),
        border: Border(top: BorderSide(color: tok.line), bottom: BorderSide(color: tok.line)),
      ),
      child: Stack(
        children: [
          Positioned(top: -10, left: 0, right: 0, height: 7, child: CustomPaint(painter: _SprocketPainter(tok.dark))),
          Positioned(bottom: -10, left: 0, right: 0, height: 7, child: CustomPaint(painter: _SprocketPainter(tok.dark))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(children: children),
          ),
        ],
      ),
    );
  }
}

class _SprocketPainter extends CustomPainter {
  _SprocketPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dark ? const Color(0x6BFFFFFF) : const Color(0x401A121E);
    const spacing = 10.0;
    var x = spacing / 2;
    while (x < size.width) {
      canvas.drawCircle(Offset(x, size.height / 2), 1.1, paint);
      x += spacing;
    }
  }

  @override
  bool shouldRepaint(covariant _SprocketPainter oldDelegate) => oldDelegate.dark != dark;
}

// ---------------------------------------------------------------- glass
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    required this.color,
    required this.border,
    required this.radius,
    this.blur = 26,
    this.padding,
    this.shadow,
  });

  final Widget child;
  final Color color;
  final Color border;
  final double radius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur / 2, sigmaY: blur / 2),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: border),
            boxShadow: shadow,
          ),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- assistant markup
/// Renders the small HTML subset the scripted replies use: paragraphs, `<b>`,
/// `<br>`, `<ul><li>` and the `<div class="src">` source line.
class HtmlBubble extends StatelessWidget {
  const HtmlBubble(this.html, {super.key});

  final String html;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    final base = sans(13, lh: 1.5, em: -.005, color: tok.dark ? const Color(0xFFF4F4F6) : tok.text);
    final bold = base.copyWith(fontWeight: FontWeight.w600, fontVariations: const [FontVariation('wght', 600)], color: tok.dark ? Colors.white : tok.text);

    var body = html;
    String? source;
    final srcMatch = RegExp(r'<div class="src">([\s\S]*?)</div>').firstMatch(body);
    if (srcMatch != null) {
      source = srcMatch.group(1);
      body = body.replaceRange(srcMatch.start, srcMatch.end, '');
    }

    final blocks = <Widget>[];
    final listMatch = RegExp(r'<ul>([\s\S]*?)</ul>').firstMatch(body);
    String intro = body;
    if (listMatch != null) {
      intro = body.substring(0, listMatch.start);
      final items = RegExp(r'<li>([\s\S]*?)</li>').allMatches(listMatch.group(1)!).map((m) => m.group(1)!).toList();
      _addParagraph(blocks, intro, base, bold, tok);
      if (items.isNotEmpty) {
        blocks.add(Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6, right: 7),
                        child: Container(width: 4, height: 4, decoration: BoxDecoration(color: tok.accent, shape: BoxShape.circle)),
                      ),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: base.copyWith(color: tok.dark ? const Color(0xFFCFCFD9) : tok.muted),
                            children: _spans(item, base, bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ));
      }
      final rest = body.substring(listMatch.end);
      if (rest.trim().isNotEmpty) _addParagraph(blocks, rest, base, bold, tok);
    } else {
      _addParagraph(blocks, body, base, bold, tok);
    }

    if (source != null) {
      blocks.add(Container(
        margin: const EdgeInsets.only(top: 9),
        padding: const EdgeInsets.only(top: 8),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: tok.dark ? const Color(0x17FFFFFF) : tok.line))),
        child: Row(
          children: [
            MhIcon('tasks', size: 11, color: tok.dim),
            const SizedBox(width: 5),
            Expanded(child: Text(source.trim(), style: sans(10.5, color: tok.dim))),
          ],
        ),
      ));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: blocks);
  }

  void _addParagraph(List<Widget> blocks, String text, TextStyle base, TextStyle bold, Tok tok) {
    final clean = text.replaceAll(RegExp(r'^\s+|\s+$'), '');
    if (clean.isEmpty) return;
    blocks.add(RichText(text: TextSpan(style: base, children: _spans(clean, base, bold))));
  }

  List<InlineSpan> _spans(String text, TextStyle base, TextStyle bold) {
    final spans = <InlineSpan>[];
    final pieces = text.split('<br>');
    for (var i = 0; i < pieces.length; i++) {
      if (i > 0) spans.add(const TextSpan(text: '\n'));
      final parts = pieces[i].split(RegExp(r'</?b>'));
      for (var j = 0; j < parts.length; j++) {
        if (parts[j].isEmpty) continue;
        spans.add(TextSpan(text: parts[j], style: j.isOdd ? bold : base));
      }
    }
    return spans;
  }
}

/// Pulls its child up by [dy] pixels while reporting a height reduced by the
/// same amount, the way a negative CSS margin does. Flutter's Container rejects
/// negative margins, so the overlap the prototype draws on the task cover needs
/// this instead.
class OverlapUp extends SingleChildRenderObjectWidget {
  const OverlapUp({super.key, required this.dy, required Widget super.child});

  final double dy;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderOverlapUp(dy);

  @override
  void updateRenderObject(BuildContext context, RenderOverlapUp renderObject) {
    renderObject.dy = dy;
  }
}

class RenderOverlapUp extends RenderShiftedBox {
  RenderOverlapUp(this._dy) : super(null);

  double _dy;

  set dy(double value) {
    if (value == _dy) return;
    _dy = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    final h = child.size.height - _dy;
    size = constraints.constrain(Size(child.size.width, h < 0 ? 0 : h));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    context.paintChild(child, offset.translate(0, -_dy));
  }
}
