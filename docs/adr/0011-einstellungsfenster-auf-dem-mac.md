# E11 Einstellungsfenster auf dem Mac

Status: gilt. Die Regeln dazu stehen im Index der [CLAUDE.md](../../CLAUDE.md). Ergänzt [E8](0008-einstellungsfenster.md) für macOS; keine Ausnahme zu A1 bis A7. Die Prüfsumme der Zustimmung und die erlaubten relativen Verknüpfungen beschreibt E42 von moocp.

## Entscheidung

**Das Fenster als Bündel im Plugin-Ordner.** [E13](0013-plugin-schnittstelle-version-2.md) legt das unveränderte `kontext_einstellungen.app` unter `einstellungsfenster/` im Plugin-Ordner fest. Die relativen Framework-Verknüpfungen bleiben erhalten und werden von moocp geprüft. Das Plugin startet ausschließlich dieses Bündel; ein früherer Stand im Datenordner wird nie gestartet. Ein noch laufender Rest wird vor dem Öffnen beendet (E8). Fehlt das Programm, scheitert der Start; Gründe mit Pfaden gehen nur in die Fehlerausgabe.

**Ohne Sandbox.** Das Fenster liest und schreibt die Einstellungen im Datenordner des Plugins, ruft `security` auf und prüft die Verbindung zum WebDAV-Server. In der Sandbox läge der Datenordner im Container des Fensters, und das Plugin fände die Einstellungen nicht. Das Fenster kommt nicht aus dem App Store.

**Passwort lesen mit `-g`.** `security find-generic-password -w` gibt ein Passwort mit Zeichen außerhalb von ASCII als Hexziffern aus, ununterscheidbar von einem Passwort aus Hexziffern. Das Plugin liest deshalb mit `-g` die Zeile `password: "…"` bzw. `password: 0x… "…"` aus der Fehlerausgabe und dekodiert die Hexform als UTF-8 (ergänzt E4).

## Verworfen

Das Bündel außerhalb des Plugin-Ordners: Das gestartete Programm wäre nicht von der Zustimmung erfasst. Die Verknüpfungen im Bündel durch Kopien ersetzen: Ein Framework ohne `Versions/Current` ist für macOS kein gültiges Bündel, die Signatur bräche. Ein Fenster aus dem Datenordner wiederverwenden: Ein veränderter Stand liefe dann ohne Zustimmung.
