import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

Widget _seite() => MaterialApp(
      home: Scaffold(
        body: SvgEinstellungenSeite(
          titel: 'Einstellungen',
          untertitel: 'Test',
          speicherSchluessel: 'gruppen',
          bereiche: const [
            // absichtlich durcheinander: die Seite ordnet nach Gruppe
            SvgEinstellungsBereich(
                id: 'sicherung', titel: 'Gesamtsicherung', untertitel: 'u', symbol: Icons.backup,
                inhalt: Text('Inhalt Sicherung'), gruppe: SvgEinstellungsGruppe.sicherung),
            SvgEinstellungsBereich(
                id: 'post', titel: 'Postausgang', untertitel: 'E-Mail des Vereins', symbol: Icons.mail,
                inhalt: Text('Inhalt Post'), gruppe: SvgEinstellungsGruppe.verein, stichworte: ['SMTP']),
            SvgEinstellungsBereich(
                id: 'name', titel: 'Mein Name', untertitel: 'u', symbol: Icons.person,
                inhalt: Text('Inhalt Name'), gruppe: SvgEinstellungsGruppe.geraet, stichworte: ['Schriftgröße']),
          ],
        ),
      ),
    );

void main() {
  testWidgets('Gruppen in fester Reihenfolge', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_seite());
    await tester.pumpAndSettle();
    final geraet = tester.getTopLeft(find.text('Dieses Gerät')).dy;
    final verein = tester.getTopLeft(find.text('Verein')).dy;
    final sicherung = tester.getTopLeft(find.text('Sicherung und Wartung')).dy;
    expect(geraet < verein && verein < sicherung, isTrue);
  });

  testWidgets('Suche findet über Stichworte und öffnet den Treffer', (tester) async {
    SharedPreferences.setMockInitialValues({'einstellungen_zu_gruppen': ['post']});
    await tester.pumpWidget(_seite());
    await tester.pumpAndSettle();
    expect(find.text('Inhalt Post'), findsNothing); // zugeklappt gemerkt
    await tester.enterText(find.byType(TextField), 'smtp');
    await tester.pumpAndSettle();
    expect(find.text('Inhalt Post'), findsOneWidget);
    expect(find.text('Inhalt Name'), findsNothing);
    expect(find.text('Dieses Gerät'), findsNothing);
    await tester.enterText(find.byType(TextField), 'gibtsnicht');
    await tester.pumpAndSettle();
    expect(find.text('Keine Einstellung gefunden.'), findsOneWidget);
  });

  testWidgets('Speicherorte: Lückenhinweis und schmale Ansicht ohne Überlauf', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: SvgSpeicherorte(orte: [
            SvgSpeicherort(titel: SvgSpeicherortTexte.belege, ort: '/var/mobile/Containers/Data/Application/79B75DE4-699E-43A3-BDC6-A56DF747A8D7/Documents/KGV-Kassenbuch-Daten/belege', art: SvgSpeicherArt.nurGeraet),
            SvgSpeicherort(titel: SvgSpeicherortTexte.datenordner, ort: 'WebDAV › Cloud 113/113', art: SvgSpeicherArt.datenordner),
            SvgSpeicherort(titel: SvgSpeicherortTexte.zwischenspeicher, ort: '/var/mobile/…/svgcloud', art: SvgSpeicherArt.lokal),
          ]),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Ein Bereich liegt nur auf diesem Gerät'), findsOneWidget);
    // Datenordner steht vor den Belegen
    expect(tester.getTopLeft(find.text(SvgSpeicherortTexte.datenordner)).dy <
        tester.getTopLeft(find.text(SvgSpeicherortTexte.belege)).dy, isTrue);
  });
}
