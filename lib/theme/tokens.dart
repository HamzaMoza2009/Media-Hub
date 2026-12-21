import 'package:flutter/widgets.dart';

/// Type families. Both are the prototype's own variable fonts, converted from
/// the woff2 files the page loads; the weight axis is set per style.
const String kSans = 'Inter';
const String kDisplay = 'SpaceGrotesk';

TextStyle _style(
  String family,
  double size, {
  required double weight,
  double? em,
  double? lh,
  Color? color,
  TextDecoration? decoration,
  Color? decorationColor,
  FontStyle? style,
}) {
  return TextStyle(
    fontFamily: family,
    fontSize: size,
    height: lh,
    letterSpacing: em == null ? null : em * size,
    color: color,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontVariations: [FontVariation('wght', weight)],
    decoration: decoration,
    decorationColor: decorationColor,
    fontStyle: style,
  );
}

/// Inter at a CSS size and weight, with CSS `letter-spacing` in em and
/// `line-height` as a multiplier.
TextStyle sans(
  double size, {
  double weight = 400,
  double? em,
  double? lh,
  Color? color,
  TextDecoration? decoration,
  Color? decorationColor,
}) =>
    _style(kSans, size,
        weight: weight, em: em, lh: lh, color: color, decoration: decoration, decorationColor: decorationColor);

/// Space Grotesk, the display face.
TextStyle display(
  double size, {
  double weight = 700,
  double? em,
  double? lh,
  Color? color,
}) =>
    _style(kDisplay, size, weight: weight, em: em, lh: lh, color: color);

/// A CSS angle in degrees to a Flutter gradient axis, so the gradients keep the
/// direction the stylesheets give them.
Alignment _axis(double degrees, {bool end = false}) {
  final radians = degrees * 3.1415926535897932 / 180;
  final x = _sin(radians);
  final y = -_cos(radians);
  return Alignment(end ? x : -x, end ? y : -y);
}

double _sin(double x) {
  // Taylor series is enough for 0..2pi to six places; keeps the import list to
  // widgets only.
  var term = x;
  var sum = x;
  for (var i = 1; i < 8; i++) {
    term *= -x * x / ((2 * i) * (2 * i + 1));
    sum += term;
  }
  return sum;
}

double _cos(double x) => _sin(x + 1.5707963267948966);

LinearGradient mhGradient(double degrees, List<Color> colors, [List<double>? stops]) => LinearGradient(
      begin: _axis(degrees),
      end: _axis(degrees, end: true),
      colors: colors,
      stops: stops,
    );

Color rgba(int r, int g, int b, double a) => Color.fromRGBO(r, g, b, a);

/// Every colour, radius, shadow and gradient the stylesheets define.
class Tok {
  const Tok({
    required this.dark,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.line,
    required this.line2,
    required this.text,
    required this.muted,
    required this.dim,
    required this.accent,
    required this.accentSoft,
    required this.accentLine,
    required this.ok,
    required this.warn,
    required this.info,
    required this.purple,
    required this.teamDesign,
    required this.teamPhoto,
    required this.teamEdit,
    required this.cardBg,
    required this.cardBorder,
    required this.field,
    required this.field2,
    required this.glassBar,
    required this.glassNav,
    required this.glassSheet,
    required this.overlay,
  });

  final bool dark;
  final Color bg, surface, surface2, surface3;
  final Color line, line2;
  final Color text, muted, dim;
  final Color accent, accentSoft, accentLine;
  final Color ok, warn, info, purple;
  final Color teamDesign, teamPhoto, teamEdit;
  final Color cardBg, cardBorder, field, field2;
  final Color glassBar, glassNav, glassSheet;
  final Color overlay;

  static const Tok darkTok = Tok(
    dark: true,
    bg: Color(0xFF17171A),
    surface: Color(0xFF0F0F13),
    surface2: Color(0xFF14141A),
    surface3: Color(0xFF1B1B23),
    line: Color(0x13FFFFFF),
    line2: Color(0x21FFFFFF),
    text: Color(0xFFF4F4F6),
    muted: Color(0xFF9393A1),
    dim: Color(0xFF63636F),
    accent: Color(0xFFFF5A2E),
    accentSoft: Color(0x24FF5A2E),
    accentLine: Color(0x61FF5A2E),
    ok: Color(0xFF37D67A),
    warn: Color(0xFFFFB020),
    info: Color(0xFF5B9CFF),
    purple: Color(0xFFA78BFA),
    teamDesign: Color(0xFFE0336B),
    teamPhoto: Color(0xFF0F9B8E),
    teamEdit: Color(0xFF7C4DD6),
    cardBg: Color(0xFF1C1C21),
    cardBorder: Color(0x13FFFFFF),
    field: Color(0x0BFFFFFF),
    field2: Color(0x12FFFFFF),
    glassBar: Color(0xA807070A),
    glassNav: Color(0xB8121218),
    glassSheet: Color(0xE6100F16),
    overlay: Color(0xAD040406),
  );

  static const Tok lightTok = Tok(
    dark: false,
    bg: Color(0xFFF3EFEB),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFFAF7F4),
    surface3: Color(0xFFF0EBE6),
    line: Color(0x161A121E),
    line2: Color(0x261A121E),
    text: Color(0xFF17131A),
    muted: Color(0xFF6B6371),
    dim: Color(0xFF948C99),
    accent: Color(0xFFF4541F),
    accentSoft: Color(0x1AF4541F),
    accentLine: Color(0x4DF4541F),
    ok: Color(0xFF12864A),
    warn: Color(0xFFA86A00),
    info: Color(0xFF1C4ED8),
    purple: Color(0xFF6D3FD4),
    teamDesign: Color(0xFFC8265A),
    teamPhoto: Color(0xFF0A7F75),
    teamEdit: Color(0xFF6A3FC0),
    cardBg: Color(0xFFFFFFFF),
    cardBorder: Color(0x141A121E),
    field: Color(0x0A1A121E),
    field2: Color(0x121A121E),
    glassBar: Color(0xB8FFFFFF),
    glassNav: Color(0xCCFFFFFF),
    glassSheet: Color(0xF0FFFFFF),
    overlay: Color(0x4D30222C),
  );

  /// The page ground: the radial mesh the prototype paints behind everything.
  Decoration ground() {
    if (dark) {
      // A slow vertical fall from a warm near-black to almost black. The glow
      // behind the header is drawn on top of this in `_Root`.
      return const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, .55, 1],
          colors: [Color(0xFF221C2E), Color(0xFF1A1626), Color(0xFF13111C)],
        ),
      );
    }
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF8F3), Color(0xFFF7F2FD), Color(0xFFF3EEFB)],
        stops: [0, 0.58, 1],
      ),
    );
  }

  Color team(String key) {
    switch (key) {
      case 'design':
        return teamDesign;
      case 'photo':
        return teamPhoto;
      case 'edit':
        return teamEdit;
    }
    return muted;
  }

  List<BoxShadow> get shadow1 =>
      dark ? const [BoxShadow(color: Color(0x66000000), blurRadius: 2, offset: Offset(0, 1))]
           : const [BoxShadow(color: Color(0x0F281928), blurRadius: 6, offset: Offset(0, 2))];

  List<BoxShadow> get shadow2 =>
      dark ? const [BoxShadow(color: Color(0x8C000000), blurRadius: 50, offset: Offset(0, 18))]
           : const [BoxShadow(color: Color(0x2946283C), blurRadius: 46, offset: Offset(0, 18))];

  // ---- gradients the stylesheets name ----
  LinearGradient get gWarm => dark
      ? mhGradient(150, const [Color(0xFFFF8A3D), Color(0xFFFF4F6D), Color(0xFFA855F7)], const [0, .54, 1])
      : mhGradient(150, const [Color(0xFFFF8A3D), Color(0xFFFF4F6D), Color(0xFFA855F7)], const [0, .54, 1]);

  LinearGradient get gHot => mhGradient(150, const [Color(0xFFFF6A2E), Color(0xFFFF2D55)]);

  LinearGradient get gCool => mhGradient(150, const [Color(0xFF7C5CF0), Color(0xFFC04AD0), Color(0xFFFF5A8A)], const [0, .58, 1]);

  LinearGradient get logoGradient => mhGradient(145, const [Color(0xFFFF5A2E), Color(0xFFC33A12)]);

  LinearGradient get barGradient => mhGradient(90, [accent, const Color(0xFFFF3D76)]);

  LinearGradient get barOk => mhGradient(90, [const Color(0xFF22B866), ok]);

  LinearGradient get barInfo => mhGradient(90, [const Color(0xFF3A7BD5), info]);

  /// The primary button: a gradient in light, the flat accent in dark.
  BoxDecoration primaryButton() => BoxDecoration(
        gradient: dark ? null : mhGradient(150, const [Color(0xFFFF6A2E), Color(0xFFF4304F)]),
        color: dark ? accent : null,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [BoxShadow(color: Color(0x47FF5A2E), blurRadius: 22, offset: Offset(0, 8))],
      );

  // ---- mosaic tiles ----
  LinearGradient get mosaicA => dark
      ? mhGradient(160, const [Color(0xFFFF7A3D), Color(0xFFE0306A), Color(0xFF7B3FD4)], const [0, .55, 1])
      : mhGradient(160, const [Color(0xFFFF9A4D), Color(0xFFFF4F7D), Color(0xFFA855F7)], const [0, .52, 1]);

  LinearGradient get mosaicB => dark
      ? mhGradient(160, const [Color(0xFFFF5A2E), Color(0xFFD81B47)])
      : mhGradient(160, const [Color(0xFFFF6A2E), Color(0xFFFF2D55)]);

  LinearGradient get mosaicD => dark
      ? mhGradient(160, const [Color(0xFF4F7CFF), Color(0xFF7B3FD4)])
      : mhGradient(160, const [Color(0xFF4F7CFF), Color(0xFF4F7CFF)]);

  Color get mosaicC => dark ? const Color(0x0EFFFFFF) : const Color(0xB8FFFFFF);
  Color get mosaicCBorder => dark ? const Color(0x17FFFFFF) : const Color(0xCCFFFFFF);
  Color get mosaicE => dark ? const Color(0x0EFFFFFF) : const Color(0x9EFFFFFF);

  // ---- glass ----
  Color get glassOverlap => dark ? const Color(0xA816161E) : const Color(0xB8FFFFFF);
  Color get glassOverlapBorder => dark ? const Color(0x1AFFFFFF) : const Color(0xB3FFFFFF);
  Color get glassTitleCard => dark ? const Color(0xDB14141A) : const Color(0xE6FFFFFF);
  Color get glassAuthCard => dark ? const Color(0xB314141A) : const Color(0xADFFFFFF);
}

/// Sizes the stylesheets use repeatedly.
class R {
  static const double card = 20;
  static const double taskCard = 20;
  static const double lg = 28;
  static const double screen = 28;
  static const double thumb = 12;
  static const double md = 14;
  static const double sm = 10;
  static const double hero = 28;
  static const double pill = 999;
}

/// The status hues overhaul.css settles on.
class St {
  static const Color todo = Color(0xFF8B8794);
  static const Color progress = Color(0xFF5B6B8C);
  static const Color review = Color(0xFFB07D18);
  static const Color done = Color(0xFF1F9D63);
  static const Color progressDark = Color(0xFFA9B8D6);
  static const Color reviewDark = Color(0xFFE2B45C);
  static const Color doneDark = Color(0xFF5FD39A);
}

class MhTheme extends InheritedWidget {
  const MhTheme({super.key, required this.tok, required this.isDesktop, required super.child});

  final Tok tok;
  final bool isDesktop;

  static MhTheme of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<MhTheme>();
    assert(theme != null, 'MhTheme missing');
    return theme!;
  }

  static Tok colors(BuildContext context) => of(context).tok;

  @override
  bool updateShouldNotify(MhTheme oldWidget) => oldWidget.tok != tok || oldWidget.isDesktop != isDesktop;
}

/// `tok.grad(...)` at call sites, so screens never import the helper directly.
extension TokGrad on Tok {
  LinearGradient grad(double degrees, List<Color> colors, [List<double>? stops]) =>
      mhGradient(degrees, colors, stops);
}
