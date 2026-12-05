import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'seitenleiste.dart';

/// Auswahl im Abgleich der Vereinsdaten: Felder, für die der Wert dieser
/// App gelten soll, und ob das Logo dieser App gelten soll.
typedef SvgVereinsdatenWahl = ({Set<String> app, bool logo});

/// Einmaliger Abgleich der gemeinsamen Vereinsdaten (in allen vier Apps
/// gleich): je abweichendem Feld „gemeinsamer Wert“ oder „Wert dieser App“.
/// Vorauswahl: gemeinsamer Wert. null = „Später“ (nichts wird geschrieben).
Future<SvgVereinsdatenWahl?> zeigeVereinsdatenAbgleich(
  BuildContext context, {
  required String appName,
  required Map<String, String> bezeichnung,
  required List<String> felder,
  required Map<String, String> gemeinsam,
  required Map<String, String> app,
  Uint8List? gemeinsamLogo,
  Uint8List? appLogo,
}) =>
    showDialog<SvgVereinsdatenWahl>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AbgleichDialog(
        appName: appName,
        bezeichnung: bezeichnung,
        felder: felder,
        gemeinsam: gemeinsam,
        app: app,
        gemeinsamLogo: gemeinsamLogo,
        appLogo: appLogo,
      ),
    );

class _AbgleichDialog extends StatefulWidget {
  const _AbgleichDialog({
    required this.appName,
    required this.bezeichnung,
    required this.felder,
    required this.gemeinsam,
    required this.app,
    this.gemeinsamLogo,
    this.appLogo,
  });

  final String appName;
  final Map<String, String> bezeichnung;
  final List<String> felder;
  final Map<String, String> gemeinsam;
  final Map<String, String> app;
  final Uint8List? gemeinsamLogo;
  final Uint8List? appLogo;

  @override
  State<_AbgleichDialog> createState() => _AbgleichDialogState();
}

class _AbgleichDialogState extends State<_AbgleichDialog> {
  final Set<String> _app = {};
  bool _logoApp = false;

  static const _grau = TextStyle(color: SvgSeitenleiste.symbolGrau, fontSize: 12);

  String _zeige(String w) => w.trim().isEmpty ? '(leer)' : w;

  Widget _wahl({
    required bool gewaehlt,
    required String wert,
    required String herkunft,
    required VoidCallback onTap,
  }) =>
      ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          gewaehlt ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: gewaehlt ? SvgSeitenleiste.blau : SvgSeitenleiste.symbolGrau,
        ),
        title: Text(_zeige(wert)),
        subtitle: Text(herkunft, style: _grau),
        onTap: onTap,
      );

  Widget _logoWahl(String text, Uint8List? bytes,
      {required bool gewaehlt, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: gewaehlt ? SvgSeitenleiste.blau : SvgSeitenleiste.rahmen,
            width: gewaehlt ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 70,
              child: bytes == null
                  ? const Center(child: Text('(kein Logo)'))
                  : Image.memory(bytes, fit: BoxFit.contain),
            ),
            const SizedBox(height: 6),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Vereinsdaten abgleichen'),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Die Vereinsdaten gelten für alle Apps des Vereins '
                '(Kleingartenverwaltung, Kassenbuch, Gartenbegehung, '
                'Gartenvergabe). Im Datenordner stehen schon Werte, die von '
                'denen der App „${widget.appName}“ abweichen. Bitte je Feld '
                'wählen, welcher gilt. Das wird nur einmal gefragt.',
              ),
              const SizedBox(height: 14),
              for (final f in widget.felder) ...[
                Text(
                  widget.bezeichnung[f] ?? f,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                _wahl(
                  gewaehlt: !_app.contains(f),
                  wert: widget.gemeinsam[f] ?? '',
                  herkunft: 'gemeinsamer Wert',
                  onTap: () => setState(() => _app.remove(f)),
                ),
                _wahl(
                  gewaehlt: _app.contains(f),
                  wert: widget.app[f] ?? '',
                  herkunft: 'Wert dieser App (${widget.appName})',
                  onTap: () => setState(() => _app.add(f)),
                ),
                const Divider(),
              ],
              if (widget.appLogo != null) ...[
                const Text('Vereinslogo',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _logoWahl('gemeinsames Logo', widget.gemeinsamLogo,
                        gewaehlt: !_logoApp,
                        onTap: () => setState(() => _logoApp = false)),
                    _logoWahl('Logo dieser App', widget.appLogo,
                        gewaehlt: _logoApp,
                        onTap: () => setState(() => _logoApp = true)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Später'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, (app: Set.of(_app), logo: _logoApp)),
          child: const Text('Übernehmen'),
        ),
      ],
    );
  }
}
