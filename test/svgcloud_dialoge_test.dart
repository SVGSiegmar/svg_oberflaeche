import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

void main() {
  testWidgets('Gerätezugang: Fehler bleibt im Dialog, Erfolg schließt', (t) async {
    var versuche = 0;
    bool? ergebnis;
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async => ergebnis = await zeigeSvgGeraetezugang(c, anmelden: (a, b, p) async {
            versuche++;
            return versuche == 1 ? 'Benutzername oder Passwort wurden nicht angenommen.' : null;
          }),
          child: const Text('los'),
        ),
      ),
    ));
    await t.tap(find.text('los'));
    await t.pumpAndSettle();
    expect(find.text(SvgCloudTexte.zugangTitel), findsOneWidget);
    expect(find.text(SvgCloudTexte.adressVorgabe), findsNothing, reason: 'keine SVGCloud-Vorgabe mehr');
    await t.tap(find.text(SvgCloudTexte.adressSvgCloud));
    await t.pumpAndSettle();
    expect(find.text(SvgCloudTexte.adressVorgabe), findsOneWidget);
    await t.tap(find.text('Anmelden'));
    await t.pumpAndSettle();
    expect(find.textContaining('nicht angenommen'), findsOneWidget);
    await t.tap(find.text('Anmelden'));
    await t.pumpAndSettle();
    expect(find.text(SvgCloudTexte.zugangTitel), findsNothing);
    expect(ergebnis, isTrue);
  });

  testWidgets('Datenordner wählen: Liste und Wahl', (t) async {
    String? gewaehlt;
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () => zeigeSvgDatenordnerWahl(c,
              app: 'Gartenbegehung',
              laden: () async => [(name: 'Verein', geaendert: DateTime(2026, 12, 1))],
              waehlen: (n, neu) async {
                gewaehlt = n;
                return null;
              }),
          child: const Text('los'),
        ),
      ),
    ));
    await t.tap(find.text('los'));
    await t.pumpAndSettle();
    expect(find.text('geändert am 01.12.2026'), findsOneWidget);
    await t.tap(find.text('Verein'));
    await t.pumpAndSettle();
    expect(gewaehlt, 'Verein');
  });

  testWidgets('Datenordner wählen mit Unterordnern: hineingehen, Datenbestand wählen, Warnung', (t) async {
    t.view.physicalSize = const Size(900, 1400);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    String? gewaehlt;
    SvgCloudOrdnerEintrag e(String pfad, {bool bestand = false, String verein = '', bool unter = false}) => (
          pfad: pfad,
          name: pfad.split('/').last,
          geaendert: null,
          datenbestand: bestand,
          verein: verein,
          unterordner: unter,
        );
    final baum = <String, List<SvgCloudOrdnerEintrag>>{
      '': [e('Cloud 113', unter: true)],
      'Cloud 113': [e('Cloud 113/Datensatz-Test', unter: true)],
      'Cloud 113/Datensatz-Test': [e('Cloud 113/Datensatz-Test/113', bestand: true, verein: 'KGV Sonnenblume e. V.')],
    };
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () => zeigeSvgDatenordnerWahl(c,
              app: 'Kleingartenverwaltung',
              laden: () async => const [],
              ladenUnter: (u) async => baum[u] ?? const [],
              waehlen: (n, neu) async {
                gewaehlt = n;
                return null;
              }),
          child: const Text('los'),
        ),
      ),
    ));
    await t.tap(find.text('los'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cloud 113'));
    await t.pumpAndSettle();
    await t.tap(find.text('Datensatz-Test'));
    await t.pumpAndSettle();
    expect(find.text('Datenbestand: KGV Sonnenblume e. V.'), findsOneWidget);

    // „Diesen Ordner verwenden“ eine Ebene über dem Datenbestand → Warnung
    await t.tap(find.text(SvgCloudTexte.ordnerDiesen));
    await t.pumpAndSettle();
    expect(find.text(SvgCloudTexte.ordnerOhneBestandTitel), findsOneWidget);
    await t.tap(find.text('Abbrechen').last);
    await t.pumpAndSettle();
    expect(gewaehlt, isNull);

    await t.tap(find.text('113'));
    await t.pumpAndSettle();
    expect(gewaehlt, 'Cloud 113/Datensatz-Test/113');
  });

  test('SVGCloud oder eigene NAS erkennen', () {
    expect(SvgCloudTexte.speicherName('https://svgcloud.de/webdav/club-38'), 'SVGCloud');
    expect(SvgCloudTexte.speicherName('https://ramgeistrebe.myds.me:5006/Cloud%20113/'), 'WebDAV');
    expect(SvgCloudTexte.speicherName(''), 'WebDAV');
  });

  testWidgets('Gerätezugang je Art: SVGCloud mit Vorgabe, eigene NAS leer und ohne SVGCloud', (t) async {
    Future<void> oeffnen(SvgZugangsArt art, {String adresse = ''}) async {
      await t.pumpWidget(MaterialApp(
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () => zeigeSvgGeraetezugang(c, art: art, adresse: adresse, svgcloudOeffnen: () {},
                anmelden: (a, b, p) async => null),
            child: const Text('los'),
          ),
        ),
      ));
      await t.tap(find.text('los'));
      await t.pumpAndSettle();
    }

    await oeffnen(SvgZugangsArt.svgCloud);
    expect(find.text(SvgCloudTexte.zugangTitelSvgCloud), findsOneWidget);
    expect(find.text(SvgCloudTexte.adressVorgabe), findsOneWidget);
    expect(find.textContaining('svgcloud.de öffnen'), findsOneWidget);
    // Dialog schließen – sonst bleibt er beim nächsten pumpWidget offen
    await t.tap(find.text('Abbrechen'));
    await t.pumpAndSettle();
    expect(find.text(SvgCloudTexte.zugangTitelSvgCloud), findsNothing);

    await oeffnen(SvgZugangsArt.nas, adresse: 'https://svgcloud.de/webdav/club-38');
    expect(find.text(SvgCloudTexte.zugangTitelNas), findsOneWidget);
    expect(find.text('https://svgcloud.de/webdav/club-38'), findsNothing, reason: 'SVGCloud-Zugang gilt nicht für die NAS');
    expect(find.textContaining('svgcloud.de öffnen'), findsNothing);
    expect(find.text(SvgCloudTexte.adressSvgCloud), findsNothing);
  });
}
