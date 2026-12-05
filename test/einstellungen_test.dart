import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

Widget _seite() => MaterialApp(
      home: Scaffold(
        body: SvgEinstellungenSeite(
          titel: 'Einstellungen',
          untertitel: 'Test',
          speicherSchluessel: 'test',
          bereiche: const [
            SvgEinstellungsBereich(
                id: 'verein',
                titel: 'Vereinsdaten',
                untertitel: 'u',
                symbol: Icons.home,
                inhalt: Text('Inhalt Verein')),
            SvgEinstellungsBereich(
                id: 'ordner',
                titel: 'Ordnerwahl',
                untertitel: 'u',
                symbol: Icons.folder,
                inhalt: Text('Inhalt Ordner')),
          ],
        ),
      ),
    );

void main() {
  testWidgets('beim ersten Aufruf alles offen, Zuklappen wird gemerkt',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_seite());
    await tester.pumpAndSettle();
    expect(find.text('Inhalt Verein'), findsOneWidget);
    expect(find.text('Inhalt Ordner'), findsOneWidget);

    await tester.tap(find.text('Vereinsdaten').last);
    await tester.pumpAndSettle();
    expect(find.text('Inhalt Verein'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_seite());
    await tester.pumpAndSettle();
    expect(find.text('Inhalt Verein'), findsNothing);
    expect(find.text('Inhalt Ordner'), findsOneWidget);

    // Sprungknopf öffnet den Bereich wieder
    await tester.tap(find.widgetWithText(ActionChip, 'Vereinsdaten'));
    await tester.pumpAndSettle();
    expect(find.text('Inhalt Verein'), findsOneWidget);
  });
}
