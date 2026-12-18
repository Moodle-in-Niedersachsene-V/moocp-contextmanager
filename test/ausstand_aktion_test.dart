import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'harness.dart';

void main() => fuerJedenOrt((art) {
  late Directory ordner;
  late PluginProzess plugin;
  setUp(() async {
    ordner = await tempOrdner('ausstand-aktion');
    await Directory(p.join(ordner.path, 'kontext')).create();
    plugin = await PluginProzess.starten(ordner: ordner, ort: art);
    await plugin.initialisieren();
  });
  tearDown(() async {
    await plugin.beenden();
    await ordner.delete(recursive: true);
  });
  Future<Map<String, dynamic>> aktion() async =>
      plugin.anfragen('moocp/aktion', {
        'kennung': 'ausstand',
        '_meta': {'moocp/aufruf': testAufruf},
      });

  Future<void> vorbereiten() async {
    await plugin.ausfallen();
    await plugin.werkzeug('context_append', {
      'pfad': 'journal/day.md',
      'inhalt': 'Eintrag',
      'art': 'journal',
      'zusammenfassung': 'Eintrag festhalten',
    });
    await plugin.app.warteAufZustand({
      'zustand': 'problem',
      'text': 'Kontextbereich nicht erreichbar. 1 nicht gespeicherte Schreibvorgänge.',
    });
    await plugin.wiederherstellen();
    final ziel = File(p.join(plugin.root, 'journal/day.md'));
    await ziel.parent.create(recursive: true);
    await ziel.writeAsString('Vorher\n');
  }

  test('tools and pending action return while state endpoint stalls', () async {
    plugin.app.zustandSperre = Completer<void>();
    try {
      await plugin
          .werkzeug('context_list', {})
          .timeout(const Duration(seconds: 2));
      await plugin
          .werkzeug('context_write', {
            'pfad': 'plan.md',
            'inhalt': 'Plan',
            'art': 'new_file',
            'zusammenfassung': 'Plan speichern',
          })
          .timeout(const Duration(seconds: 2));
      await plugin
          .werkzeug('context_append', {
            'pfad': 'journal/day.md',
            'inhalt': 'Tag',
            'art': 'journal',
            'zusammenfassung': 'Tag speichern',
          })
          .timeout(const Duration(seconds: 2));
      expect(
        (await aktion().timeout(const Duration(seconds: 2)))['text'],
        contains('Keine'),
      );
      await plugin.ausfallen();
      await plugin
          .werkzeug('context_start', {})
          .timeout(const Duration(seconds: 2));
      await plugin.app.warteAufZustand({
        'zustand': 'problem',
        'text': 'Kontextbereich nicht erreichbar.',
      });
      expect(plugin.app.zustaende.length, lessThanOrEqualTo(2));
    } finally {
      plugin.app.zustandSperre!.complete();
      plugin.app.zustandSperre = null;
    }
  });

  test(
    'teacher appends chosen pending journal after mandatory confirmation',
    () async {
      await vorbereiten();
      plugin.app.stufe = 'keine';
      plugin.app.auswahlAntworten.addAll([0, 0]);
      final r = await aktion();
      expect(r['text'], contains('verified'));
      expect(
        await Directory(p.join(ordner.path, 'ausstand')).list().toList(),
        isEmpty,
      );
      expect(
        plugin.app.auswahlen.first['eintraege'].toString(),
        contains('journal/day.md'),
      );
      expect(plugin.app.freigaben.single['ab'], 'keine');
      expect(
        plugin.app.freigaben.single['zusammenfassung'],
        contains('journal/day.md'),
      );
      expect(plugin.app.freigabeAntworten.single['ohneFrage'], false);
      expect(
        PluginProzess.text(
          await plugin.werkzeug('context_read', {'pfad': 'journal/day.md'}),
        ),
        contains('Vorher\nEintrag\n'),
      );
      expect(
        PluginProzess.text(
          await plugin.werkzeug('context_start', {'wiederholen': true}),
        ),
        contains('nothing pending'),
      );
      expect((await aktion())['text'], contains('Keine'));
    },
  );
  test(
    'discard preserves the entry outside replay and clears pending state',
    () async {
      await vorbereiten();
      plugin.app.auswahlAntworten.addAll([0, 1]);
      final r = await aktion();
      expect(r['text'], contains('aufbewahrt'));
      expect(
        Directory(p.join(ordner.path, 'verworfen'))
            .listSync()
            .whereType<File>(),
        hasLength(1),
      );
      expect(
        PluginProzess.text(
          await plugin.werkzeug('context_read', {'pfad': 'journal/day.md'}),
        ),
        contains('Vorher\n'),
      );
      expect(
        PluginProzess.text(
          await plugin.werkzeug('context_start', {'wiederholen': true}),
        ),
        contains('nothing pending'),
      );
      await plugin.app.warteAufZustand({
        'zustand': 'in_ordnung',
        'text': 'Kontextbereich erreichbar. Keine offenen Schreibvorgänge.',
      });
    },
  );
  for (final antwort in ['abgelehnt', 'abgebrochen']) {
    test('$antwort keeps pending write and journal unchanged', () async {
      await vorbereiten();
      plugin.app.auswahlAntworten.addAll([0, 0]);
      plugin.app.antwort = antwort;
      expect((await aktion())['text'], contains('Nichts geändert'));
      expect(
        PluginProzess.text(await plugin.werkzeug('context_start', {})),
        contains('1 not yet saved'),
      );
      expect(
        await File(p.join(plugin.root, 'journal/day.md')).readAsString(),
        'Vorher\n',
      );
    });
  }
  for (final auswahl in [
    <int?>[null],
    <int?>[0, null],
  ]) {
    test('cancel selection $auswahl changes nothing', () async {
      await vorbereiten();
      plugin.app.auswahlAntworten.addAll(auswahl);
      expect((await aktion())['text'], contains('Nichts geändert'));
      expect(plugin.app.freigaben, isEmpty);
      expect(
        PluginProzess.text(await plugin.werkzeug('context_start', {})),
        contains('1 not yet saved'),
      );
    });
  }
  test('journal changed during confirmation stays pending', () async {
    await vorbereiten();
    plugin.app.auswahlAntworten.addAll([0, 0]);
    plugin.app.beiFreigabe = () =>
        File(p.join(plugin.root, 'journal/day.md'))
            .writeAsStringSync('Geändert\n');
    expect((await aktion())['text'], contains('Nichts angehängt'));
    expect(
      await File(p.join(plugin.root, 'journal/day.md')).readAsString(),
      'Geändert\n',
    );
    expect(
      PluginProzess.text(await plugin.werkzeug('context_start', {})),
      contains('1 not yet saved'),
    );
  });
  test('outage state contains only reachability and count and clears after recovery', () async {
    await plugin.ausfallen();
    await plugin.werkzeug('context_start', {});
    await plugin.app.warteAufZustand({
      'zustand': 'problem',
      'text': 'Kontextbereich nicht erreichbar.',
    });
    await plugin.wiederherstellen();
    await plugin.werkzeug('context_start', {});
    await plugin.app.warteAufZustand({
      'zustand': 'in_ordnung',
      'text': 'Kontextbereich erreichbar. Keine offenen Schreibvorgänge.',
    });
    final tools = (await plugin.anfragen('tools/list', {}))['tools'] as List;
    expect(tools.map((e) => e['name']), isNot(contains('context_ausstand')));
  });
  if (art == Ortsart.webdav) {
    test(
      'discard after failed readback preserves entry and append proof together',
      () async {
        await vorbereiten();
        plugin.app.auswahlAntworten.addAll([0, 0]);
        plugin.webdav!.vorSchreiben = (_) =>
            plugin.webdav!.statusFuerLesen = 503;
        expect((await aktion())['isError'], true);
        final dateien = await Directory(p.join(ordner.path, 'ausstand'))
            .list()
            .toList();
        expect(dateien, hasLength(2));
        final vorher = {
          for (final f in dateien)
            p.basename(f.path): await File(f.path).readAsString(),
        };
        plugin.webdav!.vorSchreiben = null;
        plugin.webdav!.statusFuerLesen = null;
        plugin.app.auswahlAntworten.addAll([0, 1]);
        expect((await aktion())['text'], contains('aufbewahrt'));
        expect(
          await Directory(p.join(ordner.path, 'ausstand')).list().toList(),
          isEmpty,
        );
        final verworfen = await Directory(p.join(ordner.path, 'verworfen'))
            .list()
            .toList();
        expect({
          for (final f in verworfen)
            p.basename(f.path): await File(f.path).readAsString(),
        }, vorher);
      },
    );

    test('failed readback keeps pending and retry verifies without a second append', () async {
      await vorbereiten();
      plugin.app.auswahlAntworten.addAll([0, 0]);
      plugin.webdav!.vorSchreiben = (_) {
        plugin.webdav!.statusFuerLesen = 503;
      };
      expect((await aktion())['isError'], true);
      plugin.webdav!.vorSchreiben = null;
      plugin.webdav!.statusFuerLesen = null;
      expect(
        PluginProzess.text(await plugin.werkzeug('context_start', {})),
        contains('1 not yet saved'),
      );
      plugin.app.auswahlAntworten.addAll([0, 0]);
      expect(
        (await aktion())['text'],
        contains('Bereits angehängt und verified'),
      );
      expect(
        await Directory(p.join(ordner.path, 'ausstand')).list().toList(),
        isEmpty,
      );
      expect(
        await File(p.join(plugin.root, 'journal/day.md')).readAsString(),
        'Vorher\nEintrag\n',
      );
      expect(
        plugin.webdav!.protokoll.where((r) => r.startsWith('PUT ')),
        hasLength(1),
      );
      expect(
        PluginProzess.text(await plugin.werkzeug('context_start', {})),
        contains('pending writes: none'),
      );
    });
  }
  test('non-journal and missing journal offer discard only', () async {
    await plugin.ausfallen();
    for (final ziel in ['plan.md', 'journal/missing.md']) {
      await plugin.werkzeug('context_append', {
        'pfad': ziel,
        'inhalt': 'Eintrag',
        'art': ziel == 'plan.md' ? 'new_file' : 'journal',
        'zusammenfassung': 'Eintrag festhalten',
      });
    }
    await plugin.wiederherstellen();
    await File(p.join(plugin.root, 'plan.md')).writeAsString('Plan');
    plugin.app.auswahlAntworten.addAll([0, null, 1, null]);
    await aktion();
    await aktion();
    expect(plugin.app.auswahlen[1]['eintraege'], ['Verwerfen']);
    expect(plugin.app.auswahlen[3]['eintraege'], ['Verwerfen']);
    expect(plugin.app.freigaben, isEmpty);
  });
  test('already saved journal is verified instead of appended twice', () async {
    await vorbereiten();
    await File(p.join(plugin.root, 'journal/day.md'))
        .writeAsString('Eintrag\n');
    plugin.app.auswahlAntworten.addAll([0, 0]);
    expect((await aktion())['text'], contains('verified'));
    expect(
      await File(p.join(plugin.root, 'journal/day.md')).readAsString(),
      'Eintrag\n',
    );
    expect(
      PluginProzess.text(await plugin.werkzeug('context_start', {})),
      contains('pending writes: none'),
    );
  });
  test('empty pending list reports no change without approval', () async {
    final r = await aktion();
    expect(r['text'], contains('Keine'));
    expect(plugin.app.auswahlen, isEmpty);
    expect(plugin.app.freigaben, isEmpty);
  });
});
