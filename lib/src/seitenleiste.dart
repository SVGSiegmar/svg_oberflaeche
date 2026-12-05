import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Ein Eintrag im Menü der Seitenleiste.
///
/// [symbol] darf fehlen (dann nur Pfeil und Name); in der schmalen Leiste
/// steht dann der Pfeil.
class SvgSeitenleistenEintrag {
  const SvgSeitenleistenEintrag({
    required this.titel,
    required this.onTap,
    this.symbol,
    this.symbolGewaehlt,
    this.gewaehlt = false,
  });

  final String titel;
  final VoidCallback onTap;
  final IconData? symbol;
  final IconData? symbolGewaehlt;
  final bool gewaehlt;
}

/// Einheitliche Seitenleiste aller vier Apps (Festlegung Siegmar, 05.12.2026).
///
/// Aufbau, in allen Apps gleich und nicht je App veränderbar:
/// * Kopf: Vereinslogo (sonst App-Symbol) und App-Name.
/// * Mitte: das Menü der App.
/// * Trennstrich, darunter Handbuch und Nutzungsbedingungen (Vorbild
///   Gartenbegehung), weitere Links (z. B. „Nach Updates suchen“).
/// * Helle Karte mit Benutzer (fett) und Verein.
/// * Karte des Stadtverbands: Logo, Rechteinhaber, App, Version, Stand.
///
/// Schmale oder niedrige Fenster zeigen nur die Symbole ([istKompakt]).
class SvgSeitenleiste extends StatelessWidget {
  const SvgSeitenleiste({
    super.key,
    required this.appName,
    required this.appSymbol,
    this.vereinslogo,
    required this.menue,
    required this.onHandbuch,
    required this.onNutzungsbedingungen,
    required this.benutzerName,
    required this.verbandLogo,
    required this.version,
    required this.programmStand,
    this.handbuchGewaehlt = false,
    this.nutzungsbedingungenGewaehlt = false,
    this.weitereLinks = const [],
    this.benutzerZusatz = '',
    this.verein = '',
    this.onBenutzer,
    this.rechteinhaber = SvgSeitenleiste.svgRechteinhaber,
    this.unten,
    this.kompakt,
    this.breite = 265,
  });

  /// Rechteinhaber aller vier Apps (ohne Anführungszeichen, laut Register).
  static const svgRechteinhaber =
      'Stadtverband der Gartenfreunde Halle/Saale e. V.';

  /// App-Name, in allen Apps ohne Vorsatz: Gartenbegehung, Gartenvergabe,
  /// Kleingartenverwaltung, Kassenbuch.
  final String appName;

  /// App-Symbol (Bild aus den assets der App), wird auf 36 × 36 gesetzt.
  final Widget appSymbol;

  /// Vereinslogo aus den gemeinsamen Vereinsdaten: steht, wenn vorhanden,
  /// oben links an Stelle des App-Symbols (in allen Apps gleich).
  final Uint8List? vereinslogo;

  final List<SvgSeitenleistenEintrag> menue;
  final VoidCallback onHandbuch;
  final VoidCallback onNutzungsbedingungen;
  final bool handbuchGewaehlt;
  final bool nutzungsbedingungenGewaehlt;

  /// Zusätzliche Links unter den Nutzungsbedingungen (gleiches Aussehen).
  final List<SvgSeitenleistenEintrag> weitereLinks;

  /// Angemeldeter Benutzer bzw. „Mein Name“ dieses Geräts; leer zeigt
  /// „Mein Name nicht eingetragen“.
  final String benutzerName;

  /// Zweite Zeile unter dem Namen, z. B. „Administrator“ (optional).
  final String benutzerZusatz;

  /// Kurzname des Vereins.
  final String verein;

  /// Antippen der Benutzerkarte, z. B. Einstellungen öffnen.
  final VoidCallback? onBenutzer;

  /// Logo des Stadtverbands (Bild aus den assets der App).
  final Widget verbandLogo;

  final String rechteinhaber;

  /// Version mit Build, z. B. „8.5.0 (32)“.
  final String version;

  /// Datum und Uhrzeit des Programmstands.
  final String programmStand;

  /// Optional zwischen Benutzerkarte und Verbandskarte, z. B. „Demo beenden“.
  final Widget? unten;

  /// null: aus der Fenstergröße bestimmen ([istKompakt]).
  final bool? kompakt;

  /// Breite der breiten Leiste.
  final double breite;

  static const blau = Color(0xFF2F80ED);
  static const textDunkel = Color(0xFF172B4D);
  static const textMittel = Color(0xFF526A88);
  static const textHell = Color(0xFF8CA0B8);
  static const symbolGrau = Color(0xFF6D819C);
  static const pfeilGrau = Color(0xFF7890AC);
  static const hintergrund = Color(0xFFF1F5FB);
  static const rahmen = Color(0xFFD5DEEA);
  static const auswahl = Color(0xFFDCEBFF);

  /// Schmale oder niedrige Fenster (Telefon, kleines Fenster).
  static bool istKompakt(BuildContext context) {
    final g = MediaQuery.sizeOf(context);
    return g.width < 900 || g.height < 560;
  }

  String get _name =>
      benutzerName.trim().isEmpty ? 'Mein Name nicht eingetragen' : benutzerName.trim();

  /// Einheitliche Schreibweise der Version: „8.5.0 (Build 32)“, egal ob die
  /// App „8.5.0 (32)“ oder „8.5.0 (Build 32)“ übergibt.
  static String versionEinheitlich(String v) {
    final m = RegExp(r'^(.*?)\s*\((?:Build\s*)?(\d+)\)$').firstMatch(v.trim());
    return m == null ? v.trim() : '${m.group(1)} (Build ${m.group(2)})';
  }

  String get _kartenText =>
      '$appName\nVersion ${versionEinheitlich(version)}\nStand $programmStand';

  List<SvgSeitenleistenEintrag> get _linksUnten => [
        SvgSeitenleistenEintrag(
          titel: 'Handbuch',
          symbol: Icons.menu_book_outlined,
          symbolGewaehlt: Icons.menu_book,
          gewaehlt: handbuchGewaehlt,
          onTap: onHandbuch,
        ),
        SvgSeitenleistenEintrag(
          titel: 'Nutzungsbedingungen',
          symbol: Icons.policy_outlined,
          symbolGewaehlt: Icons.policy,
          gewaehlt: nutzungsbedingungenGewaehlt,
          onTap: onNutzungsbedingungen,
        ),
        ...weitereLinks,
      ];

  Widget _symbol() => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 36,
          height: 36,
          child: vereinslogo == null
              ? appSymbol
              : ColoredBox(
                  color: Colors.white,
                  child: Image.memory(
                    vereinslogo!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => appSymbol,
                  ),
                ),
        ),
      );

  /// Eintrag der breiten Leiste: Pfeil, Symbol und Name (Umbruch statt
  /// Kürzung).
  Widget _zeile(SvgSeitenleistenEintrag e) {
    final g = e.gewaehlt;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: e.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: g ? auswahl : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.chevron_right, color: g ? blau : pfeilGrau, size: 18),
              if (e.symbol != null) ...[
                const SizedBox(width: 10),
                Icon(
                  g ? (e.symbolGewaehlt ?? e.symbol) : e.symbol,
                  color: g ? blau : symbolGrau,
                  size: 19,
                ),
              ],
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  e.titel,
                  style: TextStyle(
                    color: g ? textDunkel : textMittel,
                    fontWeight: g ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Eintrag der schmalen Leiste: nur das Symbol, Name als Tooltip.
  Widget _kompaktEintrag(SvgSeitenleistenEintrag e) {
    final g = e.gewaehlt;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Tooltip(
        message: e.titel,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: e.onTap,
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: g ? auswahl : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              g
                  ? (e.symbolGewaehlt ?? e.symbol ?? Icons.chevron_right)
                  : (e.symbol ?? Icons.chevron_right),
              color: g ? blau : textMittel,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }

  Widget _benutzerKarte() {
    final leer = benutzerName.trim().isEmpty;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onBenutzer,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: rahmen),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.person_outline, color: blau, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name,
                      style: TextStyle(
                        color: leer ? textHell : textDunkel,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    if (benutzerZusatz.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          benutzerZusatz.trim(),
                          style: const TextStyle(color: textMittel, fontSize: 12),
                        ),
                      ),
                    if (verein.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          verein.trim(),
                          style: const TextStyle(color: textMittel, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _verbandKarte() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: rahmen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 40, child: verbandLogo),
          const SizedBox(height: 8),
          Text(
            rechteinhaber,
            style: const TextStyle(
              color: textMittel,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _kartenText,
            style: const TextStyle(color: textHell, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _schmal(BuildContext context) {
    final rand = MediaQuery.paddingOf(context);
    final verbandText = '$rechteinhaber\n$_kartenText';
    return Container(
      width: 64 + rand.left,
      padding: EdgeInsets.only(
        left: rand.left,
        top: rand.top + 8,
        bottom: rand.bottom + 8,
      ),
      decoration: const BoxDecoration(
        color: hintergrund,
        border: Border(right: BorderSide(color: rahmen)),
      ),
      child: Column(
        children: [
          Tooltip(message: appName, child: _symbol()),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [for (final e in menue) _kompaktEintrag(e)],
            ),
          ),
          const Divider(height: 12, indent: 12, endIndent: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [for (final e in _linksUnten) _kompaktEintrag(e)],
            ),
          ),
          Tooltip(
            message: verein.trim().isEmpty ? _name : '$_name\n${verein.trim()}',
            child: IconButton(
              onPressed: onBenutzer,
              icon: const Icon(Icons.person_outline, color: blau),
            ),
          ),
          if (unten != null) unten!,
          Tooltip(
            message: verbandText,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: SizedBox(width: 32, height: 32, child: verbandLogo),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kompakt ?? istKompakt(context)) return _schmal(context);
    return Container(
      width: breite,
      decoration: const BoxDecoration(
        color: hintergrund,
        border: Border(right: BorderSide(color: rahmen)),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 18, 10, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kopf: App-Symbol und App-Name (Vorbild Kleingartenverwaltung)
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Row(
                  children: [
                    _symbol(),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        appName,
                        style: const TextStyle(
                          color: textDunkel,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Expanded(
                child: ListView(
                  children: [for (final e in menue) _zeile(e)],
                ),
              ),
              const SizedBox(height: 6),
              const Divider(height: 1, thickness: 1, color: rahmen),
              const SizedBox(height: 6),
              // Unterer Block: scrollt bei kleiner Höhe oder großer Schrift,
              // statt überzulaufen.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.62,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final e in _linksUnten) _zeile(e),
                      const SizedBox(height: 8),
                      _benutzerKarte(),
                      if (unten != null) ...[
                        const SizedBox(height: 8),
                        unten!,
                      ],
                      const SizedBox(height: 8),
                      _verbandKarte(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
