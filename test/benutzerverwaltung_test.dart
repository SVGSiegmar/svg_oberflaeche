import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

void main() {
  Widget app(Widget kind) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: kind)));

  SvgBenutzerVerwaltung verwaltung({
    required List<SvgBenutzerZeile> benutzer,
    required List<String> protokoll,
    bool darf = true,
  }) =>
      SvgBenutzerVerwaltung(
        benutzer: benutzer,
        bereiche: const {'journal': 'Journal', 'buchen': 'Buchen'},
        andereApp: 'die Kleingartenverwaltung',
        anmeldungAn: true,
        anmeldungMoeglich: true,
        onAnmeldung: (an) async => null,
        sperreMinuten: 15,
        onSperreMinuten: (m) async {},
        postausgangEingerichtet: false,
        postausgangText: '',
        onPostausgang: () {},
        onAnlegen: () => protokoll.add('anlegen'),
        onFreigeben: (id, f) async => null,
        onAdmin: (id, a) async => null,
        onEmail: (id) {},
        onPasswort: (id) {},
        onLoeschen: (id) async => null,
        onRecht: (id, bereich, sehen, aendern) async {
          protokoll.add('$id $bereich $sehen $aendern');
          return null;
        },
        darfVerwalten: darf,
      );

  testWidgets('Rechte je Bereich: sichtbar und schreiben ohne Fenster',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final protokoll = <String>[];
    await tester.pumpWidget(app(verwaltung(protokoll: protokoll, benutzer: const [
      SvgBenutzerZeile(id: 'a', name: 'Anna', admin: true, ich: true),
      SvgBenutzerZeile(
          id: 'k', name: 'Kai', rechte: {'journal.sehen'}),
    ])));
    expect(find.text(SvgBenutzerTexte.passwortVergessen), findsOneWidget);
    expect(find.text('Anna (du)'), findsOneWidget);
    expect(find.text(SvgBenutzerTexte.adminAlles), findsOneWidget);
    await tester.tap(find.text('Rechte für Bereiche vergeben'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    final boxen = find.byType(Checkbox);
    expect(boxen, findsNWidgets(4));
    // Journal: schreiben anhaken
    await tester.tap(boxen.at(1));
    await tester.pump();
    // Buchen: schreiben ist gesperrt, solange nicht sichtbar
    expect(tester.widget<Checkbox>(boxen.at(3)).onChanged, isNull);
    await tester.tap(boxen.at(2));
    await tester.pump();
    expect(protokoll, ['k journal true true', 'k buchen true false']);
  });

  testWidgets('Ohne Recht zur Verwaltung nur ein Hinweis', (tester) async {
    await tester.pumpWidget(app(verwaltung(
        protokoll: [], darf: false, benutzer: const [
      SvgBenutzerZeile(id: 'k', name: 'Kai'),
    ])));
    expect(find.text(SvgBenutzerTexte.nurAdmin), findsOneWidget);
    expect(find.text('Kai'), findsNothing);
  });

  // Kartenbreite im Kassenbuch bei 320 Punkt („Anzeigezoom“) und 375 Punkt
  for (final (breite, schalterDarunter) in [(152.0, true), (240.0, false)]) {
    testWidgets('schmal ($breite): Einrichten und Schalter haben Platz',
        (tester) async {
      await tester.pumpWidget(app(Align(
        alignment: Alignment.topLeft,
        // Die Testschrift ist fast doppelt so breit wie die echte
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 0.55,
          minScaleFactor: 0.55,
          child: SizedBox(
              width: breite,
              child: verwaltung(protokoll: [], benutzer: const [])),
        ),
      )));
      final knopf = find.widgetWithText(OutlinedButton, 'Einrichten');
      final text = find.text(SvgBenutzerTexte.postausgangFehlt);
      expect(tester.getTopLeft(knopf).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(text).dy));
      expect(tester.getSize(knopf).width, greaterThan(100));

      final titel = tester.getRect(find.text('Anmeldung beim Start'));
      final schalter = tester.getRect(find.byType(Switch));
      expect(schalter.top >= titel.bottom, schalterDarunter);
      expect(titel.width, greaterThan(100));
      expect(tester.takeException(), isNull);
    });
  }
}
