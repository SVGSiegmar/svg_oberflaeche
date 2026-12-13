import 'package:flutter/material.dart';

/// Einheitliche Anzeige der Verbindung zum Datenordner (08.12.2026).
///
/// Alle vier Apps zeigen dieselbe Marke oben in der Kopfzeile und dasselbe
/// Band darunter. Die App meldet nur, wie es steht ([SvgVerbindung]); Texte,
/// Farben, Symbole und Knöpfe kommen von hier. So sieht man in jeder App
/// gleich, ob gespeichert wurde oder ob Änderungen noch warten.

/// Wo die Daten liegen.
enum SvgVerbindungsArt { ordner, cloud, geraet }

/// Wie es um die Verbindung steht.
enum SvgVerbindungsZustand {
  /// Verbunden, alles gespeichert.
  verbunden,

  /// Beim Start oder nach „Erneut verbinden“: es wird gesucht.
  verbindet,

  /// Nicht erreichbar, es wird auf dem Gerät weitergearbeitet
  /// (Zwischenspeicher), übertragen wird später von selbst.
  ohneVerbindung,

  /// Nicht erreichbar und noch kein Stand auf dem Gerät: nichts anzuzeigen.
  keinStand,

  /// Echter Fehler (anderer Verein, keine Schreibrechte, Datei beschädigt):
  /// es wird nichts gespeichert.
  fehler,
}

/// Stand der Verbindung, wie ihn die App meldet.
@immutable
class SvgVerbindung {
  const SvgVerbindung({
    required this.art,
    required this.zustand,
    this.name = '',
    this.pfad = '',
    this.wartend = 0,
    this.wartendSeit,
    this.zuletztGespeichert,
    this.fehlerKurz = '',
    this.fehlerText = '',
    this.hinweise = const [],
  });

  final SvgVerbindungsArt art;
  final SvgVerbindungsZustand zustand;

  /// Kurzer Name des Ordners (letzter Teil des Pfads, z. B. „Cloud 113“)
  /// bzw. Ordner in der SVGCloud. Ein voller Pfad wird hier gekürzt.
  final String name;

  /// Voller Pfad bzw. Adresse (nur im Hinweis an der Marke).
  final String pfad;

  /// Änderungen, die im Zwischenspeicher auf die Übertragung warten.
  final int wartend;
  final DateTime? wartendSeit;

  final DateTime? zuletztGespeichert;

  /// Nur bei [SvgVerbindungsZustand.fehler]: kurz (Marke) und ausführlich (Band).
  final String fehlerKurz;
  final String fehlerText;

  /// Weitere Zeilen für den Hinweis an der Marke (z. B. Grund von macOS).
  final List<String> hinweise;

  static String zeit(DateTime t) {
    String z(int v) => v.toString().padLeft(2, '0');
    return '${z(t.day)}.${z(t.month)}.${t.year}, ${z(t.hour)}:${z(t.minute)} Uhr';
  }

  /// Letzter Teil eines Pfads (auch Windows-Pfade und \\Server\Freigabe).
  static String kurzname(String pfad) {
    final teile = pfad.split(RegExp(r'[\\/]+')).where((t) => t.trim().isNotEmpty).toList();
    return teile.isEmpty ? pfad.trim() : teile.last.trim();
  }

  String get anzeigeName {
    switch (art) {
      case SvgVerbindungsArt.geraet:
        return 'Nur auf diesem Gerät';
      case SvgVerbindungsArt.cloud:
        final n = name.trim().isEmpty ? 'Vereinslaufwerk' : kurzname(name);
        // 13.12.2026: eigene NAS per WebDAV heißt „WebDAV“, die des Stadtverbands „SVGCloud“
        final svgcloud = pfad.trim().isEmpty || pfad.toLowerCase().contains('svgcloud');
        return '${svgcloud ? 'SVGCloud' : 'WebDAV'} · $n';
      case SvgVerbindungsArt.ordner:
        final n = kurzname(name.trim().isEmpty ? pfad : name);
        return n.isEmpty ? 'Datenordner' : n;
    }
  }

  static const String ohneVerbindungKurz = 'Ohne Verbindung – wird später übertragen';

  String get wartendText => wartend <= 0
      ? ''
      : '$wartend ${wartend == 1 ? 'Änderung wartet' : 'Änderungen warten'} auf die Übertragung'
          '${wartendSeit == null ? '' : ' (seit ${zeit(wartendSeit!)})'}.';

  /// Text der Marke oben.
  String get markeText {
    switch (zustand) {
      case SvgVerbindungsZustand.verbunden:
        return anzeigeName;
      case SvgVerbindungsZustand.verbindet:
        return '$anzeigeName – wird verbunden …';
      case SvgVerbindungsZustand.ohneVerbindung:
        return '$anzeigeName – $ohneVerbindungKurz${wartend > 0 ? ' ($wartend)' : ''}';
      case SvgVerbindungsZustand.keinStand:
        return '$anzeigeName – nicht erreichbar';
      case SvgVerbindungsZustand.fehler:
        return '$anzeigeName – ${fehlerKurz.isEmpty ? 'Fehler' : fehlerKurz}';
    }
  }

  /// Ob das Band unter der Kopfzeile erscheint.
  bool get zeigtBand =>
      zustand == SvgVerbindungsZustand.ohneVerbindung ||
      zustand == SvgVerbindungsZustand.keinStand ||
      zustand == SvgVerbindungsZustand.fehler;

  String get _ziel => art == SvgVerbindungsArt.cloud ? 'zur SVGCloud/WebDAV' : 'zum Datenordner';

  /// Text des Bands.
  String get bandText {
    switch (zustand) {
      case SvgVerbindungsZustand.ohneVerbindung:
        return [
          'Keine Verbindung $_ziel – es wird auf diesem Gerät weitergearbeitet.',
          if (wartendText.isNotEmpty) wartendText,
          'Übertragen wird automatisch, sobald die Verbindung wieder da ist.',
        ].join(' ');
      case SvgVerbindungsZustand.keinStand:
        return 'Keine Verbindung $_ziel, und auf diesem Gerät liegt noch kein Stand von dort. '
            'Bitte die Verbindung herstellen (NAS eingeschaltet? VPN verbunden? Netz da?).';
      case SvgVerbindungsZustand.fehler:
        final t = fehlerText.trim().isEmpty ? fehlerKurz : fehlerText.trim();
        return '$t Bis das behoben ist, wird nichts gespeichert.';
      case SvgVerbindungsZustand.verbunden:
      case SvgVerbindungsZustand.verbindet:
        return '';
    }
  }

  /// Hinweis an der Marke (Mauszeiger bzw. langes Drücken).
  String get hinweisText => [
        if (pfad.trim().isNotEmpty) pfad.trim(),
        if (zustand == SvgVerbindungsZustand.ohneVerbindung && wartendText.isNotEmpty) wartendText,
        if (zustand == SvgVerbindungsZustand.fehler && fehlerText.trim().isNotEmpty) fehlerText.trim(),
        ...hinweise.where((h) => h.trim().isNotEmpty),
        if (zuletztGespeichert != null) 'zuletzt gespeichert ${zeit(zuletztGespeichert!)}',
      ].join('\n');

  static const Color blau = Color(0xFF2F80ED);
  static const Color grau = Color(0xFF616161);
  static const Color rot = Color(0xFFC62828);

  Color get farbe {
    switch (zustand) {
      case SvgVerbindungsZustand.verbunden:
        return blau;
      case SvgVerbindungsZustand.fehler:
        return rot;
      default:
        return grau;
    }
  }

  IconData get symbol {
    switch (zustand) {
      case SvgVerbindungsZustand.verbunden:
      case SvgVerbindungsZustand.verbindet:
        return switch (art) {
          SvgVerbindungsArt.cloud => Icons.cloud_outlined,
          SvgVerbindungsArt.geraet => Icons.laptop_outlined,
          SvgVerbindungsArt.ordner => Icons.folder_outlined,
        };
      case SvgVerbindungsZustand.ohneVerbindung:
      case SvgVerbindungsZustand.keinStand:
        return Icons.cloud_off_outlined;
      case SvgVerbindungsZustand.fehler:
        return Icons.error_outline;
    }
  }
}

/// Marke oben in der Kopfzeile: Symbol und Text, Farbe nach Zustand.
class SvgVerbindungsMarke extends StatelessWidget {
  const SvgVerbindungsMarke({super.key, required this.verbindung, this.onTap, this.nurSymbol = false});

  final SvgVerbindung verbindung;
  final VoidCallback? onTap;

  /// Schmale Fenster: nur das Symbol.
  final bool nurSymbol;

  @override
  Widget build(BuildContext context) {
    final v = verbindung;
    final farbe = v.farbe;
    final dreht = v.zustand == SvgVerbindungsZustand.verbindet;
    final hinweis = v.hinweisText;
    final inhalt = Material(
      color: farbe.withValues(alpha: 0.08),
      shape: StadiumBorder(side: BorderSide(color: farbe.withValues(alpha: 0.25))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (dreht)
              SizedBox(
                  width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: farbe))
            else
              Icon(v.symbol, size: 16, color: farbe),
            if (!nurSymbol) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  v.markeText,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: farbe, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
    final mitSemantik = Semantics(button: onTap != null, label: 'Speicherort: ${v.markeText}', child: inhalt);
    // Schmal: der Name steht nur im Hinweis.
    final text = nurSymbol ? [v.markeText, if (hinweis.isNotEmpty) hinweis].join('\n') : hinweis;
    if (text.isEmpty) return mitSemantik;
    return Tooltip(message: text, waitDuration: const Duration(milliseconds: 400), child: mitSemantik);
  }
}

/// Weiterer Knopf im Band (z. B. „Ordner neu freigeben“ auf dem Mac).
@immutable
class SvgVerbindungsAktion {
  const SvgVerbindungsAktion(this.text, this.onPressed, {this.symbol});
  final String text;
  final VoidCallback onPressed;
  final IconData? symbol;
}

/// Band unter der Kopfzeile, volle Breite. Erscheint nur ohne Verbindung,
/// ohne Stand oder bei einem echten Fehler; sonst nimmt es keinen Platz ein.
class SvgVerbindungsBand extends StatelessWidget {
  const SvgVerbindungsBand({
    super.key,
    required this.verbindung,
    required this.onErneutVerbinden,
    required this.onEinstellungen,
    this.weitere = const [],
  });

  final SvgVerbindung verbindung;
  final VoidCallback onErneutVerbinden;
  final VoidCallback onEinstellungen;
  final List<SvgVerbindungsAktion> weitere;

  static const Color gelb = Color(0xFFFFF4C2);
  static const Color gelbRand = Color(0xFFE0B400);
  static const Color gelbText = Color(0xFF3D3000);
  static const Color gelbSymbol = Color(0xFF7A5C00);

  @override
  Widget build(BuildContext context) {
    final v = verbindung;
    if (!v.zeigtBand) return const SizedBox.shrink();
    final fehler = v.zustand == SvgVerbindungsZustand.fehler;
    final hinter = fehler ? Colors.red.shade50 : gelb;
    final rand = fehler ? Colors.red.shade300 : gelbRand;
    final symbolFarbe = fehler ? Colors.red.shade700 : gelbSymbol;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: hinter, border: Border(bottom: BorderSide(color: rand))),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(v.symbol, size: 18, color: symbolFarbe),
            const SizedBox(width: 8),
            Flexible(child: Text(v.bandText, style: const TextStyle(fontSize: 13, color: gelbText))),
          ]),
          OutlinedButton.icon(
            onPressed: onErneutVerbinden,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Erneut verbinden'),
          ),
          TextButton.icon(
            onPressed: onEinstellungen,
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: const Text('Einstellungen'),
          ),
          for (final a in weitere)
            TextButton.icon(
              onPressed: a.onPressed,
              icon: Icon(a.symbol ?? Icons.link, size: 18),
              label: Text(a.text),
            ),
        ],
      ),
    );
  }
}
