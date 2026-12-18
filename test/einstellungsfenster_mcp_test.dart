// Tests am MCP-Seam: wann das Plugin das Einstellungsfenster öffnet (E8) und
// dass `moocp/aktion fenster` der KI nie einen Wert der Einstellungen zeigt (A6).
// Jeder Ort läuft zweimal (fuerJedenOrt); das Fenster ist ein Skript, das die
// Aufrufe aufzeichnet (siehe harness.dart).
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as pfad;
import 'package:test/test.dart';

import 'harness.dart';

void main() => fuerJedenOrt(_tests);

void _tests(Ortsart art) {
  late Directory ordner;
  late String root;
  PluginProzess? plugin;

  setUp(() async {
    ordner = await tempOrdner('fenstermcp');
    root = pfad.join(ordner.path, 'kontext');
    await Directory(root).create();
  });

  tearDown(() async {
    await plugin?.beenden();
    plugin = null;
    await ordner.delete(recursive: true);
  });

  Future<PluginProzess> laufend({
    String? fenster,
    bool mitEinstellungen = true,
  }) async {
    plugin = await PluginProzess.starten(
      ordner: ordner,
      ort: mitEinstellungen ? art : null,
      fenster: fenster,
    );
    await plugin!.initialisieren();
    return plugin!;
  }

  test('ohne Einstellungen öffnet das Plugin das Fenster beim Start, mit dem Pfad der Datei', () async {
    final p = await laufend(mitEinstellungen: false);

    // Der Start ist abgeschlossen, wenn das Plugin antwortet; das Öffnen läuft
    // unmittelbar danach, deshalb wird kurz auf den Aufruf gewartet.
    await _warteAuf(() => p.fensterAufrufe.isNotEmpty);

    expect(p.fensterAufrufe, ['--einstellungen ${p.einstellungen.path}']);
  });

  /// Startet das Plugin mit einem wartenden Fenster, lässt es durch [ende]
  /// enden und prüft, dass auch das Fenster fort ist.
  Future<void> fensterEndetMit(
    Future<void> Function(PluginProzess) ende,
  ) async {
    final pidDatei = pfad.join(ordner.path, 'fenster-pid');
    final skript = File(pfad.join(ordner.path, 'wartendes-fenster'));
    await skript.writeAsString(
      '#!/bin/sh\necho \$\$ > $pidDatei\nexec sleep 30\n',
    );
    Process.runSync('chmod', ['755', skript.path]);
    final p = await laufend(fenster: skript.path, mitEinstellungen: false);
    await _warteAuf(
      () =>
          File(pidDatei).existsSync() &&
          File(pidDatei).readAsStringSync().trim().isNotEmpty,
    );
    final fensterPid = int.parse(File(pidDatei).readAsStringSync().trim());

    await ende(p);
    await p.prozess.exitCode.timeout(const Duration(seconds: 10));

    final ps = Process.runSync('ps', ['-p', '$fensterPid', '-o', 'pid=']);
    expect(
      (ps.stdout as String).trim(),
      isEmpty,
      reason: 'das Fenster läuft nicht mehr',
    );
  }

  test(
    'endet die Standardeingabe des Plugins, endet auch das offene Fenster',
    () async {
      await fensterEndetMit((p) => p.stdinSchliessen());
    },
  );

  test(
    'endet das Plugin durch SIGTERM, endet auch das offene Fenster',
    () async {
      await fensterEndetMit((p) async => p.prozess.kill());
    },
  );

  test(
    'endet das Plugin durch SIGINT, endet auch das offene Fenster',
    () async {
      await fensterEndetMit((p) async => p.prozess.kill(ProcessSignal.sigint));
    },
  );

  test('mit Einstellungen öffnet der Start kein Fenster', () async {
    final p = await laufend();

    await p.werkzeug('context_list', {'pfad': ''});

    expect(p.fensterAufrufe, isEmpty);
  });

  test('antwortet der Ort nicht, öffnet das Plugin das Fenster einmal, nicht bei jedem Aufruf', () async {
    final p = await laufend();
    await p.werkzeug('context_list', {'pfad': ''});
    await p.ausfallen();

    final erster = await p.werkzeug('context_list', {'pfad': ''});
    final zweiter = await p.werkzeug('context_list', {'pfad': ''});

    expect(erster['isError'], isTrue);
    expect(zweiter['isError'], isTrue);
    expect(p.fensterAufrufe, hasLength(1));
  });

  test(
    'nach Wiederherstellung und einem neuen Ausfall öffnet es wieder',
    () async {
      final p = await laufend();
      await p.ausfallen();
      await p.werkzeug('context_list', {'pfad': ''});
      await p.wiederherstellen();
      final ok = await p.werkzeug('context_list', {'pfad': ''});
      expect(ok['isError'], isNot(isTrue));

      await p.ausfallen();
      await p.werkzeug('context_list', {'pfad': ''});

      // Das Ersatz-Fenster schreibt seinen Aufruf erst, nachdem es gestartet
      // ist; auf einem langsamen Rechner (macOS) kommt die Zeile etwas später
      // als die Antwort des Werkzeugs.
      final bis = DateTime.now().add(const Duration(seconds: 3));
      while (p.fensterAufrufe.length < 2 && DateTime.now().isBefore(bis)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(p.fensterAufrufe, hasLength(2));
    },
  );

  test('erneute und gleichzeitige Aktionen öffnen kein zweites Fenster, auch bei Ausfall', () async {
    final skript = File(pfad.join(ordner.path, 'offenes-fenster'));
    await skript.writeAsString(
      '#!/bin/sh\necho offen >> ${pfad.join(ordner.path, 'fenster-aufrufe.txt')}\nexec sleep 30\n',
    );
    Process.runSync('chmod', ['755', skript.path]);
    final p = await laufend(fenster: skript.path);
    await p.ausfallen();
    final antworten = await Future.wait([
      p.anfragen('moocp/aktion', {'kennung': 'fenster'}),
      p.anfragen('moocp/aktion', {'kennung': 'fenster'}),
    ]);
    expect(antworten, [isEmpty, isEmpty]);
    await _warteAuf(() => p.fensterAufrufe.isNotEmpty);
    expect(await p.anfragen('moocp/aktion', {'kennung': 'fenster'}), isEmpty);
    expect(p.fensterAufrufe, hasLength(1));
  });

  test(
    'Profilbenachrichtigungen ändern weder Fenster noch Kontextbereich',
    () async {
      final p = await laufend();
      for (final zustand in [
        'angemeldet',
        'abgemeldet',
        'ausgeschaltet',
        'entfernt',
      ]) {
        await p.anfragen('notifications/moocp/profil', {
          'profil': 'moodle',
          'zustand': zustand,
        });
      }
      expect(
        (await p.werkzeug('context_list', {'pfad': ''}))['isError'],
        isNot(isTrue),
      );
      expect(p.fensterAufrufe, isEmpty);
    },
  );

  for (final endePerMcp in [true, false]) {
    test(
      '${endePerMcp ? 'Endebenachrichtigung' : 'Geschlossene Standardeingabe'} beendet ein SIGTERM ignorierendes Fenster vor moocps Frist',
      () async {
        final pidDatei = File(pfad.join(ordner.path, 'hartnaeckig-pid'));
        final skript = File(pfad.join(ordner.path, 'hartnaeckiges-fenster'));
        await skript.writeAsString(
          '#!/bin/sh\ntrap "" TERM\necho \$\$ > ${pidDatei.path}\nexec sleep 30\n',
        );
        Process.runSync('chmod', ['755', skript.path]);
        final p = await laufend(fenster: skript.path);
        await p.anfragen('moocp/aktion', {'kennung': 'fenster'});
        await _warteAuf(
          () =>
              pidDatei.existsSync() &&
              pidDatei.readAsStringSync().trim().isNotEmpty,
        );
        final pid = int.parse(pidDatei.readAsStringSync().trim());
        final zeit = Stopwatch()..start();
        if (endePerMcp) {
          await p.anfragen('notifications/moocp/ende', null);
        } else {
          await p.stdinSchliessen();
        }
        await p.prozess.exitCode.timeout(const Duration(seconds: 3));
        expect(zeit.elapsed, lessThan(const Duration(seconds: 3)));
        expect(
          (Process.runSync('ps', ['-p', '$pid', '-o', 'pid=']).stdout as String)
              .trim(),
          isEmpty,
        );
      },
    );
  }

  test('Einstellungen, Schlüsselbundkonto und Ausstand im Format 0.1.1 bleiben nutzbar', () async {
    final p = await laufend();
    final ausstand = Directory(pfad.join(ordner.path, 'ausstand'));
    await ausstand.create();
    // Unverändertes Dateiformat von 0.1.1, ohne das neue Plugin zum Erzeugen
    // des Ausstands zu benutzen. WebDAV liest das alte Konto im Fake-Schlüsselbund.
    await File(pfad.join(ausstand.path, '1760000000000000-aabbccdd.json'))
        .writeAsString(
          jsonEncode({
            'id': '1760000000000000-aabbccdd',
            'zeit': '2026-10-09T08:53:20.000Z',
            'ort': art == Ortsart.lokal
                ? 'lokal:$root'
                : 'webdav:${p.webdav!.adresse}',
            'pfad': 'journal/2026-10-09.md',
            'inhalt': 'Eintrag aus 0.1.1.\n',
            'art': 'journal',
            'zusammenfassung': 'Aufbewahrter Journaleintrag.',
            'version': null,
            'anhaengen': true,
          }),
        );
    final start = PluginProzess.text(await p.werkzeug('context_start', {}));
    expect(start, contains('journal/2026-10-09.md'));
    final wiederholt = PluginProzess.text(
      await p.werkzeug('context_start', {'wiederholen': true}),
    );
    expect(wiederholt, contains('written and verified'));
    final gelesen = PluginProzess.text(
      await p.werkzeug('context_read', {'pfad': 'journal/2026-10-09.md'}),
    );
    expect(gelesen, contains('Eintrag aus 0.1.1.'));
    expect(
      PluginProzess.text(await p.werkzeug('context_start', {})),
      isNot(contains('1760000000000000-aabbccdd')),
    );
  });

  group('moocp/aktion fenster', () {
    test('öffnet das Fenster, und die Antwort enthält keinen Wert der Einstellungen', () async {
      final p = await laufend();

      final ergebnis = await p.anfragen('moocp/aktion', {'kennung': 'fenster'});

      expect(ergebnis['isError'], isNot(isTrue));
      final text = PluginProzess.text(ergebnis);
      expect(ergebnis, isEmpty);
      expect(text, isNot(contains(testPasswort)));
      expect(text, isNot(contains(testBenutzer)));
      expect(text, isNot(contains(root)));
      expect(text, isNot(contains(p.einstellungen.path)));
      if (art == Ortsart.webdav) {
        expect(text, isNot(contains(p.webdav!.adresse.toString())));
      }
      expect(p.fensterAufrufe, hasLength(1));
    });

    test('fehlt das Programm des Fensters, meldet die Antwort das als Fehler, ohne Pfad', () async {
      final p = await laufend(fenster: '/gibt/es/nicht/kontext_einstellungen');

      final ergebnis = await p.anfragen('moocp/aktion', {'kennung': 'fenster'});

      expect(ergebnis['isError'], isTrue);
      expect(ergebnis, {'isError': true});
      expect(PluginProzess.text(ergebnis), isNot(contains('/gibt/es/nicht')));
      await _warteAuf(
        () => p.fehlerausgabe.toString().contains('/gibt/es/nicht'),
      );
    });
  });
}

/// Wartet kurz, bis [bedingung] wahr ist, und scheitert nach zwei Sekunden.
Future<void> _warteAuf(bool Function() bedingung) async {
  final ende = DateTime.now().add(const Duration(seconds: 2));
  while (!bedingung()) {
    if (DateTime.now().isAfter(ende)) fail('Bedingung nicht erreicht');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}
