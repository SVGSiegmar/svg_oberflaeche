import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ein anderes Gerät im selben Datenordner, für die Anzeige (21.12.2026).
class SvgAnwesend {
  const SvgAnwesend(this.text, {required this.arbeitet});

  /// Z. B. „Frank (iPad) – Gartenbegehung, Garten 12: arbeitet gerade“.
  final String text;

  /// true = Eingabe in den letzten Minuten, false = App nur offen.
  final bool arbeitet;
}

/// Zeile(n) unter der Speicherort-Marke: wer sonst noch im Datenordner ist
/// und ob dort gerade gearbeitet wird oder die App nur offen ist. Ohne
/// andere Geräte: nichts. Für `SvgKopfzeile(hinweise: …)`.
class SvgAnwesenheitsZeile extends StatelessWidget {
  const SvgAnwesenheitsZeile({super.key, required this.andere});

  final List<SvgAnwesend> andere;

  @override
  Widget build(BuildContext context) {
    if (andere.isEmpty) return const SizedBox.shrink();
    final grau = Colors.black.withValues(alpha: 0.6);
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final a in andere)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                a.arbeitet ? Icons.edit_note : Icons.hourglass_empty,
                size: 14,
                color: a.arbeitet ? Colors.orange.shade800 : grau,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  a.text,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: a.arbeitet ? Colors.orange.shade900 : grau),
                ),
              ),
            ]),
        ],
      ),
    );
  }
}

/// Meldet jede echte Eingabe (Tippen, Klicken, Tastatur) an [onEingabe] –
/// um die App-Oberfläche legen, z. B. im `builder` der MaterialApp. Fängt
/// nichts ab, die Eingabe geht ganz normal weiter.
class SvgEingabeMelder extends StatelessWidget {
  const SvgEingabeMelder({super.key, required this.onEingabe, required this.child});

  final VoidCallback onEingabe;
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => onEingabe(),
        onPointerSignal: (_) => onEingabe(),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (_, e) {
            if (e is KeyDownEvent) onEingabe();
            return KeyEventResult.ignored;
          },
          child: child,
        ),
      );
}
