import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

Widget _leiste({required bool kompakt, String name = 'Siegmar'}) => MaterialApp(
      home: Scaffold(
        body: Row(children: [
          SvgSeitenleiste(
            appName: 'Kassenbuch',
            appSymbol: const Icon(Icons.book),
            menue: [
              SvgSeitenleistenEintrag(
                titel: 'Journal',
                symbol: Icons.list_alt_outlined,
                gewaehlt: true,
                onTap: () {},
              ),
            ],
            onHandbuch: () {},
            onNutzungsbedingungen: () {},
            benutzerName: name,
            verein: 'KGV Sonnenblume',
            verbandLogo: const Icon(Icons.eco),
            version: '8.4.1 (5)',
            programmStand: '05.12.2026 14:00',
            kompakt: kompakt,
          ),
          const Expanded(child: SizedBox()),
        ]),
      ),
    );

void main() {
  testWidgets('Breite Seitenleiste: Kopf, Menü, Links, Benutzer, Verband',
      (tester) async {
    await tester.pumpWidget(_leiste(kompakt: false));
    expect(find.text('Kassenbuch'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('Handbuch'), findsOneWidget);
    expect(find.text('Nutzungsbedingungen'), findsOneWidget);
    expect(find.text('Siegmar'), findsOneWidget);
    expect(find.text('KGV Sonnenblume'), findsOneWidget);
    expect(find.text(SvgSeitenleiste.svgRechteinhaber), findsOneWidget);
    expect(find.textContaining('Version 8.4.1 (Build 5)'), findsOneWidget);
  });

  testWidgets('Ohne Namen erscheint der Hinweis', (tester) async {
    await tester.pumpWidget(_leiste(kompakt: false, name: ''));
    expect(find.text('Mein Name nicht eingetragen'), findsOneWidget);
  });

  testWidgets('Schmale Seitenleiste zeigt nur Symbole', (tester) async {
    await tester.pumpWidget(_leiste(kompakt: true));
    expect(find.text('Journal'), findsNothing);
    expect(find.byIcon(Icons.policy_outlined), findsOneWidget);
  });

  test('Version wird einheitlich geschrieben', () {
    expect(SvgSeitenleiste.versionEinheitlich('8.5.0 (32)'), '8.5.0 (Build 32)');
    expect(SvgSeitenleiste.versionEinheitlich('3.2.0 (Build 34)'), '3.2.0 (Build 34)');
    expect(SvgSeitenleiste.versionEinheitlich('8.4.1'), '8.4.1');
  });

  testWidgets('Kopfzeile: Speicherort, Knöpfe, Schriftgröße', (tester) async {
    double? gewaehlt;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SvgKopfzeile(
          speicherort: const Text('Cloud 113'),
          aktionen: [IconButton(onPressed: () {}, icon: const Icon(Icons.picture_as_pdf))],
          schriftFaktor: 1.2,
          onSchriftFaktor: (f) => gewaehlt = f,
        ),
      ),
    ));
    expect(find.text('Cloud 113'), findsOneWidget);
    expect(find.text('120 %'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.text_fields));
    await tester.pumpAndSettle();
    await tester.tap(find.text('100 % (normal)'));
    await tester.pumpAndSettle();
    expect(gewaehlt, 1.0);
  });
}
