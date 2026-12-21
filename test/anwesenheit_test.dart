import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

void main() {
  testWidgets('Anwesenheit: Zeilen nur mit anderen Geräten', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SvgAnwesenheitsZeile(andere: []))));
    expect(find.byType(Text), findsNothing);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SvgAnwesenheitsZeile(andere: [
          SvgAnwesend('Frank (iPad) – Gartenbegehung: arbeitet gerade', arbeitet: true),
          SvgAnwesend('Petra (PC) – Kassenbuch: offen, letzte Eingabe vor 25 Min.', arbeitet: false),
        ]),
      ),
    ));
    expect(find.textContaining('arbeitet gerade'), findsOneWidget);
    expect(find.textContaining('vor 25 Min.'), findsOneWidget);
  });

  testWidgets('Eingabemelder meldet Tippen und lässt es durch', (tester) async {
    var meldungen = 0;
    var gedrueckt = 0;
    await tester.pumpWidget(MaterialApp(
      home: SvgEingabeMelder(
        onEingabe: () => meldungen++,
        child: Scaffold(body: Center(child: TextButton(onPressed: () => gedrueckt++, child: const Text('Los')))),
      ),
    ));
    await tester.tap(find.text('Los'));
    await tester.pump();
    expect(meldungen, 1);
    expect(gedrueckt, 1);
  });
}
