import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'app.dart';
import 'art.dart';
import 'ausstand.dart';
import 'fehler.dart';
import 'ort.dart';
import 'pfad.dart';
import 'speicher.dart';

/// Nur die Lehrkraft erreicht diese Aktion über moocp, nie ein KI-Werkzeug.
Future<String> entscheideAusstand(
  Ausstand ausstand,
  Ortszugang zugang,
  AppAnschluss app,
  String? aufruf,
) async {
  final offen = await ausstand.liste();
  if (offen.isEmpty)
    return 'Keine nicht gespeicherten Schreibvorgänge. Nichts geändert.';
  final index = await app.auswahl(
    aufruf: aufruf,
    titel: 'Nicht gespeicherte Schreibvorgänge',
    eintraege: [
      for (final v in offen) '${v.auftrag.pfad} – ${v.zeit.toIso8601String()}',
    ],
  );
  if (index == null) return 'Auswahl abgebrochen. Nichts geändert.';
  final v = offen[index];
  final a = v.auftrag;
  Kontextspeicher? speicher;
  Inhalt? vorhanden;
  try {
    if (v.ort == await zugang.kennung() && istJournalPfad(a.pfad)) {
      speicher = await zugang.oeffnen();
      vorhanden = await speicher.holeInhalt(a.pfad);
    }
  } on KontextFehler {
    // Verwerfen bleibt auch ohne erreichbaren Kontextbereich möglich.
  }
  final optionen = [
    if (vorhanden != null) 'An vorhandenes Journal anhängen',
    'Verwerfen',
  ];
  final wahl = await app.auswahl(
    aufruf: aufruf,
    titel: a.pfad,
    eintraege: optionen,
  );
  if (wahl == null) return 'Auswahl abgebrochen. Nichts geändert.';
  final anhaengen = vorhanden != null && wahl == 0;
  final freigabe = await app.freigabe(
    aufruf: aufruf,
    titel: anhaengen ? 'An Journal anhängen?' : 'Schreibvorgang verwerfen?',
    zusammenfassung:
        'Ziel: ${a.pfad}\n${anhaengen ? 'Eintrag an das vorhandene Journal anhängen.' : 'Im Datenordner unter verworfen aufbewahren. Der Kontextbereich bleibt unverändert.'}',
    ab: Freigabestufe.keine,
  );
  if (freigabe != Freigabeausgang.freigegeben) {
    return 'Freigabe ${freigabe == Freigabeausgang.abgelehnt ? 'abgelehnt' : 'abgebrochen'}. Nichts geändert.';
  }
  if (!anhaengen) {
    await ausstand.verwerfe(v);
    return 'Schreibvorgang verworfen und aufbewahrt. Kontextbereich unverändert.';
  }
  if (v.ort != await zugang.kennung()) {
    return 'Der Kontextbereich wurde gewechselt. Nichts geändert.';
  }
  speicher = await zugang.oeffnen();
  // Vor dem Schreiben wird der erwartete Inhalt dauerhaft festgehalten. Nach
  // einem Abbruch entscheidet Rücklesen, ob bereits angehängt wurde; ein
  // abweichender Stand wird nie durch einen zweiten Anhang ergänzt.
  final beleg = File('${v.datei.path}.append');
  final aktuell = await speicher.holeInhalt(a.pfad);
  if (aktuell == null) return 'Das vorhandene Journal fehlt. Nichts geändert.';
  String hash(List<int> bytes) => sha256.convert(bytes).toString();
  if (a.version == null &&
      hash(aktuell.bytes) ==
          hash(
            a.anhaengen
                ? Kontextspeicher.anhangBytes(a.inhalt)
                : utf8.encode(a.inhalt),
          )) {
    await ausstand.entferne(v);
    return 'Bereits gespeichert und verified. Nichts angehängt.';
  }
  if (await beleg.exists()) {
    final daten = jsonDecode(await beleg.readAsString()) as Map;
    if (hash(aktuell.bytes) == daten['nachher']) {
      await ausstand.entferne(v);
      return 'Bereits angehängt und verified. Ausstand entfernt.';
    }
    if (hash(aktuell.bytes) != daten['vorher']) {
      return 'Journalstand unklar. Nichts angehängt; Ausstand bleibt erhalten.';
    }
  } else {
    if (aktuell.version != vorhanden.version) {
      return 'Journal wurde geändert. Nichts angehängt; Ausstand bleibt erhalten.';
    }
    final bytes = [
      ...aktuell.bytes,
      if (aktuell.bytes.isNotEmpty && aktuell.bytes.last != 0x0a) 0x0a,
      ...Kontextspeicher.anhangBytes(a.inhalt),
    ];
    await beleg.writeAsString(
      jsonEncode({'vorher': hash(aktuell.bytes), 'nachher': hash(bytes)}),
      flush: true,
    );
  }
  final geschrieben = await speicher.haengeAn(
    a.pfad,
    a.inhalt,
    erwartet: aktuell.version,
  );
  if (!geschrieben.verifiziert)
    return 'Nicht verified. Ausstand bleibt erhalten.';
  await ausstand.entferne(v);
  return 'An Journal angehängt und verified. Ausstand entfernt.'
      '${geschrieben.hinweis == null ? '' : '\n${geschrieben.hinweis}'}';
}
