import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The prototype's icon set, path for path, from `ICONS` in `js/app.js`.
const Map<String, String> kIcons = {
  'aperture': '<circle cx="12" cy="12" r="9"/><path d="M12 3v9l7.5 4.5M12 12 4.5 16.5M12 12l7.5-4.5"/>',
  'home': '<path d="M3 10.5 12 3l9 7.5"/><path d="M5 9.5V21h14V9.5"/>',
  'tasks': '<rect x="3" y="4" width="18" height="17" rx="3"/><path d="M8 3v3M16 3v3M7.5 11h4M7.5 16h9"/>',
  'library': '<rect x="3" y="3" width="8" height="8" rx="2"/><rect x="13" y="3" width="8" height="8" rx="2"/><rect x="3" y="13" width="8" height="8" rx="2"/><rect x="13" y="13" width="8" height="8" rx="2"/>',
  'users': '<circle cx="9" cy="8" r="3.2"/><path d="M3 20c0-3.3 2.7-5.5 6-5.5s6 2.2 6 5.5"/><path d="M16 5.2A3.2 3.2 0 0 1 16 11"/><path d="M17.5 14.8c2.1.6 3.5 2.3 3.5 4.7"/>',
  'sparkle': '<path d="M12 3l1.8 4.9L19 9.7l-5.2 1.8L12 16.4l-1.8-4.9L5 9.7l5.2-1.8z"/><path d="M18.5 15.5l.9 2.3 2.3.9-2.3.9-.9 2.3-.9-2.3-2.3-.9 2.3-.9z"/>',
  'shield': '<path d="M12 3l7.5 3v6c0 4.4-3.1 7.9-7.5 9-4.4-1.1-7.5-4.6-7.5-9V6z"/><path d="M9 12l2.2 2.2L15.5 10"/>',
  'search': '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>',
  'bell': '<path d="M6 9a6 6 0 0 1 12 0c0 4 1.5 5.5 1.5 5.5H4.5S6 13 6 9z"/><path d="M10 18a2 2 0 0 0 4 0"/>',
  'chevR': '<path d="M9 5l7 7-7 7"/>',
  'arrowLeft': '<path d="M15 5l-7 7 7 7"/>',
  'arrowUp': '<path d="M12 19V5M6 11l6-6 6 6"/>',
  'arrowDown': '<path d="M12 5v14M6 13l6 6 6-6"/>',
  'arrowRight': '<path d="M5 12h14M13 6l6 6-6 6"/>',
  'swipe': '<path d="M9 11.5V7a1.7 1.7 0 0 1 3.4 0v4"/><path d="M12.4 11V9.6a1.6 1.6 0 0 1 3.2 0V12"/><path d="M15.6 12v-1a1.5 1.5 0 0 1 3 0v4.6A4.4 4.4 0 0 1 14.2 20h-1.3a3.8 3.8 0 0 1-3-1.5l-2.4-3.2a1.6 1.6 0 0 1 2.5-2l1.6 1.7"/>',
  'check': '<path d="M4.5 12.5l5 5 10-11"/>',
  'checkCircle': '<circle cx="12" cy="12" r="9"/><path d="M8.5 12.2l2.4 2.4 4.6-5"/>',
  'plus': '<path d="M12 5v14M5 12h14"/>',
  'clock': '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
  'file': '<path d="M6 3h8l5 5v13H6z"/><path d="M14 3v5h5"/>',
  'upload': '<path d="M12 16V4M7 9l5-5 5 5"/><path d="M4 16v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3"/>',
  'download': '<path d="M12 4v12M7 11l5 5 5-5"/><path d="M4 20h16"/>',
  'folder': '<path d="M3 7a2 2 0 0 1 2-2h4l2 2.5h6a2 2 0 0 1 2 2V18a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>',
  'send': '<path d="M4 12l16-8-6 16-3-6z"/><path d="M14 14l-3-2"/>',
  'share': '<path d="M12 15V4M8 8l4-4 4 4"/><path d="M5 13v6a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-6"/>',
  'play': '<path d="M8 5l11 7-11 7z"/>',
  'camera': '<path d="M3 8.5A2 2 0 0 1 5 6.5h2l1.5-2h7L17 6.5h2a2 2 0 0 1 2 2V18a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><circle cx="12" cy="13" r="3.5"/>',
  'film': '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M7 4v16M17 4v16M3 9h4M3 15h4M17 9h4M17 15h4"/>',
  'pen': '<path d="M4 20h4L20 8l-4-4L4 16z"/><path d="M14 6l4 4"/>',
  'userPlus': '<circle cx="9.5" cy="8" r="3.2"/><path d="M3 20c0-3.4 2.9-5.6 6.5-5.6 1 0 2 .2 2.8.5"/><path d="M18 13v7M14.5 16.5h7"/>',
  'x': '<path d="M6 6l12 12M18 6L6 18"/>',
  'mail': '<rect x="3" y="5" width="18" height="14" rx="2.5"/><path d="M3.5 7l8.5 6 8.5-6"/>',
  'message': '<path d="M4 5h16v11H9l-5 4z"/>',
  'copy': '<rect x="9" y="9" width="11" height="11" rx="2"/><path d="M15 6.5A2.5 2.5 0 0 0 12.5 4H6a2 2 0 0 0-2 2v6.5A2.5 2.5 0 0 0 6.5 15"/>',
  'sun': '<circle cx="12" cy="12" r="4.2"/><path d="M12 2.5v2.2M12 19.3v2.2M2.5 12h2.2M19.3 12h2.2M5.2 5.2l1.6 1.6M17.2 17.2l1.6 1.6M18.8 5.2l-1.6 1.6M6.8 17.2l-1.6 1.6"/>',
  'moon': '<path d="M20 14.2A8.4 8.4 0 1 1 9.8 4a6.7 6.7 0 0 0 10.2 10.2z"/>',
  'lock': '<rect x="4" y="10" width="16" height="11" rx="2.5"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/>',
  'eye': '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>',
  'instagram': '<rect x="4" y="4" width="16" height="16" rx="4.5"/><circle cx="12" cy="12" r="3.6"/><circle cx="17" cy="7" r="1" fill="COLOR" stroke="none"/>',
  'facebook': '<path d="M14.5 21v-7.5h2.6l.4-3h-3V8.9c0-.9.3-1.4 1.4-1.4h1.7V4.8c-.3 0-1.3-.1-2.4-.1-2.4 0-4 1.5-4 4.1v1.7H8.5v3h2.7V21z"/>',
  'tiktok': '<path d="M14 4v9.8a3.4 3.4 0 1 1-3-3.4"/><path d="M14 4.5c.6 2.6 2.2 4.2 4.8 4.4"/>',
  'xsocial': '<path d="M4.5 4.5l15 15M19.5 4.5l-15 15"/>',
};

String _hex(Color color) {
  final value = color.toARGB32();
  final r = (value >> 16) & 0xFF;
  final g = (value >> 8) & 0xFF;
  final b = value & 0xFF;
  return '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}';
}

/// One of the prototype's icons at a CSS pixel size.
class MhIcon extends StatelessWidget {
  const MhIcon(this.name, {super.key, this.size = 16, this.color = const Color(0xFFFFFFFF)});

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hex = _hex(color);
    final body = (kIcons[name] ?? '').replaceAll('COLOR', hex);
    return SvgPicture.string(
      '<svg viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="1.7" '
      'stroke-linecap="round" stroke-linejoin="round">$body</svg>',
      width: size,
      height: size,
    );
  }
}
