import 'package:flutter/material.dart';

import 'farben.dart';

/// Ein Konflikt, wie ihn die Rückfrage zeigt. Die Apps füllen ihn aus
/// `DatensatzKonflikt.beschreibungen()` (svg_datenordner) – 1:1 dieselben
/// Felder.
class SvgKonfliktAnzeige {
  const SvgKonfliktAnzeige({
    required this.ort,
    required this.titel,
    this.wer = '',
    this.hinweis = '',
    this.felder = const [],
  });

  /// Schlüssel für die Entscheidung (z. B. `gaerten/12`).
  final String ort;

  /// „Garten 12“, „Mitglied Meier, Karl (Nr. 17)“ …
  final String titel;

  /// Wer die Fassung im Ordner gespeichert hat und wann.
  final String wer;

  /// Zusatz, z. B. „Der Datensatz wurde inzwischen gelöscht …“.
  final String hinweis;

  /// Je Feld: Name, Wert der anderen Fassung, eigener Wert.
  final List<({String feld, String andere, String meine})> felder;
}

/// Texte der Rückfrage (in allen Apps gleich).
class SvgKonfliktTexte {
  SvgKonfliktTexte._();

  static const titel = 'Gleichzeitig geändert';
  static String einleitung(int n) => n == 1
      ? 'Ein Datensatz wurde gleichzeitig auf einem anderen Gerät geändert – an derselben Stelle. '
          'Alle übrigen Änderungen sind schon gespeichert. Bitte wählen, welche Fassung gilt.'
      : '$n Datensätze wurden gleichzeitig auf einem anderen Gerät geändert – an denselben Stellen. '
          'Alle übrigen Änderungen sind schon gespeichert. Bitte je Datensatz wählen, welche Fassung gilt.';
  static const andere = 'Andere Fassung behalten';
  static const meine = 'Meine Fassung';
  static const spaeter = 'Später';
  static const uebernehmen = 'Übernehmen';
  static const alleAndere = 'Alle: andere Fassung';
  static const alleMeine = 'Alle: meine Fassung';
  static const spalteFeld = 'Feld';
  static const spalteAndere = 'Andere Fassung';
  static const spalteMeine = 'Meine Fassung';
}

/// Rückfrage bei gleichzeitig geänderten Datensätzen (in allen Apps gleich).
///
/// Liefert je Konflikt `ort → true` (meine Fassung) oder `false` (andere
/// Fassung bleibt) – zum Weitergeben an `konflikteEntscheiden`. Vorauswahl:
/// andere Fassung (sie ist schon gespeichert). null = „Später“: nichts wird
/// geändert, die andere Fassung bleibt vorerst.
Future<Map<String, bool>?> zeigeDatensatzKonflikte(
  BuildContext context, {
  required List<SvgKonfliktAnzeige> konflikte,
}) =>
    showDialog<Map<String, bool>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _KonfliktDialog(konflikte: konflikte),
    );

class _KonfliktDialog extends StatefulWidget {
  const _KonfliktDialog({required this.konflikte});

  final List<SvgKonfliktAnzeige> konflikte;

  @override
  State<_KonfliktDialog> createState() => _KonfliktDialogState();
}

class _KonfliktDialogState extends State<_KonfliktDialog> {
  final Set<String> _meine = {};

  static const _grau = TextStyle(color: SvgFarben.textGedaempft, fontSize: 12);
  static const _fett = TextStyle(fontWeight: FontWeight.w700);

  Widget _wahl(String ort, {required bool meine, required String text}) {
    final gewaehlt = _meine.contains(ort) == meine;
    return InkWell(
      key: ValueKey('$ort|${meine ? 'meine' : 'andere'}'),
      borderRadius: BorderRadius.circular(8),
      onTap: () => setState(() => meine ? _meine.add(ort) : _meine.remove(ort)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(gewaehlt ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 20, color: gewaehlt ? SvgFarben.blau : SvgFarben.textGedaempft),
            const SizedBox(width: 6),
            Flexible(child: Text(text)), // umbrechen statt überlaufen (schmale Fenster, iPhone)
          ],
        ),
      ),
    );
  }

  Widget _tabelle(SvgKonfliktAnzeige k) {
    final meineAktiv = _meine.contains(k.ort);
    TextStyle? hervor(bool an) => an ? const TextStyle(fontWeight: FontWeight.w700) : null;
    Widget zelle(String t, {TextStyle? stil, Color? farbe}) => Container(
          color: farbe,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(t, style: stil),
        );
    return Table(
      border: TableBorder.all(color: SvgFarben.rahmen),
      columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth(), 2: FlexColumnWidth()},
      children: [
        TableRow(
          decoration: const BoxDecoration(color: SvgFarben.tabellenKopf),
          children: [
            zelle(SvgKonfliktTexte.spalteFeld, stil: _fett),
            zelle(SvgKonfliktTexte.spalteAndere, stil: _fett),
            zelle(SvgKonfliktTexte.spalteMeine, stil: _fett),
          ],
        ),
        for (final f in k.felder)
          TableRow(children: [
            zelle(f.feld),
            zelle(f.andere, stil: hervor(!meineAktiv), farbe: !meineAktiv ? SvgFarben.blauZart : null),
            zelle(f.meine, stil: hervor(meineAktiv), farbe: meineAktiv ? SvgFarben.blauZart : null),
          ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ks = widget.konflikte;
    return AlertDialog(
      title: const Text(SvgKonfliktTexte.titel),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(SvgKonfliktTexte.einleitung(ks.length)),
              if (ks.length > 1) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [
                  TextButton(
                    onPressed: () => setState(_meine.clear),
                    child: const Text(SvgKonfliktTexte.alleAndere),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _meine.addAll(ks.map((k) => k.ort))),
                    child: const Text(SvgKonfliktTexte.alleMeine),
                  ),
                ]),
              ],
              const SizedBox(height: 12),
              for (final k in ks) ...[
                Text(k.titel, style: _fett),
                if (k.wer.isNotEmpty) Text('Gespeichert von ${k.wer}', style: _grau),
                if (k.hinweis.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: SvgFarben.hinweisZart,
                    child: Text(k.hinweis, style: const TextStyle(color: SvgFarben.hinweisText)),
                  ),
                ],
                const SizedBox(height: 6),
                if (k.felder.isNotEmpty) _tabelle(k),
                const SizedBox(height: 4),
                Wrap(spacing: 16, children: [
                  _wahl(k.ort, meine: false, text: SvgKonfliktTexte.andere),
                  _wahl(k.ort, meine: true, text: SvgKonfliktTexte.meine),
                ]),
                const Divider(height: 24),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(SvgKonfliktTexte.spaeter),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, {for (final k in ks) k.ort: _meine.contains(k.ort)}),
          child: const Text(SvgKonfliktTexte.uebernehmen),
        ),
      ],
    );
  }
}
