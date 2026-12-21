import 'package:flutter/material.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../shell/shell.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final isDesktop = MhTheme.of(context).isDesktop;
    final caps = state.capsFor;
    final tab = state.libTab;

    var items = Seed.library;
    if (state.cat != 'All') items = items.where((a) => a.cat == state.cat).toList();
    if (state.query.isNotEmpty) {
      final q = state.query.toLowerCase();
      items = items.where((a) => '${a.name} ${a.cat}'.toLowerCase().contains(q)).toList();
    }

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Kicker(tab == 'drive' ? 'Everything the team has' : 'Reusable brand material'),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: display(34, weight: 700, em: -.035, lh: 1.02, color: tok.text),
            children: [
              const TextSpan(text: 'Library'),
              TextSpan(text: '.', style: TextStyle(color: tok.accent)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tab == 'drive'
              ? '${Seed.drive.length} files · ${Seed.library.length} brand assets'
              : '${Seed.library.length} assets everyone can pull from',
          style: sans(13, em: -.01, color: tok.muted),
        ),
      ],
    );

    // On a phone the page's one action belongs in the header, at the weight the
    // Tasks page uses, instead of a full-width block pushing the list down.
    final canUpload = tab == 'drive' && (caps.createTask || caps.manageLibrary);
    final header = isDesktop
        ? heading
        : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: heading),
              if (canUpload) ...[
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Btn(
                    label: 'Upload',
                    icon: 'upload',
                    small: true,
                    onTap: () => state.toast('Upload is disabled in the prototype'),
                  ),
                ),
              ],
            ],
          );

    final segment = Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0AFFFFFF) : const Color(0x0E1A121E),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tok.dark ? tok.line : Colors.transparent),
      ),
      child: Row(
        children: [
          for (final entry in [
            ['drive', 'Team Drive', 'folder'],
            ['assets', 'Assets', 'library'],
          ])
            GestureDetector(
              onTap: () => state.setLibTab(entry[0]),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  decoration: BoxDecoration(
                    color: tab == entry[0] ? (tok.dark ? const Color(0x17FFFFFF) : Colors.white) : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: tab == entry[0]
                        ? const [BoxShadow(color: Color(0x66000000), blurRadius: 2, offset: Offset(0, 1))]
                        : null,
                  ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MhIcon(entry[2], size: 13, color: tab == entry[0] ? tok.text : tok.muted),
                    const SizedBox(width: 6),
                    Text(entry[1], style: sans(12, weight: 600, color: tab == entry[0] ? tok.text : tok.muted)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    final assetsTab = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2),
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: tok.dark ? const Color(0x09FFFFFF) : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: tok.line),
            boxShadow: tok.dark ? null : tok.shadow1,
          ),
          child: Row(
            children: [
              MhIcon('search', size: 16, color: tok.dim),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: state.setQuery,
                  style: sans(13, color: tok.text),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Search logos, intros, templates…',
                    hintStyle: sans(13, color: tok.dim),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in ['All', 'Brand', 'Intros', 'Templates', 'Colour', 'Docs'])
              _CatChip(label: c, on: state.cat == c, onTap: () => state.setCat(c)),
          ],
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          EmptyState(
            icon: 'library',
            title: 'No assets match',
            actionLabel: 'Clear filters',
            onAction: state.clearSearch,
          ),
        _AssetGrid(items: items, isDesktop: isDesktop),
      ],
    );

    final driveTab = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecHead(num: '01', label: 'All files', trailing: Text('${Seed.drive.length} files', style: sans(11, weight: 600, color: tok.muted))),
        for (final f in Seed.drive) _FileRow(file: f),
        SecHead(
          num: '02',
          label: 'Brand material',
          link: 'Open assets',
          onLink: () => state.setLibTab('assets'),
        ),
        for (final a in Seed.library.take(3))
          GestureDetector(
            onTap: () => state.setLibTab('assets'),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: tok.dark ? const Color(0x0AFFFFFF) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tok.dark ? const Color(0x12FFFFFF) : tok.line),
                boxShadow: tok.dark ? null : tok.shadow1,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(width: 42, height: 42, child: Image.asset(a.img, fit: BoxFit.cover)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.name, style: sans(12.5, weight: 600, color: tok.text)),
                        const SizedBox(height: 2),
                        Text('${a.kind} · ${a.size} · ${a.updated}', style: sans(13, color: tok.muted)),
                      ],
                    ),
                  ),
                  MhIcon('chevR', size: 16, color: tok.dim),
                ],
              ),
            ),
          ),
      ],
    );

    return ScreenFrame(
      headPad: true,
      slivers: [
        header,
        segment,
        const SizedBox(height: 14),
        tab == 'drive' ? driveTab : assetsTab,
      ],
    );
  }
}

class _CatChip extends StatelessWidget {
  const _CatChip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: on ? (tok.dark ? tok.text : const Color(0xFF17131A)) : (tok.dark ? Colors.transparent : Colors.white),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: on ? (tok.dark ? tok.text : const Color(0xFF17131A)) : tok.line),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(label, style: sans(12, weight: 600, color: on ? tok.bg : tok.muted)),
        ),
      ),
    );
  }
}

class _AssetGrid extends StatelessWidget {
  const _AssetGrid({required this.items, required this.isDesktop});

  final List<AssetItem> items;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final columns = isDesktop ? 3 : 2;
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) const SizedBox(width: 11),
              Expanded(
                child: i + c < items.length
                    ? _AssetCard(asset: items[i + c], onDownload: () => state.toast('Download started'))
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ));
    }
    return Column(children: rows);
  }
}

class _AssetCard extends StatelessWidget {
  const _AssetCard({required this.asset, required this.onDownload});

  final AssetItem asset;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final typeLabel = asset.type == 'vid' ? 'Video' : (asset.type == 'img' ? 'Image' : 'File');
    final typeColor = asset.type == 'vid'
        ? const Color(0xFFFF9D7D)
        : (asset.type == 'img' ? const Color(0xFF7FB2FF) : const Color(0xFFB9A3FF));
    return Container(
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x10FFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: tok.dark ? const Color(0x1FFFFFFF) : const Color(0x0E1A121E)),
        boxShadow: tok.dark ? const [BoxShadow(color: Color(0x80000000), blurRadius: 3, offset: Offset(0, 1))] : tok.shadow1,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(R.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: () => state.toast('Opening asset preview'),
              child: SizedBox(
                height: 116,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(asset.img, fit: BoxFit.cover),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        height: 19,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xB308080B),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: const Color(0x24FFFFFF)),
                        ),
                        child: Center(
                          child: Text(typeLabel.toUpperCase(), style: sans(9, weight: 700, em: .06, color: typeColor)),
                        ),
                      ),
                    ),
                    if (asset.type == 'vid') ...[
                      const PlayDot(small: true),
                      const MetaChip('00:05', bottom: 8, right: 8),
                    ],
                    if (asset.type == 'img') const MetaChip('4K', bottom: 8, left: 8),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(asset.name, style: sans(16.5, weight: 600, em: -.01, lh: 1.25, color: tok.text)),
                  const SizedBox(height: 4),
                  Text('${asset.kind} · ${asset.size}', style: sans(13, color: tok.dim)),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(child: _AssetAct(icon: 'download', label: 'Download', onTap: onDownload)),
                      const SizedBox(width: 6),
                      Expanded(child: _AssetAct(icon: 'share', label: 'Share', onTap: () => state.openShare('asset', asset.id))),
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

class _AssetAct extends StatelessWidget {
  const _AssetAct({required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 26,
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x0AFFFFFF) : const Color(0x081A121E),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: tok.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MhIcon(icon, size: 11, color: tok.muted),
            const SizedBox(width: 4),
            Text(label, style: sans(9.5, weight: 600, color: tok.muted)),
          ],
        ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file});

  final DriveFile file;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tok = MhTheme.colors(context);
    final person = state.person(file.by);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: tok.dark ? const Color(0x0DFFFFFF) : Colors.white,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: tok.dark ? const Color(0x17FFFFFF) : const Color(0x0E1A121E)),
        boxShadow: tok.dark ? const [BoxShadow(color: Color(0x80000000), blurRadius: 3, offset: Offset(0, 1))] : tok.shadow1,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(file.img, fit: BoxFit.cover),
                ),
                Positioned(
                  left: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xB808060C), borderRadius: BorderRadius.circular(4)),
                    child: Text(file.kind, style: sans(9, weight: 800, em: .06, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: MhTheme.of(context).isDesktop ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: sans(16.5, weight: 600, em: -.01, color: tok.text),
                ),
                const SizedBox(height: 3),
                Text(
                  // The badge on the tile already says JPG or MP4, so on a phone
                  // the line drops it and keeps size, owner and time whole.
                  MhTheme.of(context).isDesktop
                      ? '${file.kind} · ${file.size} · ${person.firstName} · ${file.when}'
                      : '${file.size} · ${person.firstName} · ${file.when}',
                  maxLines: MhTheme.of(context).isDesktop ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: sans(13, color: tok.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _RoundAct(icon: 'download', onTap: () => state.toast('Download started')),
          const SizedBox(width: 6),
          _RoundAct(icon: 'share', onTap: () => state.openShare('asset', 'a1')),
        ],
      ),
    );
  }
}

class _RoundAct extends StatelessWidget {
  const _RoundAct({required this.icon, required this.onTap});

  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tok = MhTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: tok.dark ? const Color(0x12FFFFFF) : const Color(0x0D1A121E),
          shape: BoxShape.circle,
        ),
        child: Center(child: MhIcon(icon, size: 15, color: tok.dark ? tok.text : tok.text)),
      ),
    );
  }
}
