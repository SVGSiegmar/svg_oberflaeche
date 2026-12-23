import 'package:flutter/material.dart';

import 'farben.dart';
import 'meldungen.dart';

/// Ein Benutzer für [SvgBenutzerVerwaltung].
///
/// [rechte] enthält die Rechte dieser App in der Form `<bereich>.sehen` und
/// `<bereich>.aendern` (wie in daten/benutzer.json).
class SvgBenutzerZeile {
  const SvgBenutzerZeile({
    required this.id,
    required this.name,
    this.email = '',
    this.aktiv = true,
    this.admin = false,
    this.rechte = const {},
    this.ich = false,
  });

  final String id;
  final String name;
  final String email;
  final bool aktiv;
  final bool admin;
  final Set<String> rechte;

  /// Der angemeldete Benutzer selbst.
  final bool ich;

  bool sieht(String bereich) => rechte.contains('$bereich.sehen');
  bool aendert(String bereich) =>
      sieht(bereich) && rechte.contains('$bereich.aendern');
}

/// Feste Texte der Benutzerverwaltung (in allen Apps gleich).
class SvgBenutzerTexte {
  SvgBenutzerTexte._();

  static const String titel = 'Benutzer und Rechte';

  static String anmeldung(String andereApp) =>
      'Die App startet ohne Anmeldung. Ist die Anmeldung eingeschaltet, fragt '
      'sie beim Start nach Benutzername oder E-Mail und Passwort und sperrt sich '
      'nach der eingestellten Zeit ohne Eingabe. Das gilt für alle Geräte mit '
      'diesem Datenordner und auch für $andereApp.';

  static const String anmeldungUnmoeglich =
      'Erst möglich, wenn ein Administrator mit E-Mail-Adresse angelegt ist.';

  /// Hinweis zum vergessenen Passwort (Festlegung 17.12.2026).
  static const String passwortVergessen =
      'Passwort vergessen: Ist der Postausgang eingerichtet, schickt die App '
      'einen Code an die E-Mail-Adresse des Benutzers. Sonst setzt ein '
      'Administrator des Vereins das Passwort hier zurück (Schlüssel-Symbol). '
      'Hat kein Administrator des Vereins mehr Zugang, muss ein Administrator '
      'des Stadtverbands das Passwort zurücksetzen: auf der Anmeldeseite '
      '„Zugang freischalten lassen“ wählen und den Anfragecode an den '
      'Stadtverband geben.';

  static const String postausgangTitel =
      'Postausgang des Vereins (für „Passwort vergessen“)';
  static const String postausgangFehlt =
      'Noch nicht eingerichtet – ohne Postausgang setzt ein Administrator '
      'vergessene Passwörter zurück.';
  static const String adminAlles =
      'Administrator hat automatisch Zugriff auf alle Bereiche mit Schreibrecht.';
  static const String nurAdmin =
      'Benutzer und Rechte verwaltet ein Administrator.';
}

/// Einheitliche Benutzerverwaltung (Einstellungen › Mein Name und Benutzer)
/// für Kleingartenverwaltung und Kassenbuch (Festlegung 17.12.2026).
///
/// Aufbau wie in der Kleingartenverwaltung: Karte „Anmeldung“, Hinweis
/// „Passwort vergessen“, Karte „Postausgang“, „Benutzer anlegen“, je Benutzer
/// eine Karte mit Schaltern „freigegeben“ und „Admin“, Knöpfen für E-Mail,
/// Passwort und Löschen und (ohne Admin) der aufklappbaren Tabelle
/// „sichtbar“/„schreiben“ je Bereich. Kein Fenster für die Rechte.
///
/// Die Daten liegen in der App; der Baustein zeigt nur an und meldet jede
/// Änderung über die Rückrufe. Rückgabe `null` = in Ordnung, sonst Fehlertext.
class SvgBenutzerVerwaltung extends StatelessWidget {
  const SvgBenutzerVerwaltung({
    super.key,
    required this.benutzer,
    required this.bereiche,
    required this.andereApp,
    required this.anmeldungAn,
    required this.anmeldungMoeglich,
    required this.onAnmeldung,
    required this.postausgangEingerichtet,
    required this.postausgangText,
    required this.onPostausgang,
    required this.onAnlegen,
    required this.onFreigeben,
    required this.onAdmin,
    required this.onEmail,
    required this.onPasswort,
    required this.onLoeschen,
    required this.onRecht,
    this.sperreMinuten,
    this.sperreAuswahl = const [5, 10, 15, 30, 60],
    this.onSperreMinuten,
    this.sperreText = 'Automatisch sperren nach',
    this.darfVerwalten = true,
    this.anzahlText = '',
    this.fehler = '',
  });

  final List<SvgBenutzerZeile> benutzer;

  /// Bereiche dieser App: Schlüssel → Anzeige (Reihenfolge = Tabelle).
  final Map<String, String> bereiche;

  /// Die andere App mit denselben Konten, z. B. „das Kassenbuch“.
  final String andereApp;

  final bool anmeldungAn;
  final bool anmeldungMoeglich;
  final Future<String?> Function(bool an) onAnmeldung;

  final int? sperreMinuten;
  final List<int> sperreAuswahl;
  final Future<void> Function(int minuten)? onSperreMinuten;

  /// Beschriftung vor der Auswahl, z. B. „Automatisch abmelden nach“.
  final String sperreText;

  final bool postausgangEingerichtet;
  final String postausgangText;
  final VoidCallback onPostausgang;

  final VoidCallback onAnlegen;
  final Future<String?> Function(String id, bool freigegeben) onFreigeben;
  final Future<String?> Function(String id, bool admin) onAdmin;
  final void Function(String id) onEmail;
  final void Function(String id) onPasswort;
  final Future<String?> Function(String id) onLoeschen;
  final Future<String?> Function(
      String id, String bereich, bool sehen, bool aendern) onRecht;

  /// Nur Administratoren (bzw. ohne Anmeldung jeder) verwalten Benutzer.
  final bool darfVerwalten;
  final String anzahlText;
  final String fehler;

  Future<void> _melden(BuildContext context, Future<String?> f) async {
    final grund = await f;
    if (grund != null && context.mounted) {
      zeigeSnackBar(context, SnackBar(content: Text(grund)), istFehler: true);
    }
  }

  static String _minuten(int m) =>
      m < 60 ? '$m Minuten' : (m == 60 ? '1 Stunde' : '${m ~/ 60} Stunden');

  @override
  Widget build(BuildContext context) {
    if (!darfVerwalten) {
      return const Text(SvgBenutzerTexte.nurAdmin,
          style: TextStyle(color: SvgFarben.textGedaempft));
    }
    final sperre = sperreMinuten == null
        ? null
        : (sperreAuswahl.contains(sperreMinuten)
            ? sperreMinuten
            : sperreAuswahl.first);
    final ValueChanged<bool>? umschalten = (!anmeldungAn && !anmeldungMoeglich)
      ? null
      : (wert) async {
          if (wert) {
            final ok = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (dc) => AlertDialog(
                title: const Text('Anmeldung einschalten?'),
                content: Text(
                    'Danach meldet sich jeder mit seinem eigenen Zugang an – auch auf den '
                    'anderen Geräten und in $andereApp. Bitte gleich mit einem '
                    'Administrator-Zugang anmelden.'),
                actions: [
                  TextButton(
                      onPressed: () =>
                          Navigator.of(dc).pop(false),
                      child: const Text('Abbrechen')),
                  FilledButton(
                      onPressed: () =>
                          Navigator.of(dc).pop(true),
                      child: const Text('Einschalten')),
                ],
              ),
            );
            if (ok != true || !context.mounted) return;
          }
          await _melden(context, onAnmeldung(wert));
        };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (anzahlText.isNotEmpty) ...[
          Text(anzahlText),
          const SizedBox(height: 8),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Anmeldung',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(SvgBenutzerTexte.anmeldung(andereApp)),
                LayoutBuilder(builder: (context, c) {
                  const titel = Text('Anmeldung beim Start');
                  final hinweis = Text(anmeldungAn || anmeldungMoeglich
                      ? 'Benutzername oder E-Mail und Passwort'
                      : SvgBenutzerTexte.anmeldungUnmoeglich);
                  // 23.12.2026: sehr schmal (320 Punkt, „Anzeigezoom“) steht
                  // der Schalter unter dem Text statt daneben.
                  if (c.maxWidth < 200) {
                    return MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          DefaultTextStyle.merge(
                              style: const TextStyle(fontSize: 16),
                              child: titel),
                          hinweis,
                          Switch(value: anmeldungAn, onChanged: umschalten),
                        ],
                      ),
                    );
                  }
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: titel,
                    subtitle: hinweis,
                    value: anmeldungAn,
                    onChanged: umschalten,
                  );
                }),
                if (sperre != null)
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(sperreText),
                      DropdownButton<int>(
                        value: sperre,
                        items: [
                          for (final m in sperreAuswahl)
                            DropdownMenuItem(value: m, child: Text(_minuten(m))),
                        ],
                        onChanged: !anmeldungAn || onSperreMinuten == null
                            ? null
                            : (m) async {
                                if (m != null) await onSperreMinuten!(m);
                              },
                      ),
                      const Text('ohne Eingabe (gilt für dieses Gerät)',
                          style: TextStyle(color: SvgFarben.textGedaempft)),
                    ],
                  ),
                if (fehler.isNotEmpty)
                  Text(fehler, style: const TextStyle(color: SvgFarben.gefahr)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SvgFarben.blauZart,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 20, color: SvgFarben.blau),
              SizedBox(width: 8),
              Expanded(child: Text(SvgBenutzerTexte.passwortVergessen)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // 23.12.2026: Auf schmalen Geräten steht „Einrichten“ unter dem Text statt daneben.
        Card(
          child: LayoutBuilder(builder: (context, c) {
            final schmal = c.maxWidth < 480;
            final knopf = OutlinedButton(
                onPressed: onPostausgang, child: const Text('Einrichten'));
            final text = Text(postausgangEingerichtet
                ? postausgangText
                : SvgBenutzerTexte.postausgangFehlt);
            final kachel = ListTile(
              leading: const Icon(Icons.outgoing_mail),
              title: const Text(SvgBenutzerTexte.postausgangTitel),
              subtitle: text,
              trailing: schmal ? null : knopf,
            );
            if (!schmal) return kachel;
            // Eigene Zeile über die ganze Kartenbreite: im Untertitel wäre
            // der Knopf neben dem Symbol eingerückt und bei 320 Punkt zu schmal.
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  kachel,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                        alignment: Alignment.centerRight, child: knopf),
                  ),
                ]);
          }),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: onAnlegen,
            icon: const Icon(Icons.person_add),
            label: Text(benutzer.isEmpty
                ? 'Ersten Benutzer anlegen (Administrator)'
                : 'Benutzer anlegen'),
          ),
        ),
        const SizedBox(height: 12),
        for (final b in benutzer) _karte(context, b),
      ],
    );
  }

  Widget _karte(BuildContext context, SvgBenutzerZeile b) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Icon(b.admin ? Icons.admin_panel_settings : Icons.person),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 180),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(b.ich ? '${b.name} (du)' : b.name,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(
                            b.email.trim().isEmpty
                                ? 'keine E-Mail-Adresse'
                                : b.email.trim(),
                            style: const TextStyle(
                                fontSize: 12,
                                color: SvgFarben.textGedaempft)),
                      ]),
                ),
                Tooltip(
                  message: b.ich
                      ? 'Den eigenen Zugang kann nur ein anderer Admin sperren.'
                      : '',
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    // 23.12.2026: schmaler Schalter + umbrechbarer Text – bei 320 Punkt lief die Zeile über
                    Switch(
                      value: b.aktiv,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: b.ich
                          ? null
                          : (wert) => _melden(context, onFreigeben(b.id, wert)),
                    ),
                    const Flexible(child: Text('freigegeben')),
                  ]),
                ),
                Tooltip(
                  message: b.ich
                      ? 'Die eigenen Admin-Rechte kann nur ein anderer Admin entziehen.'
                      : '',
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Switch(
                      value: b.admin,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: b.ich
                          ? null
                          : (wert) => _melden(context, onAdmin(b.id, wert)),
                    ),
                    const Text('Admin'),
                  ]),
                ),
                IconButton(
                  tooltip: 'E-Mail-Adresse ändern',
                  onPressed: () => onEmail(b.id),
                  icon: const Icon(Icons.alternate_email),
                ),
                IconButton(
                  tooltip: 'Passwort setzen',
                  onPressed: () => onPasswort(b.id),
                  icon: const Icon(Icons.password),
                ),
                if (!b.ich)
                  IconButton(
                    tooltip: 'Benutzer löschen',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (dc) => AlertDialog(
                          title: const Text('Benutzer löschen?'),
                          content: Text(
                              'Soll „${b.name}“ wirklich gelöscht werden? Das Konto gilt auch für $andereApp. '
                              'Soll es nur vorübergehend gesperrt werden, ist „freigegeben“ ausschalten besser.'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(dc, false),
                                child: const Text('Abbrechen')),
                            FilledButton(
                                style: FilledButton.styleFrom(
                                    backgroundColor: SvgFarben.gefahr),
                                onPressed: () => Navigator.pop(dc, true),
                                child: const Text('Löschen')),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        await _melden(context, onLoeschen(b.id));
                      }
                    },
                  ),
              ],
            ),
            if (!b.admin)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Rechte für Bereiche vergeben',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text(
                    'Aufklappen: Anzeigen und Bearbeiten je Bereich'),
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Bereich')),
                        DataColumn(label: Text('sichtbar')),
                        DataColumn(label: Text('schreiben')),
                      ],
                      rows: [
                        for (final e in bereiche.entries)
                          DataRow(cells: [
                            DataCell(Text(e.value)),
                            DataCell(Checkbox(
                              value: b.sieht(e.key),
                              onChanged: (wert) => _melden(
                                  context,
                                  onRecht(b.id, e.key, wert == true,
                                      wert == true && b.aendert(e.key))),
                            )),
                            DataCell(Checkbox(
                              value: b.aendert(e.key),
                              onChanged: b.sieht(e.key)
                                  ? (wert) => _melden(context,
                                      onRecht(b.id, e.key, true, wert == true))
                                  : null,
                            )),
                          ]),
                      ],
                    ),
                  ),
                ],
              )
            else
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(SvgBenutzerTexte.adminAlles),
              ),
          ],
        ),
      ),
    );
  }
}
