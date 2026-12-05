import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'seitenleiste.dart';

/// Ein aufklappbarer Bereich der Einstellungen.
class SvgEinstellungsBereich {
  const SvgEinstellungsBereich({
    required this.id,
    required this.titel,
    required this.untertitel,
    required this.symbol,
    required this.inhalt,
    this.kurz,
  });

  /// Feste Kennung (für „offen/zu merken“ und Sprünge), z. B. 'verein'.
  final String id;
  final String titel;
  final String untertitel;
  final IconData symbol;
  final Widget inhalt;

  /// Text in der Sprungleiste oben; ohne Angabe der Titel.
  final String? kurz;
}

/// Einheitliche Einstellungsseite aller vier Apps (Festlegung Siegmar,
/// 05.12.2026; Vorbild Kassenbuch):
/// * Kopf mit Titel, Untertitel und optional einer Aktion rechts.
/// * Sprungleiste: je Bereich ein Knopf, der den Bereich öffnet und hinscrollt.
/// * Bereiche als Karten zum Auf- und Zuklappen, Inhalt linksbündig.
/// * Beim ersten Aufruf ist alles aufgeklappt; danach merkt sich das Gerät,
///   welche Bereiche zu sind (je App unter [speicherSchluessel]).
///
/// Reihenfolge der Bereiche in allen Apps: Vereinsdaten (Logo zuerst), Mein
/// Name (und Gerät), Bereiche der App, Sicherungen und Gesamtsicherung,
/// Ordnerwahl, Speicherorte, Datenübernahme aus anderen Programmen.
class SvgEinstellungenSeite extends StatefulWidget {
  const SvgEinstellungenSeite({
    super.key,
    required this.titel,
    required this.untertitel,
    required this.bereiche,
    required this.speicherSchluessel,
    this.aktion,
    this.oeffneBereich,
    this.sprung = 0,
  });

  final String titel;
  final String untertitel;
  final List<SvgEinstellungsBereich> bereiche;

  /// Schlüssel für den gemerkten Zustand, z. B. 'kassenbuch'.
  final String speicherSchluessel;

  /// Rechts im Kopf, z. B. ein Knopf „Speichern“.
  final Widget? aktion;

  /// Von außen anspringen (z. B. Klick auf die Speicherort-Marke): Kennung
  /// des Bereichs; wirkt, sobald sich [sprung] ändert.
  final String? oeffneBereich;
  final int sprung;

  @override
  State<SvgEinstellungenSeite> createState() => _SvgEinstellungenSeiteState();
}

class _SvgEinstellungenSeiteState extends State<SvgEinstellungenSeite> {
  Set<String> _zu = {};
  bool _geladen = false;
  final Map<String, GlobalKey> _ziele = {};
  final Map<String, int> _neuAufbau = {};
  int _sprungErledigt = 0;

  String get _schluessel => 'einstellungen_zu_${widget.speicherSchluessel}';

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    try {
      final p = await SharedPreferences.getInstance();
      _zu = (p.getStringList(_schluessel) ?? const []).toSet();
    } catch (_) {}
    if (mounted) setState(() => _geladen = true);
  }

  Future<void> _merken(String id, bool offen) async {
    offen ? _zu.remove(id) : _zu.add(id);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(_schluessel, _zu.toList());
    } catch (_) {}
  }

  GlobalKey _ziel(String id) => _ziele.putIfAbsent(id, GlobalKey.new);

  void _hin(String id) {
    if (_zu.contains(id)) {
      _merken(id, true);
      setState(() => _neuAufbau[id] = (_neuAufbau[id] ?? 0) + 1);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _ziel(id).currentContext;
      if (c != null && c.mounted) {
        Scrollable.ensureVisible(c,
            duration: const Duration(milliseconds: 300),
            alignment: 0.02);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sprung > 0 &&
        widget.sprung != _sprungErledigt &&
        widget.oeffneBereich != null &&
        _geladen) {
      _sprungErledigt = widget.sprung;
      final id = widget.oeffneBereich!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _hin(id));
    }
    final theme = Theme.of(context);
    // Keine ListView: sie baut nur sichtbare Karten, dann fänden die
    // Sprungknöpfe weiter unten liegende Bereiche nicht.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.titel,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(widget.untertitel,
                      style: const TextStyle(color: SvgSeitenleiste.textMittel)),
                ],
              ),
            ),
            if (widget.aktion != null) widget.aktion!,
          ],
        ),
        const SizedBox(height: 12),
        // Sprungleiste
        Wrap(
          alignment: WrapAlignment.start,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final b in widget.bereiche)
              ActionChip(
                avatar: Icon(b.symbol, size: 16, color: SvgSeitenleiste.blau),
                label: Text(b.kurz ?? b.titel),
                onPressed: () => _hin(b.id),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (!_geladen)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          for (final b in widget.bereiche)
            Card(
              key: _ziel(b.id),
              margin: const EdgeInsets.only(bottom: 12),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                // Kein PageStorageKey (Absturz mit Textfeldern, siehe
                // Kassenbuch); der Zustand wird selbst gemerkt.
                key: ValueKey<String>('einst-${b.id}-${_neuAufbau[b.id] ?? 0}'),
                initiallyExpanded: !_zu.contains(b.id),
                onExpansionChanged: (offen) => _merken(b.id, offen),
                tilePadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                expandedAlignment: Alignment.centerLeft,
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE5F0FF),
                  foregroundColor: SvgSeitenleiste.blau,
                  child: Icon(b.symbol),
                ),
                title: Text(b.titel,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(b.untertitel),
                children: [b.inhalt],
              ),
            ),
      ],
      ),
    );
  }
}
