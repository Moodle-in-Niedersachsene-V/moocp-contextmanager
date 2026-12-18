# E11 Einstellungsfenster auf dem Mac und Installer

Status: gilt. Die Regeln dazu stehen im Index der [CLAUDE.md](../../CLAUDE.md). Ergänzt [E8](0008-einstellungsfenster.md) für macOS; keine Ausnahme zu A1 bis A7. Die Prüfsumme der Zustimmung und die erlaubten relativen Verknüpfungen beschreibt E42 von moocp.

## Entscheidung

**Das Fenster als Bündel im Plugin-Ordner.** [E13](0013-plugin-schnittstelle-version-2.md) legt das unveränderte `kontext_einstellungen.app` unter `einstellungsfenster/` im Plugin-Ordner fest. Die relativen Framework-Verknüpfungen bleiben erhalten und werden von moocp geprüft. Das Plugin startet ausschließlich dieses Bündel; ein früherer Stand im Datenordner wird nie gestartet. Ein noch laufender Rest wird vor dem Öffnen beendet (E8). Fehlt das Programm, scheitert der Start; Gründe mit Pfaden gehen nur in die Fehlerausgabe.

**Ohne Sandbox.** Das Fenster liest und schreibt die Einstellungen im Datenordner des Plugins, ruft `security` auf und prüft die Verbindung zum WebDAV-Server. In der Sandbox läge der Datenordner im Container des Fensters, und das Plugin fände die Einstellungen nicht. Das Fenster kommt nicht aus dem App Store.

**Passwort lesen mit `-g`.** `security find-generic-password -w` gibt ein Passwort mit Zeichen außerhalb von ASCII als Hexziffern aus, ununterscheidbar von einem Passwort aus Hexziffern. Das Plugin liest deshalb mit `-g` die Zeile `password: "…"` bzw. `password: 0x… "…"` aus der Fehlerausgabe und dekodiert die Hexform als UTF-8 (ergänzt E4).

**Installer als Paket.** `installer_mac.sh` baut `<kurzname>_setup_<Version>.pkg` (pkgbuild, productbuild) mit den Regeln des Installers aus dem Beispiel-Plugin von moocp: nur für den angemeldeten Benutzer und ohne Administratorrechte nach `~/Library/Application Support/moocp/plugins/<kurzname>`, Abbruch ohne moocp (Prüfung im Installer mit Text, dazu `preinstall`), der Plugin-Ordner wird vorher ganz geleert, kein Prozess wird beendet. Ein laufendes Plugin stört unter macOS nicht: Es behält seine geöffnete Datei. Das Paket ist nicht signiert; macOS warnt beim ersten Öffnen, und die Lehrkraft öffnet es über „Datenschutz & Sicherheit“. Was ein Paket installiert, trägt keine Quarantäne, also starten Plugin und Fenster danach ohne weitere Warnung. Nur Apple Silicon: `dart compile exe` übersetzt nur für den eigenen Prozessor. Einen Uninstaller im Plugin-Ordner gibt es nicht; deinstalliert wird durch Löschen des Ordners (README).

## Verworfen

Das Bündel außerhalb des Plugin-Ordners, vom Installer abgelegt: Das gestartete Programm wäre nicht von der Zustimmung erfasst. Die Verknüpfungen im Bündel durch Kopien ersetzen: Ein Framework ohne `Versions/Current` ist für macOS kein gültiges Bündel, die Signatur bräche. Ein Fenster aus dem Datenordner wiederverwenden: Ein veränderter Stand liefe dann ohne Zustimmung. Ein Abbild (`.dmg`) zum Ziehen: Die kopierten Dateien trügen die Quarantäne, und die Regeln für Installer aus dem Beispiel-Plugin (Ort fest, Ordner ganz ersetzen, Abbruch ohne moocp) hielte niemand ein. Ein signiertes und notarisiertes Paket: Es braucht ein Entwicklerkonto bei Apple, das das Projekt nicht hat.
