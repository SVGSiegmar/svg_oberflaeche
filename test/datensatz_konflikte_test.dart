import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

const _garten = SvgKonfliktAnzeige(
  ort: 'gaerten/12',
  titel: 'Garten 12',
  wer: 'Frank (iPad) am 21.12.2026 um 15:10',
  felder: [(feld: 'Pachtfläche', andere: '310', meine: '320,5')],
);
const _mitglied = SvgKonfliktAnzeige(
  ort: 'mitglieder/17',
  titel: 'Mitglied Meier, Karl (Nr. 17)',
  hinweis: 'Der Datensatz wurde inzwischen gelöscht, hier aber geändert.',
  felder: [(feld: 'Ganzer Datensatz', andere: '(gelöscht)', meine: '{"id":17}')],
);

Future<Future<Map<String, bool>?> Function()> _oeffnen(WidgetTester t, List<SvgKonfliktAnzeige> k) async {
  Map<String, bool>? ergebnis;
  var fertig = false;
  await t.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (c) => TextButton(
          onPressed: () async {
            ergebnis = await zeigeDatensatzKonflikte(c, konflikte: k);
            fertig = true;
          },
          child: const Text('los'),
        ),
      ),
    ),
  ));
  return () async => fertig ? ergebnis : throw StateError('Dialog noch offen');
}

void main() {
  testWidgets('zeigt Titel, wer, Feld mit beiden Werten; Vorauswahl andere Fassung', (t) async {
    t.view.physicalSize = const Size(1400, 1200);
    addTearDown(t.view.resetPhysicalSize);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetDevicePixelRatio);
    final ergebnis = await _oeffnen(t, [_garten]);
    await t.pump();
    await t.tap(find.text('los'));
    await t.pumpAndSettle();
    expect(find.text(SvgKonfliktTexte.titel), findsOneWidget);
    expect(find.text('Garten 12'), findsOneWidget);
    expect(find.text('Gespeichert von Frank (iPad) am 21.12.2026 um 15:10'), findsOneWidget);
    expect(find.text('Pachtfläche'), findsOneWidget);
    expect(find.text('310'), findsOneWidget);
    expect(find.text('320,5'), findsOneWidget);
    expect(find.text(SvgKonfliktTexte.alleMeine), findsNothing, reason: 'nur bei mehreren');
    await t.tap(find.text(SvgKonfliktTexte.uebernehmen));
    await t.pumpAndSettle();
    expect(await ergebnis(), {'gaerten/12': false});
  });

  testWidgets('je Datensatz wählen und „Alle: meine Fassung“', (t) async {
    t.view.physicalSize = const Size(1400, 1600);
    addTearDown(t.view.resetPhysicalSize);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetDevicePixelRatio);
    final ergebnis = await _oeffnen(t, [_garten, _mitglied]);
    await t.pump();
    await t.tap(find.text('los'));
    await t.pumpAndSettle();
    expect(find.textContaining('2 Datensätze'), findsOneWidget);
    expect(find.text(_mitglied.hinweis), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('gaerten/12|meine')));
    await t.pump();
    await t.tap(find.text(SvgKonfliktTexte.uebernehmen));
    await t.pumpAndSettle();
    expect(await ergebnis(), {'gaerten/12': true, 'mitglieder/17': false});
  });

  testWidgets('„Alle: meine Fassung“ und „Später“', (t) async {
    t.view.physicalSize = const Size(1400, 1600);
    addTearDown(t.view.resetPhysicalSize);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetDevicePixelRatio);
    var ergebnis = await _oeffnen(t, [_garten, _mitglied]);
    await t.pump();
    await t.tap(find.text('los'));
    await t.pumpAndSettle();
    await t.tap(find.text(SvgKonfliktTexte.alleMeine));
    await t.pump();
    await t.tap(find.text(SvgKonfliktTexte.uebernehmen));
    await t.pumpAndSettle();
    expect(await ergebnis(), {'gaerten/12': true, 'mitglieder/17': true});

    ergebnis = await _oeffnen(t, [_garten]);
    await t.pump();
    await t.tap(find.text('los'));
    await t.pumpAndSettle();
    await t.tap(find.text(SvgKonfliktTexte.spaeter));
    await t.pumpAndSettle();
    expect(await ergebnis(), isNull);
  });
  testWidgets('schmales Fenster (iPhone hochkant): nichts läuft über', (t) async {
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetDevicePixelRatio);
    final ergebnis = await _oeffnen(t, [_garten, _mitglied]);
    await t.pump();
    await t.tap(find.text('los'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.ensureVisible(find.text(SvgKonfliktTexte.uebernehmen));
    await t.tap(find.text(SvgKonfliktTexte.uebernehmen));
    await t.pumpAndSettle();
    expect(await ergebnis(), {'gaerten/12': false, 'mitglieder/17': false});
  });
}
