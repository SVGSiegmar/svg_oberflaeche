import 'package:flutter/material.dart';

import 'farben.dart';

/// Art eines Speicherorts – entscheidet über die Marke in [SvgSpeicherorte]
/// (ab 0.17.0, 26.12.2026).
enum SvgSpeicherArt {
  /// Im gemeinsamen Datenordner: auf allen Geräten, in der Gesamtsicherung.
  datenordner('im Datenordner · in der Gesamtsicherung', Icons.cloud_done_outlined, SvgFarben.erfolg, SvgFarben.einnahmeZart),

  /// Vereinsdaten nur auf diesem Gerät („Nur auf diesem Gerät“ oder eine
  /// Lücke, die noch geschlossen werden muss).
  nurGeraet('nur auf diesem Gerät · nicht in der Gesamtsicherung', Icons.phone_iphone, SvgFarben.hinweisText, SvgFarben.hinweisZart),

  /// Gewollt lokal: Zwischenspeicher, Einstellungen, Downloads, Exporte.
  lokal('auf diesem Gerät (Zwischenspeicher/Ausgabe)', Icons.folder_outlined, SvgFarben.textGedaempft, SvgFarben.tabellenKopf),

  /// Wird nicht verwendet (z. B. lokaler Datenordner, wenn WebDAV aktiv ist).
  nichtVerwendet('nicht verwendet', Icons.remove_circle_outline, SvgFarben.textGedaempft, SvgFarben.tabellenKopf);

  const SvgSpeicherArt(this.marke, this.symbol, this.farbe, this.hintergrund);
  final String marke;
  final IconData symbol;
  final Color farbe;
  final Color hintergrund;
}

/// Eine Zeile in [SvgSpeicherorte].
class SvgSpeicherort {
  const SvgSpeicherort({
    required this.titel,
    required this.ort,
    required this.art,
    this.oeffnen,
    this.hinweis,
  });

  /// Einheitliche Begriffe in allen Apps, siehe [SvgSpeicherortTexte].
  final String titel;

  /// Pfad oder „WebDAV › belege“.
  final String ort;
  final SvgSpeicherArt art;

  /// Ordner im Finder/Explorer öffnen; null = kein Knopf (z. B. WebDAV).
  final VoidCallback? oeffnen;

  /// Zusätzliche Zeile, z. B. „3 Dateien warten auf das Hochladen“.
  final String? hinweis;
}

/// Einheitliche Bezeichnungen für die Zeilen der Speicherorte.
class SvgSpeicherortTexte {
  SvgSpeicherortTexte._();
  static const String titel = 'Speicherorte';
  static const String untertitel = 'Wo die Daten dieser App liegen';
  static const String datenordner = 'Gemeinsamer Datenordner';
  static const String datenbereich = 'Datenbereich der App';
  static const String zwischenspeicher = 'Zwischenspeicher';
  static const String sicherungen = 'Sicherungen';
  static const String vorlagen = 'Vorlagen';
  static const String dokumente = 'Dokumente der Parzellen';
  static const String belege = 'Belege';
  static const String rechnungen = 'Rechnungen';
  static const String protokolle = 'Protokolle';
  static const String ausgaben = 'Ausdrucke und Exporte';
  static const String downloads = 'Downloads';
  static const String logos = 'Vereinslogo';

  static const String erklaerung =
      'Grün: liegt im gemeinsamen Datenordner – auf allen Geräten sichtbar und in der Gesamtsicherung. '
      'Orange: liegt nur auf diesem Gerät und fehlt in der Gesamtsicherung. '
      'Grau: Zwischenspeicher und Ausgaben, die nicht gesichert werden müssen.';
}

/// Einheitliche Anzeige „Speicherorte“ für alle Apps (ab 0.17.0). Die App
/// liefert die Zeilen; die Anzeige ordnet sie (erst Datenordner, dann nur
/// auf dem Gerät, dann Zwischenspeicher) und zeigt je Zeile eine Marke.
/// Auf schmalen Geräten steht der Ort unter dem Titel.
class SvgSpeicherorte extends StatelessWidget {
  const SvgSpeicherorte({super.key, required this.orte, this.mitErklaerung = true});

  final List<SvgSpeicherort> orte;
  final bool mitErklaerung;

  @override
  Widget build(BuildContext context) {
    final sortiert = [...orte]..sort((a, b) => a.art.index.compareTo(b.art.index));
    final luecken = orte.where((o) => o.art == SvgSpeicherArt.nurGeraet).length;
    return LayoutBuilder(builder: (context, c) {
      final schmal = c.maxWidth < 640;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (mitErklaerung)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(SvgSpeicherortTexte.erklaerung,
                style: const TextStyle(fontSize: 12.5, color: SvgFarben.textGedaempft)),
          ),
        if (luecken > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: SvgFarben.hinweisZart, borderRadius: BorderRadius.circular(8)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.warning_amber_rounded, color: SvgFarben.warnungOrange, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                    luecken == 1
                        ? 'Ein Bereich liegt nur auf diesem Gerät. Er fehlt auf den anderen Geräten und in der Gesamtsicherung.'
                        : '$luecken Bereiche liegen nur auf diesem Gerät. Sie fehlen auf den anderen Geräten und in der Gesamtsicherung.',
                    style: const TextStyle(color: SvgFarben.hinweisText)),
              ),
            ]),
          ),
        for (final o in sortiert) _zeile(o, schmal),
      ]);
    });
  }

  Widget _zeile(SvgSpeicherort o, bool schmal) {
    final marke = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: o.art.hintergrund, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(o.art.symbol, size: 14, color: o.art.farbe),
        const SizedBox(width: 4),
        Flexible(child: Text(o.art.marke, style: TextStyle(fontSize: 11.5, color: o.art.farbe, fontWeight: FontWeight.w600))),
      ]),
    );
    final ort = SelectableText(o.ort, style: const TextStyle(fontSize: 13));
    final titel = Text(o.titel, style: const TextStyle(fontWeight: FontWeight.w600));
    final knopf = o.oeffnen == null
        ? const SizedBox(width: 40)
        : IconButton(tooltip: 'Ordner öffnen', icon: const Icon(Icons.folder_open_outlined), onPressed: o.oeffnen);
    final hinweis = o.hinweis == null
        ? null
        : Text(o.hinweis!, style: const TextStyle(fontSize: 12, color: SvgFarben.hinweisText));
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: SvgFarben.rahmen))),
      child: schmal
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  titel,
                  const SizedBox(height: 2),
                  ort,
                  const SizedBox(height: 4),
                  marke,
                  if (hinweis != null) ...[const SizedBox(height: 2), hinweis],
                ]),
              ),
              knopf,
            ])
          : Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              SizedBox(width: 210, child: titel),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ort,
                  const SizedBox(height: 4),
                  marke,
                  if (hinweis != null) ...[const SizedBox(height: 2), hinweis],
                ]),
              ),
              knopf,
            ]),
    );
  }
}
