import 'package:flutter/material.dart';

import 'seitenleiste.dart';

/// Einheitliche Kopfzeile aller vier Apps (Festlegung Siegmar, 05.12.2026).
///
/// Steht rechts neben der Seitenleiste (die Seitenleiste reicht bis oben).
/// Kein App-Name – der steht in der Seitenleiste. Von links nach rechts:
/// Menüknopf (nur schmale Fenster), Speicherort-Marke mit Hinweiszeilen,
/// die Knöpfe der App, ganz rechts die Schriftgröße (70–140 %).
class SvgKopfzeile extends StatelessWidget {
  const SvgKopfzeile({
    super.key,
    required this.speicherort,
    required this.schriftFaktor,
    required this.onSchriftFaktor,
    this.menueKnopf,
    this.hinweise = const [],
    this.aktionen = const [],
  });

  /// Speicherort-Marke der App.
  final Widget speicherort;

  /// Kleine Zeilen unter der Speicherort-Marke (z. B. Hinweis auf andere
  /// Benutzer).
  final List<Widget> hinweise;

  /// Knöpfe der App, stehen vor der Schriftgröße.
  final List<Widget> aktionen;

  /// Nur auf schmalen Fenstern: Knopf, der das Menü öffnet.
  final Widget? menueKnopf;

  final double schriftFaktor;
  final ValueChanged<double> onSchriftFaktor;

  /// Stufen der Schriftgröße, in allen Apps gleich.
  static const schriftStufen = <double>[0.7, 0.8, 0.9, 1.0, 1.1, 1.2, 1.3, 1.4];

  /// Knopf „Menü öffnen“ für schmale Fenster (öffnet den Drawer des
  /// nächsten Scaffold).
  static Widget menue(BuildContext context) => IconButton(
        tooltip: 'Menü',
        icon: const Icon(Icons.menu, color: SvgSeitenleiste.blau),
        onPressed: () => Scaffold.of(context).openDrawer(),
      );

  Widget _schrift() {
    final abweichend = (schriftFaktor - 1.0).abs() > 0.01;
    final naechste = schriftStufen.reduce(
      (a, b) => (a - schriftFaktor).abs() <= (b - schriftFaktor).abs() ? a : b,
    );
    return PopupMenuButton<double>(
      tooltip: 'Schriftgröße (${(schriftFaktor * 100).round()} %)',
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.text_fields, color: SvgSeitenleiste.blau),
          if (abweichend) ...[
            const SizedBox(width: 4),
            Text(
              '${(schriftFaktor * 100).round()} %',
              style: const TextStyle(
                color: SvgSeitenleiste.blau,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
      // Öffnet mit der aktuellen Größe; ein versehentlicher Doppelklick
      // wählt so nur den bisherigen Wert erneut.
      initialValue: naechste,
      onSelected: onSchriftFaktor,
      itemBuilder: (_) => [
        for (final f in schriftStufen)
          CheckedPopupMenuItem<double>(
            value: f,
            checked: (schriftFaktor - f).abs() < 0.01,
            child: Text('${(f * 100).round()} %${f == 1.0 ? ' (normal)' : ''}'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final rand = MediaQuery.paddingOf(context);
    return Material(
      color: Colors.white,
      child: Container(
        constraints: BoxConstraints(minHeight: 58 + rand.top),
        padding: EdgeInsets.only(
          left: menueKnopf == null ? 16 : 4,
          right: 8 + rand.right,
          top: rand.top + 6,
          bottom: 6,
        ),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: SvgSeitenleiste.rahmen)),
        ),
        child: Row(
          children: [
            if (menueKnopf != null) menueKnopf!,
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Flexible(child: speicherort)]),
                  ...hinweise,
                ],
              ),
            ),
            ...aktionen,
            _schrift(),
          ],
        ),
      ),
    );
  }
}
