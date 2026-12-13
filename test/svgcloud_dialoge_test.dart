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
}
