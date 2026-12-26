/// Gemeinsame Oberfläche der SVG-Apps (Kleingartenverwaltung, Gartenvergabe,
/// Gartenbegehung, Kassenbuch).
///
/// Grundregel: rund = Aktion (Schaltfläche), eckig = Eingabe (Feld, Auswahl).
/// Jede App bleibt für sich lauffähig – der Baustein wird beim Bauen fest
/// eingebunden.
library;

export 'src/anwesenheit.dart';
export 'src/benutzerverwaltung.dart';
export 'src/datensatz_konflikte.dart';
export 'src/einstellungen.dart';
export 'src/farben.dart';
export 'src/freischaltung_dialog.dart';
export 'src/handbuch.dart';
export 'src/kopfzeile.dart';
export 'src/liste.dart';
export 'src/meldungen.dart';
export 'src/seitenleiste.dart';
export 'src/sortierung.dart';
export 'src/speicherorte.dart';
export 'src/svgcloud_dialoge.dart';
export 'src/tabelle.dart';
export 'src/thema.dart';
export 'src/verbindung.dart';
export 'src/vereinsdaten_abgleich.dart';
