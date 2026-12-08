import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Handbuch in der App, in allen vier Apps gleich (08.12.2026).
///
/// Zeigt eine Markdown-Datei aus den Assets mit Bildern an (fest eingebaut,
/// geht ohne Netz). Unterstützt: `#`, `##`, `###`, Absätze, Aufzählungen
/// (`-`, `*`, `1.`), Tabellen, `---`, `**fett**`, `` `Code` `` und Bildzeilen
/// `![Unterschrift](bilder/datei.jpg)` (aus [bilderOrdner]).
///
/// Zeilen mit `[WA]` am Anfang erscheinen nur unter Windows und Android,
/// Zeilen mit `[AP]` nur auf iPad, iPhone und Mac. In der Apple-Fassung
/// werden Zeilen, die Windows oder Android nennen, zusätzlich ausgelassen.
class SvgHandbuchSeite extends StatefulWidget {
  const SvgHandbuchSeite({
    super.key,
    this.quelle = 'assets/handbuch/handbuch.md',
    this.quelleApple,
    this.bilderOrdner = 'assets/handbuch/',
    this.titel = 'Handbuch',
    this.eigeneSeite = false,
    this.oben,
  });

  /// Markdown-Datei (Windows/Android bzw. für alle, wenn [quelleApple] fehlt).
  final String quelle;

  /// Eigene Datei für iPad/Mac (optional).
  final String? quelleApple;

  /// Ordner, auf den sich `bilder/…` in den Bildzeilen bezieht.
  final String bilderOrdner;

  final String titel;

  /// true: eigene Seite mit Titelleiste und Zurück-Knopf (Navigator.push);
  /// false: als Seite in der App (rechts neben der Seitenleiste).
  final bool eigeneSeite;

  /// Optional oben über dem Text (z. B. Knopf „Als Datei öffnen“).
  final Widget? oben;

  static Future<void> zeigen(BuildContext context, SvgHandbuchSeite seite) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => seite));

  /// Apple-Gerät (iPad, iPhone, Mac)?
  static bool get apple {
    try {
      return Platform.isIOS || Platform.isMacOS;
    } catch (_) {
      return false;
    }
  }

  static final _andere = RegExp(r'\b(Windows|Android)\b');

  /// Zeilen für dieses Gerät: [WA]/[AP] auswerten, Apple ohne andere
  /// Plattformen.
  static List<String> zeilenFuer(String text, {required bool apple}) {
    final aus = <String>[];
    for (var z in text.split('\n')) {
      if (z.startsWith('[WA]')) {
        if (apple) continue;
        z = z.substring(4).replaceFirst(RegExp(r'^ '), '');
      } else if (z.startsWith('[AP]')) {
        if (!apple) continue;
        z = z.substring(4).replaceFirst(RegExp(r'^ '), '');
      }
      if (apple && _andere.hasMatch(z)) continue;
      aus.add(z);
    }
    return aus;
  }

  @override
  State<SvgHandbuchSeite> createState() => _SvgHandbuchSeiteState();
}

class _SvgHandbuchSeiteState extends State<SvgHandbuchSeite> {
  final _scroll = ScrollController();
  List<String>? _zeilen;

  @override
  void initState() {
    super.initState();
    final apple = SvgHandbuchSeite.apple;
    final datei = apple ? (widget.quelleApple ?? widget.quelle) : widget.quelle;
    rootBundle.loadString(datei).then((text) {
      if (mounted) setState(() => _zeilen = SvgHandbuchSeite.zeilenFuer(text, apple: apple));
    }).catchError((_) {
      if (mounted) setState(() => _zeilen = const ['Das Handbuch konnte nicht geladen werden.']);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<InlineSpan> _inline(String text, TextStyle basis) {
    final spans = <InlineSpan>[];
    final muster = RegExp(r'\*\*(.+?)\*\*|`([^`]+)`');
    var pos = 0;
    for (final m in muster.allMatches(text)) {
      if (m.start > pos) spans.add(TextSpan(text: text.substring(pos, m.start)));
      if (m.group(1) != null) {
        spans.add(TextSpan(text: m.group(1), style: const TextStyle(fontWeight: FontWeight.w700)));
      } else {
        spans.add(TextSpan(
            text: m.group(2),
            style: TextStyle(
                fontFamily: 'monospace',
                fontSize: (basis.fontSize ?? 14) * 0.92,
                backgroundColor: const Color(0xFFF0F3F7))));
      }
      pos = m.end;
    }
    if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
    return spans;
  }

  Widget _text(String text, TextStyle stil) => Text.rich(TextSpan(style: stil, children: _inline(text, stil)));

  List<Widget> _bloecke(BuildContext context, List<String> zeilen) {
    final t = Theme.of(context).textTheme;
    final basis = t.bodyMedium ?? const TextStyle(fontSize: 14);
    final widgets = <Widget>[];
    var i = 0;
    while (i < zeilen.length) {
      final z = zeilen[i].trimRight();
      if (z.trim().isEmpty) {
        i++;
        continue;
      }
      final bild = RegExp(r'^!\[([^\]]*)\]\(([^)]+)\)\s*$').firstMatch(z.trim());
      if (bild != null) {
        widgets.add(_bild(bild.group(2)!.trim(), bild.group(1)!.trim(), basis));
        i++;
        continue;
      }
      if (z.trimLeft().startsWith('|')) {
        final reihen = <List<String>>[];
        while (i < zeilen.length && zeilen[i].trimLeft().startsWith('|')) {
          final r = zeilen[i].trim();
          if (!RegExp(r'^\|[\s:\-|]+\|?$').hasMatch(r)) {
            reihen.add(r.replaceAll(RegExp(r'^\||\|$'), '').split('|').map((c) => c.trim()).toList());
          }
          i++;
        }
        if (reihen.isNotEmpty) {
          final spalten = reihen.map((r) => r.length).reduce((a, b) => a > b ? a : b);
          widgets.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Table(
              border: TableBorder.all(color: const Color(0xFFD5DEE8)),
              defaultVerticalAlignment: TableCellVerticalAlignment.top,
              children: [
                for (var r = 0; r < reihen.length; r++)
                  TableRow(
                    decoration: r == 0 ? const BoxDecoration(color: Color(0xFFF0F5FC)) : null,
                    children: [
                      for (var c = 0; c < spalten; c++)
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: _text(c < reihen[r].length ? reihen[r][c] : '',
                              r == 0 ? basis.copyWith(fontWeight: FontWeight.w700) : basis),
                        ),
                    ],
                  ),
              ],
            ),
          ));
        }
        continue;
      }
      if (z.trim() == '---') {
        widgets.add(const Divider(height: 24));
      } else if (z.startsWith('### ')) {
        widgets.add(Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: _text(z.substring(4), (t.titleSmall ?? basis).copyWith(fontWeight: FontWeight.w700))));
      } else if (z.startsWith('## ')) {
        widgets.add(Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 6),
            child: _text(z.substring(3), (t.titleMedium ?? basis).copyWith(fontWeight: FontWeight.w700))));
      } else if (z.startsWith('# ')) {
        widgets.add(Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 8),
            child: _text(z.substring(2), (t.titleLarge ?? basis).copyWith(fontWeight: FontWeight.w800))));
      } else {
        final aufz = RegExp(r'^(\s*)([-*]|\d+\.)\s+(.*)$').firstMatch(z);
        if (aufz != null) {
          final einzug = aufz.group(1)!.length;
          final zeichen = aufz.group(2)!;
          widgets.add(Padding(
            padding: EdgeInsets.only(left: 8.0 + einzug * 8, bottom: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 22, child: Text(zeichen == '-' || zeichen == '*' ? '•' : zeichen, style: basis)),
              Expanded(child: _text(aufz.group(3)!, basis)),
            ]),
          ));
        } else {
          final einzug = z.length - z.trimLeft().length;
          widgets.add(Padding(
              padding: EdgeInsets.only(left: einzug >= 2 ? 30 : 0, bottom: 8),
              child: _text(z.trim(), basis)));
        }
      }
      i++;
    }
    return widgets;
  }

  /// Bild mit Unterschrift (höchstens 520 px breit). Eine Unterschrift, die
  /// nur der Dateiname ist, wird nicht angezeigt.
  Widget _bild(String pfad, String unterschrift, TextStyle basis) {
    final asset = pfad.startsWith('assets/') ? pfad : '${widget.bilderOrdner}$pfad';
    final text = RegExp(r'\.(jpe?g|png)$', caseSensitive: false).hasMatch(unterschrift) ? '' : unterschrift;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD5DEE8)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  asset,
                  fit: BoxFit.contain,
                  errorBuilder: (context, fehler, stack) {
                    if (kDebugMode) debugPrint('Handbuch: Bild $asset fehlt: $fehler');
                    return kDebugMode
                        ? Container(
                            padding: const EdgeInsets.all(12),
                            color: const Color(0xFFFFF3E0),
                            child: Text('Bild fehlt: $asset', style: const TextStyle(color: Colors.deepOrange)),
                          )
                        : const SizedBox.shrink();
                  },
                ),
              ),
            ),
            if (text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(text,
                    style: basis.copyWith(
                        fontSize: (basis.fontSize ?? 14) * 0.85,
                        color: Colors.black54,
                        fontStyle: FontStyle.italic)),
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zeilen = _zeilen;
    final inhalt = zeilen == null
        ? const Center(child: CircularProgressIndicator())
        : Scrollbar(
            controller: _scroll,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(24, 8, 32, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: SelectionArea(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (widget.oben != null) Padding(padding: const EdgeInsets.only(top: 8), child: widget.oben!),
                      ..._bloecke(context, zeilen),
                    ]),
                  ),
                ),
              ),
            ),
          );
    if (!widget.eigeneSeite) return inhalt;
    return Scaffold(appBar: AppBar(title: Text(widget.titel)), body: SafeArea(child: inhalt));
  }
}
