# Änderungsverlauf

[English](CHANGELOG.md) · Deutsch

Dieser Verlauf dokumentiert Änderungen am veröffentlichten Repository. Ein Dokumentationseintrag ist keine neue Skriptversion und kein GitHub-Release.

## 2026-12-31 — Ordnerstruktur

- Vorhandene Skripte unter Diagnose/ und Datenschutz/ eingeordnet; jede Startdatei bleibt bei ihrem PowerShell-Skript.
- Historische Fallberichte unter Reparatur/ und ergänzende Dokumentation unter Dokumentation/ zusammengefasst.
- Navigation, Bedienungspfade, Hinweise zum Teilen von Berichten und Prüfsummenpfade angepasst; Skriptbytes unverändert.
- Ordnerübersichten ergänzt. Kein Reparaturhelfer und kein zusätzliches fertiges Downloadpaket hinzugefügt.

## 2026-12-30 — Dokumentation des ursprünglichen Falls

- Deutschen und englischen Fallbericht mit Systemangaben, fehlenden Manifesten, Quellenprüfung, gezieltem historischem Eingriff und Ergebnis nach dem Neustart ergänzt.
- Lokale Archivnachweise erneut gelesen und Prozess-Exitcode 0, Dateifehlbestand, InstallPending, Installed und Ergebnisse der Gesundheitsprüfungen getrennt beschrieben.
- Kurze Fallzusammenfassung in beiden READMEs und Verweis auf die Nachweisprüfung ergänzt.
- Ausschließlich Dokumentation: Skripte, Prüfsummen und Lizenz unverändert; keine Reparatur oder Gesundheitsprüfung und kein zusätzliches Downloadpaket.

## 2026-12-30 — Hinweise im Repository

### Ergänzt

- Deutsche und englische Issue-Vorlagen für Skriptprobleme und Diagnosebefunde.
- Anleitung zum Anhängen ausschließlich notwendiger, manuell geprüfter und bereinigter Berichtskopien.
- Getrennte Angaben zu Updateversuch, Diagnosezeitpunkt und älteren Protokollbefunden.
- Deutscher und englischer Änderungsverlauf mit Verweisen in beiden READMEs.

### Unverändert

- Die vier ausführbaren Skripte und ihre veröffentlichten Prüfsummen.
- Die Grenzen der Diagnose und des Datenschutzfilters; keine Garantie vollständiger Anonymisierung oder allgemeiner Kompatibilität.

Die Skripte bleiben einzeln im Repository verfügbar. Es wurde kein zusätzliches fertiges Downloadpaket und kein GitHub-Release erstellt.

## 2026-12-30 — Erste Veröffentlichung des Repositorys

- Windows-CBS-Diagnostic.ps1 (Kopfkommentar: Version 1.1) mit zugehöriger Startdatei veröffentlicht.
- Protect-DiagnosticReports.ps1 mit zugehöriger Startdatei veröffentlicht.
- Deutsche und englische Bedienungsanleitungen, Hinweise zur manuellen Datenschutzprüfung und das illustrative Titelbild ergänzt.
- MIT-Lizenz, rechtliche und Sicherheitshinweise, Offenlegung der KI-Unterstützung, Verweise auf Drittanbieter und Skriptprüfsummen ergänzt.
- Umfang und Grenzen der bestehenden internen Prüfungen in EVIDENCE.md dokumentiert.

Der erste Stand enthält Diagnose und Berichtsbereinigung. Windows-Reparaturhelfer, Windows-Manifeste, Updatepakete, ISOs und SFCFix sind nicht enthalten. Die historische Reparatur auf einem einzelnen PC belegt keine allgemeine Reparaturlösung.