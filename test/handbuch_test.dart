import 'package:flutter_test/flutter_test.dart';
import 'package:svg_oberflaeche/svg_oberflaeche.dart';

void main() {
  const text = '# Titel\n[WA] - Windows: Pfad eintippen\n[AP] - Mac: Ordner auswählen\n- für alle\nAuch unter Android so.';
  test('Windows/Android-Fassung', () {
    final z = SvgHandbuchSeite.zeilenFuer(text, apple: false);
    expect(z, ['# Titel', '- Windows: Pfad eintippen', '- für alle', 'Auch unter Android so.']);
  });
  test('Apple-Fassung ohne andere Plattformen', () {
    final z = SvgHandbuchSeite.zeilenFuer(text, apple: true);
    expect(z, ['# Titel', '- Mac: Ordner auswählen', '- für alle']);
  });
}
