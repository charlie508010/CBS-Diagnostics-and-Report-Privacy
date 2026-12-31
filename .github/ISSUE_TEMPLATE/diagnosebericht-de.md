---
name: "Diagnosebericht (Deutsch)"
about: "Skriptfehler melden oder einen manuell geprüften, bereinigten Diagnosebefund teilen."
title: "[Diagnose] "
---

## Vor dem Veröffentlichen

Dieses Issue und seine Anhänge sind öffentlich. Die Werkzeuge erstellen lokale Berichte; sie laden diese nicht hoch und reparieren Windows nicht.

- [ ] Ich habe die passenden Anleitungen und Grenzen in README.de.md gelesen.
- [ ] Ich teile nur notwendige Auszüge oder manuell geprüfte, bereinigte Kopien.
- [ ] Ich habe Namen, Benutzer-, Rechner- und Domänennamen, private Pfade, E-Mail-/IP-Adressen, Zugangsdaten und andere persönliche Angaben geprüft. Der Datenschutzfilter allein reicht nicht aus.

Keine ursprünglichen CBS-Protokolle, ursprünglichen Berichtsordner, Windows-Dateien, Manifeste, Updatepakete, ISOs oder Zugangsdaten hochladen. Wenn sich persönliche Angaben nicht sicher entfernen lassen, den Befund ohne Anhang beschreiben. Die Bereinigung garantiert keine vollständige Anonymisierung.

## Was ist passiert?

Bitte den Windows-Updatefehler oder das Problem mit dem Diagnose-/Datenschutzskript beschreiben.
Was wurde erwartet, und was ist tatsächlich passiert?

## System und Werkzeug

- Windows-Edition (Home/Pro/usw.):
- Windows-Version und vollständiger Build einschließlich UBR:
- Architektur (x64/ARM64/usw.):
- PowerShell-Version:
- Skriptdateiname:
- Skriptversion/Kopfkommentar oder Git-Commit (falls bekannt):
- Betroffenes Update (KB-Nummer):
- Genauer Fehlercode:
- Zeitpunkt des fehlgeschlagenen Updateversuchs mit Zeitzone:
- Zeitpunkt der Diagnosebericht-Erstellung mit Zeitzone:

## Relevante Befunde

- Vollständige Komponenten-/Paketidentität aus dem Bericht, falls vorhanden:
- Befund zu Manifest-/Nutzdaten-Vorhandensein:
- Hinweise auf begrenzte Protokollabdeckung, Kürzungen oder fehlende Leserechte:
- Gehört der Protokolleintrag zum aktuellen Fehlversuch oder zu einem älteren Versuch?
- Bereits versuchte Schritte und ihre tatsächlichen Ergebnisse:

Vorhandene Dateien, passende Namen und alte Fehlereinträge beweisen allein keine Ursache. Eine Reparatur aus einem anderen Fall nicht allein wegen desselben Fehlercodes übernehmen.

## Geprüfte Auszüge oder optionale Anhänge

Bitte bevorzugt einen möglichst kleinen relevanten Auszug als Codeblock einfügen. Falls erforderlich, kann stattdessen eine manuell geprüfte, bereinigte Berichtskopie angehängt werden.

1. Datenschutz/Start-Report-Privacy.cmd für den Diagnoseberichtsordner ausführen.
2. Die neuen Kopien unter Bereinigt_... öffnen und anhand von README.de.md manuell prüfen.
3. Nur notwendige Dateien aus diesem Unterordner teilen. Wenn GitHub eine Dateiendung nicht annimmt, eine zusätzliche Kopie mit angehängtem .txt erstellen; den Inhalt dabei unverändert lassen.
4. Im GitHub-Issue-Editor die geprüfte Kopie anhängen oder einen kurzen geprüften Auszug einfügen. Vorschau und Anhänge vor dem Absenden kontrollieren.

Kein ZIP des ursprünglichen Berichtsordners erstellen. Ein ZIP entfernt keine persönlichen Angaben. Ein geteilter Bericht ist keine Freigabe für Änderungen an Windows.

<!-- Hier nur die notwendigen, geprüften Befunde einfügen. Keine privaten Originalprotokolle einfügen. -->