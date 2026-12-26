import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'seitenleiste.dart';

/// Gruppen der Einstellungen (ab 0.17.0, 26.12.2026): Was gilt nur für
/// dieses Gerät, was für den ganzen Verein? In allen Apps dieselbe
/// Reihenfolge.
enum SvgEinstellungsGruppe {
  /// Speicherort, Gerätezugang, Mein Name, Schriftgröße, Speicherorte.
  geraet('Dieses Gerät', 'Gilt nur hier – andere Geräte bleiben unverändert'),

  /// Vereinsdaten, Logo, Benutzer und Rechte, Postausgang.
  verein('Verein', 'Gilt für alle Geräte und alle Apps des Vereins'),

  /// Einstellungen, die nur diese App hat (Konten, Vorlagen, Nummernkreise …).
  app('Diese App', 'Gilt für alle Geräte, aber nur in dieser App'),

  /// Sicherungen, Gesamtsicherung, Datenübernahme, Wartung.
  sicherung('Sicherung und Wartung', 'Sichern, zurückspielen, Daten übernehmen');

  const SvgEinstellungsGruppe(this.titel, this.erklaerung);
  final String titel;
  final String erklaerung;
}

/// Ein aufklappbarer Bereich der Einstellungen.
class SvgEinstellungsBereich {
  const SvgEinstellungsBereich({
    required this.id,
    required this.titel,
    required this.untertitel,
    required this.symbol,
    required this.inhalt,
    this.kurz,
    this.gruppe,
    this.stichworte = const [],
  });

  /// Gruppe (ab 0.17.0). Haben alle Bereiche eine Gruppe, zeigt die Seite
  /// Gruppenüberschriften in der festen Reihenfolge von
  /// [SvgEinstellungsGruppe]; ohne Gruppe bleibt alles wie bisher.
  final SvgEinstellungsGruppe? gruppe;

  /// Weitere Suchbegriffe für das Suchfeld, z. B. ['SMTP', 'E-Mail',
  /// 'Passwort vergessen'] beim Postausgang.
  final List<String> stichworte;

  bool passt(String suche) {
    final s = suche.trim().toLowerCase();
    if (s.isEmpty) return true;
    return [titel, untertitel, kurz ?? '', ...stichworte].any((w) => w.toLowerCase().contains(s));
  }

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
///
/// Ab 0.17.0 (26.12.2026): Suchfeld über alle Bereiche (Titel, Untertitel,
/// [SvgEinstellungsBereich.stichworte]); mit [SvgEinstellungsBereich.gruppe]
/// Gruppen „Dieses Gerät“ – „Verein“ – „Diese App“ – „Sicherung und Wartung“.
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
  /// Gruppiert nur, wenn alle Bereiche eine Gruppe haben.
  bool get _mitGruppen => widget.bereiche.isNotEmpty && widget.bereiche.every((b) => b.gruppe != null);

  List<(SvgEinstellungsGruppe?, List<SvgEinstellungsBereich>)> get _gruppen {
    if (!_mitGruppen) return [(null, widget.bereiche)];
    return [
      for (final g in SvgEinstellungsGruppe.values)
        if (widget.bereiche.any((b) => b.gruppe == g)) (g, [for (final b in widget.bereiche) if (b.gruppe == g) b]),
    ];
  }

  List<SvgEinstellungsBereich> get _geordnet => [for (final (_, l) in _gruppen) ...l];

  Widget _gruppenKopf(SvgEinstellungsGruppe g) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(g.titel, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: SvgSeitenleiste.blau)),
          Text(g.erklaerung, style: const TextStyle(fontSize: 12.5, color: SvgSeitenleiste.textMittel)),
        ]),
      );

  Widget _karte(SvgEinstellungsBereich b) {
    final suche = _suche.text.isNotEmpty;
    return Card(
      key: _ziel(b.id),
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        // Kein PageStorageKey (Absturz mit Textfeldern, siehe Kassenbuch);
        // der Zustand wird selbst gemerkt. Bei einer Suche sind Treffer offen.
        key: ValueKey<String>('einst-${b.id}-${_neuAufbau[b.id] ?? 0}${suche ? '-s' : ''}'),
        initiallyExpanded: suche || !_zu.contains(b.id),
        onExpansionChanged: (offen) {
          if (!suche) _merken(b.id, offen);
        },
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        expandedAlignment: Alignment.centerLeft,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE5F0FF),
          foregroundColor: SvgSeitenleiste.blau,
          child: Icon(b.symbol),
        ),
        title: Text(b.titel, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(b.untertitel),
        children: [b.inhalt],
      ),
    );
  }

  Set<String> _zu = {};
  bool _geladen = false;
  final Map<String, GlobalKey> _ziele = {};
  final Map<String, int> _neuAufbau = {};
  int _sprungErledigt = 0;
  final TextEditingController _suche = TextEditingController();

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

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
    if (_suche.text.isNotEmpty) setState(() => _suche.clear());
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
        TextField(
          controller: _suche,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search),
            hintText: 'Einstellung suchen …',
            border: const OutlineInputBorder(),
            suffixIcon: _suche.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Suche leeren',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(_suche.clear),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (_suche.text.isEmpty)
          // Sprungleiste
          Wrap(
            alignment: WrapAlignment.start,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in _geordnet)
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
        else ...[
          if (_suche.text.isNotEmpty && !widget.bereiche.any((b) => b.passt(_suche.text)))
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Keine Einstellung gefunden.', style: TextStyle(color: SvgSeitenleiste.textMittel)),
            ),
          for (final (gruppe, liste) in _gruppen)
            if (liste.any((b) => b.passt(_suche.text))) ...[
              if (gruppe != null) _gruppenKopf(gruppe),
              for (final b in liste)
                if (b.passt(_suche.text)) _karte(b),
            ],
        ],
      ],
      ),
    );
  }
}
