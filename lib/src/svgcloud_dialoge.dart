import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AutofillHints, TextInput;

/// SVGCloud / WebDAV: Kachel-Texte und Dialoge, in allen vier Apps gleich
/// (13.12.2026). Vorlage: Gartenbegehung (WebDAV mit eigener NAS getestet)
/// und Kleingartenverwaltung (Anmeldung mit Fortschritt und Fehlertext).
///
/// Die Apps liefern nur die Arbeit über Rückrufe (anmelden, Ordner laden,
/// Ordner wählen bzw. anlegen); Texte, Aussehen und Verhalten kommen von hier.
/// Alle Dialoge schließen nicht beim Klick daneben.
class SvgCloudTexte {
  SvgCloudTexte._();

  static const String kachelTitel = 'SVGCloud / WebDAV';
  static const String kachelText =
      'Gemeinsamer Datenordner per WebDAV: die SVGCloud des Stadtverbands (für Vereine ohne eigene NAS, '
      'Gerätezugang auf svgcloud.de › Cloud-Zugänge) oder eine eigene NAS bzw. ein eigener Server.';
  // 23.12.2026: zwei Kacheln statt einer – keine Verwechslung, SVGCloud-Vorgaben bleiben dort
  static const String kachelSvgCloudTitel = 'SVGCloud';
  static const String kachelSvgCloudText =
      'Gemeinsamer Datenbereich beim Stadtverband – für Vereine ohne eigene NAS. '
      'Gerätezugang auf svgcloud.de › Cloud-Zugänge.';
  static const String kachelNasTitel = 'Eigene NAS (WebDAV)';
  static const String kachelNasText =
      'NAS oder Server des Vereins über WebDAV, z. B. Synology mit „WebDAV Server“ (https://…:5006). '
      'Für iPhone, iPad und Android der Weg zur NAS.';
  static const String zugangTitel = 'Gerätezugang (WebDAV)';
  static const String zugangTitelSvgCloud = 'Gerätezugang (SVGCloud)';
  static const String zugangTitelNas = 'Gerätezugang (eigene NAS)';
  static const String adressBeispielNas = 'https://name.myds.me:5006/';
  static const String zugangHinweisNas =
      'Adresse des WebDAV-Dienstes der NAS (https, Anschluss meist 5006) mit Benutzername und Passwort eines '
      'NAS-Kontos. Name und Zertifikat müssen zusammenpassen. Für jedes Gerät einen eigenen Zugang anlegen.';
  static const String adressVorgabe = 'https://svgcloud.de/webdav/club-';
  static const String adressHilfe = 'https://… – bei einer eigenen NAS z. B. https://name.myds.me:5006/';
  static const String adressBeispiel = 'https://name.myds.me:5006/  oder  https://svgcloud.de/webdav/club-…';
  static const String adressSvgCloud = 'SVGCloud-Adresse einsetzen';

  /// 23.12.2026: Ist die Adresse ein Zugang der SVGCloud (svgcloud.de)?
  /// Sonst eigene NAS bzw. eigener Server – für die Anzeige „WebDAV“ statt „SVGCloud“.
  static bool istSvgCloud(String adresse) => Uri.tryParse(adresse.trim())?.host.toLowerCase().endsWith('svgcloud.de') ?? false;

  /// Bezeichnung für Anzeigen: „SVGCloud“ oder „WebDAV“ (eigene NAS).
  static String speicherName(String adresse) => istSvgCloud(adresse) ? 'SVGCloud' : 'WebDAV';
  static const String zugangHinweis =
      'SVGCloud: Die Angaben stehen auf svgcloud.de unter Cloud-Zugänge. Eigene NAS oder eigener Server: '
      'Adresse des WebDAV-Servers (https) mit Benutzername und Passwort; Name und Zertifikat müssen '
      'zusammenpassen. Für jedes Gerät einen eigenen Zugang anlegen.';
  static const String svgcloudSeite = 'https://svgcloud.de';
  static const String ordnerTitel = 'Datenordner wählen';
  static const String ordnerNeu = 'Neuen Ordner anlegen';
  static const String ordnerHoeher = 'Eine Ebene höher';
  static const String ordnerDiesen = 'Diesen Ordner verwenden';
  static const String ordnerOben = 'Laufwerk';
  static const String ordnerLeer = 'Hier gibt es keine weiteren Ordner.';
  static String ordnerBestand(String verein) => verein.isEmpty ? 'Datenbestand' : 'Datenbestand: $verein';
  static const String ordnerOhneBestandTitel = 'Hier liegt kein Datenbestand';
  static String ordnerOhneBestand(String ordner, List<String> darunter) =>
      'Im Ordner „$ordner“ liegt kein Datenbestand. Darunter gibt es einen:\n'
      '${darunter.map((d) => '• $d').join('\n')}\n\n'
      'Für einen neuen, leeren Datenbestand „$ordner“ trotzdem verwenden?';
  static const String mitnehmenTitel = 'Inhalt in die SVGCloud/WebDAV mitnehmen?';
  static String ordnerFrage(String app) =>
      'In welchem Ordner des Laufwerks liegen die Daten? Alle Geräte und Apps des Vereins nutzen denselben '
      'Ordner (wie in der ${app == 'Kleingartenverwaltung' ? 'Gartenvergabe' : 'Kleingartenverwaltung'}). '
      'Für einen neuen Datenbestand einen neuen Ordner anlegen.';
  static String mitnehmenText(String von) =>
      'Sollen die Daten, Rechnungen und Dokumente aus\n$von\nin die SVGCloud/WebDAV kopiert werden? '
      'Der bisherige Ordner bleibt unverändert. Dateien, die es dort schon gibt, werden nicht überschrieben.';
}

/// Ein Ordner im WebDAV-Laufwerk.
typedef SvgCloudOrdner = ({String name, DateTime? geaendert});

/// 22.12.2026: Ein Ordner in der Ordnerwahl mit Unterordnern.
/// [pfad] relativ zur Adresse (für `waehlen`), [datenbestand] = enthält `daten/`,
/// [verein] = Name aus `daten/verein.json`, [unterordner] = weitere Ordner darin.
typedef SvgCloudOrdnerEintrag = ({
  String pfad,
  String name,
  DateTime? geaendert,
  bool datenbestand,
  String verein,
  bool unterordner,
});

String _datum(DateTime d) {
  final l = d.toLocal();
  String z(int v) => v.toString().padLeft(2, '0');
  return '${z(l.day)}.${z(l.month)}.${l.year}';
}

/// 23.12.2026: Wofür der Gerätezugang ist – bestimmt Titel, Vorgabe und Hinweise.
enum SvgZugangsArt {
  /// SVGCloud des Stadtverbands: Adresse vorgegeben, Verweis auf svgcloud.de.
  svgCloud,

  /// Eigene NAS bzw. eigener Server: Adresse leer, kein Verweis auf die SVGCloud.
  nas,

  /// Wie bis 0.15.0 (eine Kachel für beides).
  offen,
}

/// Dialog „Gerätezugang (WebDAV)“. [anmelden] prüft die Angaben und liefert
/// null (angemeldet) oder einen Fehlertext, der im Dialog stehen bleibt.
/// [svgcloudOeffnen] öffnet svgcloud.de (die App hat url_launcher).
/// Liefert true, wenn die Anmeldung geklappt hat.
Future<bool> zeigeSvgGeraetezugang(
  BuildContext context, {
  String adresse = '',
  String benutzer = '',
  required Future<String?> Function(String adresse, String benutzer, String passwort) anmelden,
  VoidCallback? svgcloudOeffnen,
  SvgZugangsArt art = SvgZugangsArt.offen,
}) async {
  // Ein gespeicherter Zugang der anderen Art gilt nicht als Vorgabe.
  var gegeben = adresse.trim() == SvgCloudTexte.adressVorgabe ? '' : adresse.trim();
  if (art == SvgZugangsArt.nas && SvgCloudTexte.istSvgCloud(gegeben)) gegeben = '';
  if (art == SvgZugangsArt.svgCloud && gegeben.isNotEmpty && !SvgCloudTexte.istSvgCloud(gegeben)) gegeben = '';
  final ohneBenutzer = gegeben.isEmpty && adresse.trim().isNotEmpty && adresse.trim() != SvgCloudTexte.adressVorgabe;
  // SVGCloud: Adresse vorgegeben; eigene NAS und „offen“: leer mit Beispiel.
  final vorgabe = art == SvgZugangsArt.svgCloud && gegeben.isEmpty ? SvgCloudTexte.adressVorgabe : gegeben;
  final a = TextEditingController(text: vorgabe);
  final titel = switch (art) {
    SvgZugangsArt.svgCloud => SvgCloudTexte.zugangTitelSvgCloud,
    SvgZugangsArt.nas => SvgCloudTexte.zugangTitelNas,
    SvgZugangsArt.offen => SvgCloudTexte.zugangTitel,
  };
  final b = TextEditingController(text: ohneBenutzer ? '' : benutzer);
  final p = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dc) {
      var laeuft = false;
      var verdeckt = true;
      var fehler = '';
      return StatefulBuilder(builder: (dc, setD) {
        Future<void> los() async {
          if (laeuft) return;
          setD(() {
            laeuft = true;
            fehler = '';
          });
          String? m;
          try {
            m = await anmelden(a.text.trim(), b.text.trim(), p.text);
          } catch (e) {
            m = '$e';
          }
          if (!dc.mounted) return;
          if (m == null) {
            // Passwortmanager (Schlüsselbund, 1Password …) bieten das Sichern an
            TextInput.finishAutofillContext(shouldSave: true);
            Navigator.of(dc).pop(true);
          } else {
            setD(() {
              laeuft = false;
              fehler = m!;
            });
          }
        }

        final blau = Theme.of(dc).colorScheme.primary;
        // 23.12.2026: iPhone quer – wenig Höhe (Tastatur!): ohne Symbol, ganzer Dialog scrollt,
        // kein Autofokus, sonst bleibt zwischen Titel und Knöpfen kein Platz für die Felder.
        final niedrig = MediaQuery.of(dc).size.height < 500;
        return AlertDialog(
          scrollable: true,
          insetPadding: niedrig ? const EdgeInsets.symmetric(horizontal: 24, vertical: 8) : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          icon: niedrig ? null : Icon(art == SvgZugangsArt.nas ? Icons.dns_outlined : Icons.cloud_outlined, color: blau, size: 36),
          title: Text(titel),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: AutofillGroup(
               child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextField(
                  controller: a,
                  enabled: !laeuft,
                  autofocus: !niedrig && vorgabe.isEmpty,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: const [AutofillHints.url],
                  decoration: InputDecoration(
                    labelText: 'Verbindungsadresse',
                    hintText: art == SvgZugangsArt.nas ? SvgCloudTexte.adressBeispielNas : SvgCloudTexte.adressBeispiel,
                    helperText: art == SvgZugangsArt.offen ? SvgCloudTexte.adressHilfe : null,
                    helperMaxLines: 2,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (art != SvgZugangsArt.offen) const SizedBox(height: 10),
                if (art == SvgZugangsArt.offen)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: laeuft
                        ? null
                        : () => setD(() {
                              a.text = SvgCloudTexte.adressVorgabe;
                              a.selection = TextSelection.collapsed(offset: a.text.length);
                            }),
                    child: const Text(SvgCloudTexte.adressSvgCloud),
                  ),
                ),
                TextField(
                  controller: b,
                  enabled: !laeuft,
                  autofocus: !niedrig && vorgabe.isNotEmpty,
                  autocorrect: false,
                  enableSuggestions: false,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.username],
                  decoration: const InputDecoration(labelText: 'Benutzername', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: p,
                  enabled: !laeuft,
                  obscureText: verdeckt,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: 'Passwort',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: verdeckt ? 'Passwort anzeigen' : 'Passwort verbergen',
                      icon: Icon(verdeckt ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setD(() => verdeckt = !verdeckt),
                    ),
                  ),
                  onSubmitted: (_) => los(),
                ),
                const SizedBox(height: 8),
                Text(art == SvgZugangsArt.nas ? SvgCloudTexte.zugangHinweisNas : SvgCloudTexte.zugangHinweis,
                    style: const TextStyle(fontSize: 12, color: Colors.black54)),
                if (fehler.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SelectableText(fehler, style: TextStyle(color: Colors.red.shade700)),
                ],
                if (laeuft) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                if (svgcloudOeffnen != null && art != SvgZugangsArt.nas) ...[
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: svgcloudOeffnen,
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('svgcloud.de öffnen (Cloud-Zugänge)'),
                  ),
                ],
              ]),
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: laeuft
                    ? null
                    : () {
                        TextInput.finishAutofillContext(shouldSave: false);
                        Navigator.of(dc).pop(false);
                      },
                child: const Text('Abbrechen')),
            FilledButton(onPressed: laeuft ? null : los, child: const Text('Anmelden')),
          ],
        );
      });
    },
  );
  return ok == true;
}

/// Name für einen neuen Ordner (ohne / \ : * ? " < > |). null = abgebrochen.
Future<String?> zeigeSvgNeuerOrdner(BuildContext context, {String vorschlag = ''}) {
  final ctrl = TextEditingController(text: vorschlag);
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (dc) {
      String? fehler;
      return StatefulBuilder(builder: (dc, setD) {
        void fertig() {
          final n = ctrl.text.trim();
          if (n.isEmpty) {
            setD(() => fehler = 'Bitte einen Namen eingeben.');
          } else if (RegExp(r'[\\/:*?"<>|]').hasMatch(n) || n.startsWith('.')) {
            setD(() => fehler = 'Der Name darf keine Zeichen wie / \\ : * ? " < > | enthalten.');
          } else {
            Navigator.of(dc).pop(n);
          }
        }

        return AlertDialog(
          title: const Text(SvgCloudTexte.ordnerNeu),
          content: SizedBox(
            width: 420,
            child: TextField(
              controller: ctrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Name des Datenordners',
                hintText: 'z. B. Kleingartenverein Sonnenblume',
                errorText: fehler,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => fertig(),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dc).pop(), child: const Text('Abbrechen')),
            FilledButton(onPressed: fertig, child: const Text('Anlegen')),
          ],
        );
      });
    },
  );
}

/// Dialog „Datenordner wählen“: lädt die Ordner über [laden] und meldet die
/// Wahl über [waehlen] (anlegen = neuer Ordner). [waehlen] liefert null
/// (übernommen) oder einen Fehlertext, der im Dialog stehen bleibt.
/// Liefert true, wenn ein Ordner gewählt wurde.
Future<bool> zeigeSvgDatenordnerWahl(
  BuildContext context, {
  required String app,
  required Future<List<SvgCloudOrdner>> Function() laden,
  required Future<String?> Function(String name, bool anlegen) waehlen,
  String aktuell = '',
  String vorschlagNeu = '',
  String Function(Object fehler)? fehlerText,
  Future<List<SvgCloudOrdnerEintrag>> Function(String unter)? ladenUnter,
}) async {
  // 22.12.2026: mit [ladenUnter] kann die Wahl in Unterordner hineingehen
  // (eigene NAS: Freigabe → … → Vereinsordner) und zeigt Datenbestände an.
  if (ladenUnter != null) {
    return _ordnerWahlMitUnterordnern(context,
        app: app, laden: ladenUnter, waehlen: waehlen, aktuell: aktuell, vorschlagNeu: vorschlagNeu, fehlerText: fehlerText);
  }
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dc) {
      List<SvgCloudOrdner>? liste;
      var laeuft = false;
      var gestartet = false;
      var fehler = '';
      return StatefulBuilder(builder: (dc, setD) {
        String text(Object e) => fehlerText?.call(e) ?? '$e';
        if (!gestartet) {
          gestartet = true;
          Future.microtask(() async {
            try {
              final l = await laden();
              if (dc.mounted) setD(() => liste = l);
            } catch (e) {
              if (dc.mounted) {
                setD(() {
                  liste = const [];
                  fehler = text(e);
                });
              }
            }
          });
        }

        Future<void> nehmen(String name, {bool anlegen = false}) async {
          setD(() {
            laeuft = true;
            fehler = '';
          });
          String? m;
          try {
            m = await waehlen(name, anlegen);
          } catch (e) {
            m = text(e);
          }
          if (!dc.mounted) return;
          if (m == null) {
            Navigator.of(dc).pop(true);
          } else {
            setD(() {
              laeuft = false;
              fehler = m!;
            });
          }
        }

        Future<void> neu() async {
          final name = await zeigeSvgNeuerOrdner(dc, vorschlag: vorschlagNeu);
          if (name != null && dc.mounted) await nehmen(name, anlegen: true);
        }

        final l = liste;
        final blau = Theme.of(dc).colorScheme.primary;
        // 23.12.2026: iPhone quer – ohne Symbol und mit niedrigerer Liste (kein scrollable: die ListView verträgt das nicht)
        final niedrig = MediaQuery.of(dc).size.height < 500;
        return AlertDialog(
          insetPadding: niedrig ? const EdgeInsets.symmetric(horizontal: 24, vertical: 8) : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          icon: niedrig ? null : Icon(Icons.folder_shared_outlined, color: blau, size: 36),
          title: const Text(SvgCloudTexte.ordnerTitel),
          content: SizedBox(
            width: 480,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(SvgCloudTexte.ordnerFrage(app)),
              const SizedBox(height: 12),
              if (l == null)
                const LinearProgressIndicator()
              else if (l.isEmpty && fehler.isEmpty)
                const Text('Im Laufwerk gibt es noch keinen Ordner.', style: TextStyle(color: Colors.black54))
              else
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: niedrig ? 140 : 320),
                  child: ListView(shrinkWrap: true, children: [
                    for (final o in l)
                      ListTile(
                        dense: true,
                        enabled: !laeuft,
                        leading: const Icon(Icons.folder_outlined),
                        title: Text(o.name),
                        subtitle: o.geaendert == null ? null : Text('geändert am ${_datum(o.geaendert!)}'),
                        selected: o.name == aktuell,
                        onTap: () => nehmen(o.name),
                      ),
                  ]),
                ),
              if (fehler.isNotEmpty) ...[
                const SizedBox(height: 10),
                SelectableText(fehler, style: TextStyle(color: Colors.red.shade700)),
              ],
              if (laeuft) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ]),
          ),
          actions: [
            TextButton(onPressed: laeuft ? null : () => Navigator.of(dc).pop(false), child: const Text('Abbrechen')),
            OutlinedButton.icon(
              onPressed: laeuft || l == null ? null : neu,
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text(SvgCloudTexte.ordnerNeu),
            ),
          ],
        );
      });
    },
  );
  return ok == true;
}

Future<bool> _ordnerWahlMitUnterordnern(
  BuildContext context, {
  required String app,
  required Future<List<SvgCloudOrdnerEintrag>> Function(String unter) laden,
  required Future<String?> Function(String name, bool anlegen) waehlen,
  required String aktuell,
  required String vorschlagNeu,
  String Function(Object fehler)? fehlerText,
}) async {
  // Start beim übergeordneten Ordner der bisherigen Wahl
  final teileAktuell = aktuell.split('/').where((s) => s.isNotEmpty).toList();
  final startPfad = teileAktuell.length > 1 ? teileAktuell.sublist(0, teileAktuell.length - 1).join('/') : '';
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dc) {
      var pfad = startPfad;
      List<SvgCloudOrdnerEintrag>? liste;
      var laeuft = false;
      var fehler = '';
      var geladenFuer = '\u0000';
      return StatefulBuilder(builder: (dc, setD) {
        String text(Object e) => fehlerText?.call(e) ?? '$e';
        if (geladenFuer != pfad) {
          geladenFuer = pfad;
          final fuer = pfad;
          liste = null;
          Future.microtask(() async {
            try {
              final l = await laden(fuer);
              if (dc.mounted && fuer == pfad) setD(() => liste = l);
            } catch (e) {
              if (dc.mounted && fuer == pfad) {
                setD(() {
                  liste = const [];
                  fehler = text(e);
                });
              }
            }
          });
        }

        void oeffnen(String neu) => setD(() {
              pfad = neu;
              fehler = '';
            });

        Future<void> nehmen(String name, {bool anlegen = false}) async {
          setD(() {
            laeuft = true;
            fehler = '';
          });
          String? m;
          try {
            m = await waehlen(name, anlegen);
          } catch (e) {
            m = text(e);
          }
          if (!dc.mounted) return;
          if (m == null) {
            Navigator.of(dc).pop(true);
          } else {
            setD(() {
              laeuft = false;
              fehler = m!;
            });
          }
        }

        Future<void> diesenNehmen() async {
          final darunter = [
            for (final o in liste ?? const <SvgCloudOrdnerEintrag>[])
              if (o.datenbestand) o.verein.isEmpty ? o.name : '${o.name} (${o.verein})'
          ];
          if (darunter.isNotEmpty) {
            final name = pfad.split('/').last;
            final trotzdem = await showDialog<bool>(
              context: dc,
              builder: (d) => AlertDialog(
                icon: Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800, size: 36),
                title: const Text(SvgCloudTexte.ordnerOhneBestandTitel),
                content: Text(SvgCloudTexte.ordnerOhneBestand(name, darunter)),
                actions: [
                  FilledButton(onPressed: () => Navigator.of(d).pop(false), child: const Text('Abbrechen')),
                  TextButton(onPressed: () => Navigator.of(d).pop(true), child: const Text('Trotzdem verwenden')),
                ],
              ),
            );
            if (trotzdem != true || !dc.mounted) return;
          }
          await nehmen(pfad);
        }

        Future<void> neu() async {
          final name = await zeigeSvgNeuerOrdner(dc, vorschlag: vorschlagNeu);
          if (name != null && dc.mounted) await nehmen(pfad.isEmpty ? name : '$pfad/$name', anlegen: true);
        }

        final l = liste;
        final blau = Theme.of(dc).colorScheme.primary;
        final gruen = Colors.green.shade700;
        final teile = pfad.split('/').where((s) => s.isNotEmpty).toList();
        // 23.12.2026: iPhone quer – ohne Symbol und mit niedrigerer Liste (kein scrollable: die ListView verträgt das nicht)
        final niedrig = MediaQuery.of(dc).size.height < 500;
        return AlertDialog(
          insetPadding: niedrig ? const EdgeInsets.symmetric(horizontal: 24, vertical: 8) : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          icon: niedrig ? null : Icon(Icons.folder_shared_outlined, color: blau, size: 36),
          title: const Text(SvgCloudTexte.ordnerTitel),
          content: SizedBox(
            width: 480,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(SvgCloudTexte.ordnerFrage(app)),
              const SizedBox(height: 12),
              // Pfadleiste: jede Stufe antippbar
              Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                InkWell(
                  onTap: laeuft || teile.isEmpty ? null : () => oeffnen(''),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(SvgCloudTexte.ordnerOben, style: TextStyle(color: blau, fontWeight: FontWeight.w600)),
                  ),
                ),
                for (var i = 0; i < teile.length; i++) ...[
                  const Text('  /  ', style: TextStyle(color: Colors.black45)),
                  InkWell(
                    onTap: laeuft || i == teile.length - 1 ? null : () => oeffnen(teile.sublist(0, i + 1).join('/')),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(teile[i],
                          style: TextStyle(
                              color: i == teile.length - 1 ? null : blau,
                              fontWeight: i == teile.length - 1 ? FontWeight.w700 : FontWeight.w600)),
                    ),
                  ),
                ],
              ]),
              const SizedBox(height: 6),
              if (l == null)
                const LinearProgressIndicator()
              else
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: niedrig ? 140 : 340),
                  child: ListView(shrinkWrap: true, children: [
                    if (teile.isNotEmpty)
                      ListTile(
                        dense: true,
                        enabled: !laeuft,
                        leading: const Icon(Icons.arrow_upward),
                        title: const Text(SvgCloudTexte.ordnerHoeher),
                        onTap: () => oeffnen(teile.sublist(0, teile.length - 1).join('/')),
                      ),
                    if (l.isEmpty && fehler.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(SvgCloudTexte.ordnerLeer, style: TextStyle(color: Colors.black54)),
                      ),
                    for (final o in l)
                      ListTile(
                        dense: true,
                        enabled: !laeuft,
                        selected: o.pfad == aktuell,
                        leading: Icon(o.datenbestand ? Icons.folder_special : Icons.folder_outlined,
                            color: o.datenbestand ? gruen : null),
                        title: Text(o.name),
                        subtitle: Text(
                          [
                            if (o.datenbestand) SvgCloudTexte.ordnerBestand(o.verein),
                            if (o.geaendert != null) 'geändert am ${_datum(o.geaendert!)}',
                          ].join(' · '),
                          style: o.datenbestand ? TextStyle(color: gruen) : null,
                        ),
                        // Datenbestand: antippen = wählen; sonst antippen = hineingehen
                        trailing: o.datenbestand
                            ? (o.unterordner
                                ? IconButton(
                                    tooltip: 'Öffnen',
                                    icon: const Icon(Icons.chevron_right),
                                    onPressed: laeuft ? null : () => oeffnen(o.pfad),
                                  )
                                : const Icon(Icons.check_circle_outline))
                            : const Icon(Icons.chevron_right),
                        onTap: () => o.datenbestand ? nehmen(o.pfad) : oeffnen(o.pfad),
                      ),
                  ]),
                ),
              if (fehler.isNotEmpty) ...[
                const SizedBox(height: 10),
                SelectableText(fehler, style: TextStyle(color: Colors.red.shade700)),
              ],
              if (laeuft) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ]),
          ),
          actions: [
            TextButton(onPressed: laeuft ? null : () => Navigator.of(dc).pop(false), child: const Text('Abbrechen')),
            OutlinedButton.icon(
              onPressed: laeuft || l == null ? null : neu,
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text(SvgCloudTexte.ordnerNeu),
            ),
            if (teile.isNotEmpty)
              FilledButton(
                onPressed: laeuft || l == null ? null : diesenNehmen,
                child: const Text(SvgCloudTexte.ordnerDiesen),
              ),
          ],
        );
      });
    },
  );
  return ok == true;
}

/// Rückfrage „Inhalt in die SVGCloud/WebDAV mitnehmen?“ beim Wechsel aus
/// einem Ordner. true = mitnehmen.
Future<bool> zeigeSvgInhaltMitnehmen(BuildContext context, {required String von}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (d) => AlertDialog(
      title: const Text(SvgCloudTexte.mitnehmenTitel),
      content: Text(SvgCloudTexte.mitnehmenText(von.trim())),
      actions: [
        TextButton(onPressed: () => Navigator.of(d).pop(false), child: const Text('Nein')),
        FilledButton(onPressed: () => Navigator.of(d).pop(true), child: const Text('Mitnehmen')),
      ],
    ),
  );
  return ok == true;
}
