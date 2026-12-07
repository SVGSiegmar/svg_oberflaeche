import 'package:flutter/material.dart';

/// Dialog „Zugang freischalten lassen“ (07.12.2026), in allen Apps gleich.
///
/// Ablauf: Benutzername → Anfragecode anzeigen (für den Stadtverband) →
/// Antwortcode und neues Passwort eintragen. Die Arbeit erledigt die App über
/// die beiden Rückrufe (Benutzerverwaltung aus svg_datenordner):
/// * [anfordern]: legt den Anfragecode an und liefert ihn (Anzeige 3-3-4);
///   wirft eine Ausnahme mit lesbarem Text, wenn es nicht geht.
/// * [setzen]: prüft den Antwortcode und setzt das Passwort; liefert null oder
///   den Fehlertext.
/// Texte kommen von der App (SvgFreischaltTexte aus svg_datenordner).
Future<bool> zeigeZugangFreischalten(
  BuildContext context, {
  required String titel,
  required String erklaerung,
  required String anfordernText,
  required String anfrageLabel,
  required String antwortLabel,
  required String speichernText,
  required String erledigtText,
  required int mindestlaenge,
  String benutzer = '',
  required Future<String> Function(String benutzer) anfordern,
  required Future<String?> Function(String benutzer, String antwort, String neu, String wiederholung) setzen,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _FreischaltDialog(
      titel: titel,
      erklaerung: erklaerung,
      anfordernText: anfordernText,
      anfrageLabel: anfrageLabel,
      antwortLabel: antwortLabel,
      speichernText: speichernText,
      erledigtText: erledigtText,
      mindestlaenge: mindestlaenge,
      benutzer: benutzer,
      anfordern: anfordern,
      setzen: setzen,
    ),
  );
  return ok == true;
}

class _FreischaltDialog extends StatefulWidget {
  const _FreischaltDialog({
    required this.titel,
    required this.erklaerung,
    required this.anfordernText,
    required this.anfrageLabel,
    required this.antwortLabel,
    required this.speichernText,
    required this.erledigtText,
    required this.mindestlaenge,
    required this.benutzer,
    required this.anfordern,
    required this.setzen,
  });

  final String titel, erklaerung, anfordernText, anfrageLabel, antwortLabel, speichernText, erledigtText;
  final int mindestlaenge;
  final String benutzer;
  final Future<String> Function(String benutzer) anfordern;
  final Future<String?> Function(String benutzer, String antwort, String neu, String wiederholung) setzen;

  @override
  State<_FreischaltDialog> createState() => _FreischaltDialogState();
}

class _FreischaltDialogState extends State<_FreischaltDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.benutzer);
  final _antwort = TextEditingController();
  final _neu = TextEditingController();
  final _neu2 = TextEditingController();
  String? _anfrage;
  String? _meldung;
  bool _fehler = false;
  bool _laeuft = false;
  bool _fertig = false;

  @override
  void dispose() {
    _name.dispose();
    _antwort.dispose();
    _neu.dispose();
    _neu2.dispose();
    super.dispose();
  }

  Future<void> _anfordern() async {
    setState(() {
      _laeuft = true;
      _meldung = null;
    });
    try {
      final a = await widget.anfordern(_name.text.trim());
      setState(() => _anfrage = a);
    } catch (e) {
      setState(() {
        _fehler = true;
        _meldung = e.toString().replaceFirst(RegExp(r'^[A-Za-z]*(Exception|Fehler): ?'), '');
      });
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  Future<void> _setzen() async {
    setState(() {
      _laeuft = true;
      _meldung = null;
    });
    final f = await widget.setzen(_name.text.trim(), _antwort.text, _neu.text, _neu2.text);
    if (!mounted) return;
    setState(() {
      _laeuft = false;
      if (f == null) {
        _fertig = true;
        _fehler = false;
        _meldung = widget.erledigtText;
      } else {
        _fehler = true;
        _meldung = f;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.titel),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.erklaerung),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                enabled: _anfrage == null,
                decoration: const InputDecoration(
                  labelText: 'Benutzername oder E-Mail',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              if (_anfrage != null) ...[
                const SizedBox(height: 16),
                Text(widget.anfrageLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                SelectableText(
                  _anfrage!,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _antwort,
                  enabled: !_fertig,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: widget.antwortLabel,
                    hintText: 'z. B. CHN-EMB-A31X',
                    prefixIcon: const Icon(Icons.key_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _neu,
                  enabled: !_fertig,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Neues Passwort',
                    helperText: 'mindestens ${widget.mindestlaenge} Zeichen',
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _neu2,
                  enabled: !_fertig,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Neues Passwort wiederholen',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
              ],
              if (_meldung != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    _meldung!,
                    style: TextStyle(color: _fehler ? theme.colorScheme.error : null),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (!_fertig)
          TextButton(
            onPressed: _laeuft ? null : () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
        if (_fertig)
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Zur Anmeldung'),
          )
        else if (_anfrage == null)
          FilledButton.icon(
            onPressed: _laeuft ? null : _anfordern,
            icon: const Icon(Icons.qr_code_2),
            label: Text(widget.anfordernText),
          )
        else
          FilledButton.icon(
            onPressed: _laeuft ? null : _setzen,
            icon: const Icon(Icons.lock_reset),
            label: Text(widget.speichernText),
          ),
      ],
    );
  }
}
