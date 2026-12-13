import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

void main() {
  test('Kurzname auch für Windows- und Mac-Pfade', () {
    expect(SvgVerbindung.kurzname(r'\\Synology-DS-418\Cloud 113'), 'Cloud 113');
    expect(SvgVerbindung.kurzname('/Volumes/Cloud 113/'), 'Cloud 113');
    expect(SvgVerbindung.kurzname(r'C:\Daten\Verein'), 'Verein');
  });

  test('Texte ohne Verbindung mit wartenden Änderungen', () {
    final v = SvgVerbindung(
      art: SvgVerbindungsArt.ordner,
      zustand: SvgVerbindungsZustand.ohneVerbindung,
      pfad: r'\\Synology-DS-418\Cloud 113',
      wartend: 2,
      wartendSeit: DateTime(2026, 12, 8, 0, 29),
    );
    expect(v.markeText, 'Cloud 113 – Ohne Verbindung – wird später übertragen (2)');
    expect(v.bandText,
        'Keine Verbindung zum Datenordner – es wird auf diesem Gerät weitergearbeitet. 2 Änderungen warten auf die Übertragung (seit 08.12.2026, 00:29 Uhr). Übertragen wird automatisch, sobald die Verbindung wieder da ist.');
    expect(v.zeigtBand, isTrue);
  });

  test('verbunden: kein Band', () {
    const v = SvgVerbindung(art: SvgVerbindungsArt.cloud, zustand: SvgVerbindungsZustand.verbunden, name: 'Verein');
    expect(v.markeText, 'SVGCloud · Verein');
    expect(v.zeigtBand, isFalse);
  });

  test('eigene NAS heißt WebDAV', () {
    const v = SvgVerbindung(
        art: SvgVerbindungsArt.cloud,
        zustand: SvgVerbindungsZustand.verbunden,
        name: 'Verein',
        pfad: 'https://name.myds.me:5006/');
    expect(v.markeText, 'WebDAV · Verein');
  });

  testWidgets('Band zeigt Knöpfe und weitere Aktion', (t) async {
    var erneut = 0;
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SvgVerbindungsBand(
          verbindung: const SvgVerbindung(art: SvgVerbindungsArt.ordner, zustand: SvgVerbindungsZustand.ohneVerbindung, name: 'Cloud 113'),
          onErneutVerbinden: () => erneut++,
          onEinstellungen: () {},
          weitere: [SvgVerbindungsAktion('Ordner neu freigeben', () {})],
        ),
      ),
    ));
    expect(find.text('Ordner neu freigeben'), findsOneWidget);
    await t.tap(find.text('Erneut verbinden'));
    expect(erneut, 1);
  });
}
