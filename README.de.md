# CBS-Diagnose und Datenschutzfilter

![CBS-Diagnose und Datenschutzfilter – ursprünglicher Fall KB5143899, Fehler 0x800f081f](assets/cbs-diagnostics-header.png)

[English](README.md) · **Deutsch**

Windows-Updatefehler nachvollziehbar untersuchen und Diagnoseberichte vor dem Teilen auf persönliche Angaben prüfen: Dafür sind diese vier lokalen Skripte gedacht.

> **Wichtig:** Dieses Paket führt keine Windows-Reparatur durch. Es verändert keine Windows-Dateien, Manifeste, Registrierungseinstellungen, Dienste oder installierten Updates. Geschrieben werden ausschließlich neue lokale Diagnoseberichte und bereinigte Kopien. Es werden keine Berichte automatisch hochgeladen und keine Reparaturdateien heruntergeladen.

**Status:** frühe Community-Version für Diagnose und Berichtsbereinigung. Die eigenen Skripte und die Dokumentation stehen unter der MIT-Lizenz. Das Titelbild ist eine KI-generierte Illustration, kein echter Diagnosebericht oder Testnachweis.

## Ordnerstruktur

| Ordner | Inhalt |
|---|---|
| [Diagnose](Diagnose/README.md) | Diagnoseskript und zugehörige Startdatei |
| [Datenschutz](Datenschutz/README.md) | Bereinigungsskript und zugehörige Startdatei |
| [Reparatur](Reparatur/README.md) | Vorhandene historische Fallberichte; kein ausführbarer Reparaturhelfer |
| [Dokumentation](Dokumentation/README.md) | Prüfstand, KI-Unterstützung und Quellenhinweise |

Lizenz, rechtliche und Sicherheitshinweise, Änderungsverlauf und Skriptprüfsummen bleiben im Hauptordner. Die Startdateien bleiben jeweils bei ihrem PowerShell-Skript. Die Ordnernamen sind in beiden Sprachfassungen identisch.

## Ausgangspunkt und Ziel

Ausgangspunkt war ein eigener Fall: **KB5143899 scheiterte mit `0x800f081f` (`CBS_E_SOURCE_MISSING`)**. In den CBS-Protokollen wurden zwei fehlende HvService-Sprachmanifeste der Version `10.0.26100.1` für `en-US` und `de-DE` gefunden. Der historische Reparaturbericht beschreibt anschließend die erfolgreiche Installation auf diesem einen PC.

Der Fehlercode allein bedeutet jedoch nicht, dass bei jedem Betroffenen dieselben Dateien fehlen. Andere Komponenten, Paketabhängigkeiten oder nicht passende Reparaturquellen können eine andere Untersuchung und einen anderen Lösungsweg erfordern. Auch die gleiche KB-Nummer macht zwei Fälle nicht automatisch gleich.

Dieses Paket sammelt deshalb nachvollziehbare Befunde. Die allgemeine CBS-Auswertung ist von der speziellen Prüfung der beiden HvService-Referenzdateien getrennt. Es handelt sich nicht um ein universelles Werkzeug zur Behebung aller Windows-Updatefehler.

## Unser ursprünglicher Fall in Kürze

Betroffen war Windows 11 Home/Core, AMD64, Build 26300.10251. KB5143899 scheiterte mit 0x800f081f. Die Untersuchung führte zu zwei fehlenden HvService-Basissprachmanifesten der Version 10.0.26100.1 für en-US und de-DE; neuere verwandte Manifeste waren bereits vorhanden.

Zwei archivierte DISM-Versuche mit Reparaturquellen endeten mit Exitcode 0, während die konkreten Dateien weiterhin fehlten. Passende Quelldateien wurden getrennt gefunden, Identitäten und Hashes geprüft und vorhandene verwandte Manifeste vor der gezielten historischen Wiederherstellung inventarisiert. Vor dem gesondert freigegebenen Windows-Eingriff wurde das Kopieren und Entfernen im Laborordner erprobt.

Nach dem Ergänzen der beiden Dateien erreichte das Update den Zustand InstallPending. Erst nach dem Neustart dokumentierten die Nachweise Build 26300.10253 und das Zielpaket als Installed. Die gespeicherten Ausgaben von DISM ScanHealth und SFC verifyonly meldeten anschließend keine Beschädigung beziehungsweise Integritätsverletzungen; die abgefragten Neustartmarkierungen waren false.

Der [vollständige Fallbericht](Reparatur/CASE-STUDY.de.md) enthält genaue Identitäten, Referenzhashes, Ablauf und Nachweisgrenzen. Dafür wurden Archivunterlagen geprüft; Windows-Reparatur und Gesundheitsprüfungen wurden nicht wiederholt. Der Verlauf stützt den Manifest-Hinweis, beweist aber keine ausschließliche Ursache oder vollständige Reparatur auf einem zweiten betroffenen PC.

## Rückmeldungen und Änderungsverlauf

Unter [Neues Issue](https://github.com/charlie508010/CBS-Diagnostics-and-Report-Privacy/issues/new/choose) die deutsche oder englische Diagnosevorlage wählen. Sie fragt Systemversion, Update-/Fehlerangaben und nur die notwendigen Befunde ab. Ausschließlich manuell geprüfte, bereinigte Kopien anhängen; keine privaten Originalprotokolle oder Windows-Nutzdateien hochladen.

Der veröffentlichte Änderungsverlauf steht in [CHANGELOG.de.md](CHANGELOG.de.md). Die Skripte bleiben einzeln im Repository verfügbar; ein zusätzliches fertiges Downloadpaket wird nicht angeboten.

## Was macht welches Skript?

| Datei | Aufgabe | Was wird geschrieben? |
|---|---|---|
| [Windows-CBS-Diagnostic.ps1](Diagnose/Windows-CBS-Diagnostic.ps1) | Windows-Stand, unterstützte CBS-Fehlermuster und Komponentenidentitäten auswerten | Neue Diagnoseberichte |
| [Start-Windows-CBS-Diagnostic.cmd](Diagnose/Start-Windows-CBS-Diagnostic.cmd) | Das Diagnoseskript mit Windows PowerShell starten und den Prozess-Exitcode anzeigen | Keine eigenen Berichte; das gestartete Diagnoseskript schreibt sie |
| [Protect-DiagnosticReports.ps1](Datenschutz/Protect-DiagnosticReports.ps1) | Erkannte persönliche Angaben in vorhandenen Diagnoseberichten durch Platzhalter ersetzen | Neue bereinigte Kopien und eine Prüfzusammenfassung |
| [Start-Report-Privacy.cmd](Datenschutz/Start-Report-Privacy.cmd) | Das Bereinigungsskript starten; dort den Berichtsordner angeben | Keine eigenen Berichte; das gestartete Bereinigungsskript schreibt die Kopien |

### Windows-CBS-Diagnostic.ps1 – die Diagnose

Das Skript liest Windows-Edition, Version, Build und Architektur sowie die ausgewählten CBS-Protokolle. In unterstützten Einträgen sucht es nach Hinweisen auf fehlende Quellen, nicht auflösbare Komponenten und fehlende Manifeste.

Soweit im Protokoll vorhanden, erfasst es Komponenten- oder Paketnamen, Version, Architektur, Sprache und Publisher-Token. Host- und Gastarchitektur werden getrennt berücksichtigt. Bei vollständigen Komponentenidentitäten werden Manifest- und Nutzdatenordner getrennt auf Vorhandensein geprüft. Nicht vorhandene Identitätsbestandteile werden nicht erfunden.

Zusätzlich kontrolliert es die beiden bekannten HvService-Manifeste: vorhanden, fehlend oder nicht lesbar sowie Größe und SHA-256 im Vergleich zur dokumentierten Referenz. Eine abweichende Prüfsumme wird als Abweichung gemeldet, nicht automatisch als beschädigte Datei bewertet. Fehlende Referenzdateien allein beweisen ebenfalls keinen Fehler.

Das Skript beginnt keine Reparatur, ruft weder DISM noch SFCFix auf und verändert die untersuchten Dateien nicht.

### Start-Windows-CBS-Diagnostic.cmd – die Startdatei

Diese Datei startet `Windows-CBS-Diagnostic.ps1` mit der installierten Windows PowerShell und zeigt anschließend den Exitcode des Prozesses an. Das Fenster wartet auf einen Tastendruck, damit die Ausgabe gelesen werden kann.

Die Startdatei fordert nicht automatisch Administratorrechte an und verwendet keinen Ausführungsrichtlinien-Bypass. Beide Diagnosedateien müssen mit ihren vorgegebenen Namen im selben Ordner liegen.

### Protect-DiagnosticReports.ps1 – die Bereinigung

Das Skript verarbeitet gezielt `Diagnose.txt`, `Diagnose.json` und gegebenenfalls `Befunde.csv` aus einem angegebenen Berichtsordner. Es verändert nicht die Originalberichte und durchsucht nicht beliebige andere Dateien des Computers.

Es ersetzt erkannte Angaben wie Benutzerprofilnamen, lokale Benutzer-/Rechnernamen, E-Mail-Adressen, Windows-SIDs, Netzwerkpfade, IP-/MAC-Adressen, Internetadressen und erkennbare Zugangsdaten durch Platzhalter. Zusätzliche bekannte Namen oder Zeichenfolgen können optional angegeben werden.

Technische Angaben wie Komponentenidentitäten, Prüfsummen, Fehlercodes und Zeitpunkte sollen erhalten bleiben. Erkannte technische Versionsnummern werden nicht pauschal wie IP-Adressen behandelt. Die Ergebnisse werden in einem neuen Ordner gespeichert. Vorhandene Ausgabeordner werden nicht überschrieben; Originalberichte werden vor und nach der Verarbeitung auf unveränderten Inhalt geprüft.

Die anschließende Kontrolle betrifft nur die eingebauten Erkennungsmuster. **Sie garantiert keine vollständige Anonymisierung.**

### Start-Report-Privacy.cmd – die Startdatei zur Bereinigung

Diese Datei startet `Protect-DiagnosticReports.ps1`. Das Bereinigungsskript fragt nach dem Ordner, in dem die Diagnoseberichte liegen. Danach wird der Pfad des neuen Ordners mit den bereinigten Kopien angezeigt.

Auch diese Startdatei ändert keine Ausführungsrichtlinie und lädt nichts hoch. Beide Bereinigungsdateien müssen im selben Ordner liegen.

## Voraussetzungen

- Windows mit Windows PowerShell 5.1. Die beschriebenen Prüfungen wurden unter Windows PowerShell `5.1.26100.10248` ausgeführt.
- Ein lokaler, beschreibbarer Ordner außerhalb des Windows-Verzeichnisses.
- Leserechte für die ausgewählten Protokolle und Referenzdateien.

Andere Windows-Stände können andere Protokollformate oder Berechtigungen haben. Die Diagnose ist nicht auf den Ausgangsbuild des alten Reparaturpiloten beschränkt; daraus folgt keine Zusicherung für jede Windows-Version oder Architektur.

Bei verweigertem Logzugriff zunächst den Code und die Fehlermeldung prüfen und dann entscheiden, ob Administratorrechte erforderlich sind. Sicherheitssoftware oder Ausführungsrichtlinien dafür nicht deaktivieren. Bei einer Warnung nicht einfach eine Fehlmeldung unterstellen.

## Schritt für Schritt

1. Das Diagnosepaar unter Diagnose/ und das Bereinigungspaar unter Datenschutz/ speichern. Jede Startdatei muss neben ihrem PowerShell-Skript liegen. Den Quellcode vor der Ausführung ansehen.
2. `Diagnose/Start-Windows-CBS-Diagnostic.cmd` öffnen.
3. Den angezeigten neuen Berichtsordner unter `Diagnose/Protokolle` merken und `Diagnose.txt` lesen.
4. Vor einer Weitergabe `Datenschutz/Start-Report-Privacy.cmd` öffnen.
5. Den vollständigen Pfad des gerade erzeugten Berichtsordners eingeben.
6. Die Kopien im neuen Unterordner `Bereinigt_…` manuell kontrollieren.
7. Ausschließlich die kontrollierten Kopien oder einen benötigten Auszug weitergeben.

Wer die Dateien als `.txt`-Anhänge aus Microsoft Q&A herunterlädt, muss im Explorer Dateinamenerweiterungen einblenden und jeweils nur die letzte Endung `.txt` entfernen. Bei den normalen GitHub-Skriptdateien ist keine Umbenennung erforderlich.

### Optionale direkte Aufrufe

In PowerShell aus dem Hauptordner des Repositorys ausführen. Die Beispielpfade durch die eigenen Ordner ersetzen:

```powershell
.\Diagnose\Windows-CBS-Diagnostic.ps1
.\Diagnose\Windows-CBS-Diagnostic.ps1 -LogPath 'E:\CBS-Logs'
.\Datenschutz\Protect-DiagnosticReports.ps1 -ReportDirectory 'E:\CBS-Berichte\Diagnose'
.\Datenschutz\Protect-DiagnosticReports.ps1 -ReportDirectory 'E:\CBS-Berichte\Diagnose' -AdditionalSensitiveText 'Beispielname','Beispielfirma'
```

## Welche Ergebnisdateien entstehen?

| Datei | Inhalt |
|---|---|
| `Diagnose.txt` | Lesbare Befunde, Referenzprüfung und Grenzen der Auswertung |
| `Diagnose.json` | Strukturierte Windows-, Komponenten-, Datei- und Abdeckungsdaten |
| `Befunde.csv` | Einzelne Komponentenbefunde, sofern welche erfasst wurden |
| `Privacy-Check.json` | Zusammenfassung der Ersetzungen und Grenzen der Bereinigung, im bereinigten Ordner |

Ein Exitcode `0` bedeutet, dass der jeweilige Prozess seine Berichte beziehungsweise Kopien erstellt hat. Er bescheinigt weder ein gesundes Windows noch eine vollständige Anonymisierung.

## Datenschutz: zusätzlich manuell prüfen

Die bereinigten Dateien in einem Texteditor öffnen und mit **Strg+F** nach eigenem Namen, Benutzernamen, Computername, Organisation, E-Mail-Domain, bekannten IP-Adressen und privaten Ordnernamen suchen.

Weitere Suchbegriffe sind `@`, `Users\`, `\\`, `UserName`, `ComputerName`, `HostName` und `S-1-5-21-`. Jeden Treffer im Zusammenhang prüfen: Platzhalter können bereits korrekt bereinigt sein, während ein nachfolgender Ordnername noch etwas Persönliches verrät.

Unbekannte Namen, Telefonnummern, Seriennummern und persönliche Freitexte können unentdeckt bleiben. Eine IP-Adresse, die zugleich einer erkannten technischen Versionsnummer entspricht, kann erhalten bleiben. Ein erfolgreicher automatischer Prüflauf ist deshalb keine Datenschutzfreigabe.

Verbliebene persönliche Angaben nur in den bereinigten Kopien ersetzen. Bei JSON und CSV Anführungszeichen und Trennzeichen erhalten. Nicht pauschal Buildnummern, Komponentenbezeichnungen, Prüfsummen, Fehlercodes und Protokollzeitpunkte entfernen.

## Grenzen der Diagnose

Standardmäßig werden die **sechs zuletzt geänderten unkomprimierten CBS-Protokolle** untersucht, jeweils höchstens die **letzten 16 MiB**. Die allgemeine Befundliste ist standardmäßig auf **500 Einträge** begrenzt. Kürzungen und nicht untersuchte CAB-Archive werden ausgewiesen.

Eine unvollständige Prüfung kann einen Fehler übersehen. Ein alter Fehler kann weiterhin in Protokollen stehen, obwohl die betreffenden Dateien inzwischen vorhanden sind. Ebenso beweisen vorhandene Dateien nicht deren vollständige Einbindung in den Windows-Komponentenspeicher.

Eine zeitliche Nähe von Logzeilen ist ein Hinweis für die Untersuchung, kein alleiniger Ursachenbeweis. Der Bericht bestätigt weder den gesamten Paket-/Registryzustand noch die allgemeine Windows-Integrität. Das Feld `OriginalRepairHelperVersionMatch` betrifft nur die historische Versionsgrenze des alten Helfers und erlaubt keine Reparatur.

## Wir möchten die Diagnose erweitern

Wir möchten weitere nachvollziehbare Fehlerbilder aufnehmen. **`0x800f081f` kann bei unterschiedlichen fehlenden Komponenten oder Quellen auftreten; ein einziger Reparaturweg passt deshalb nicht automatisch zu allen Fällen.**

Hilfreich sind bereinigte Beispiele mit Windows-Edition, Build und Architektur, betroffener KB-Nummer, genauem Fehlercode, Zeitpunkt des Versuchs, benannter Komponenten-/Paketidentität und dem tatsächlichen Ergebnis bereits durchgeführter Schritte. Bitte nur die nötigen, manuell kontrollierten Auszüge teilen, keine kompletten privaten Archive oder Zugangsdaten.

So können Erkennungsmuster, Erklärungen und Tests für zusätzliche Fälle ergänzt werden. Neue Fälle müssen zuerst untersucht und einzeln geprüft werden. Eine Erweiterung der Diagnose ist keine automatische Freigabe von Reparaturen oder weiteren Windows-Versionen. Rückmeldungen zu nachvollziehbaren Fällen können über die Issues dieses Repositories gesammelt werden.

## Prüfstand und offene Nachweise

In der übergeordneten Prüffassung bestanden **82 interne Fälle**: 29 bestehende Diagnoseprüfungen, 14 Datenschutzprüfungen, 35 neue Parser-/Vorprüfungsfälle und vier isolierte Einstiegstests des separaten Reparaturpiloten.

Diese Zahl betrifft nicht ausschließlich die vier hier enthaltenen Skripte. Details stehen in [EVIDENCE.md](Dokumentation/EVIDENCE.md). Auf dem bereits aktualisierten ursprünglichen PC wurden Diagnose und Berichtskopien erstellt. Eine vollständige Reparatur wurde dabei nicht durchgeführt.

Eine unabhängige Sicherheitsprüfung und die Bestätigung des vollständigen Reparaturwegs auf einem zweiten betroffenen PC fehlen weiterhin. Keine dieser Prüfungen ist eine Virenfreiheitsbescheinigung oder eine Garantie für alle Systeme.

## Sicherheit, Lizenz und rechtliche Hinweise

Das ist ein unabhängiges Community-Projekt. Es wird nicht als offizielles, von Microsoft oder OpenAI geprüftes beziehungsweise unterstütztes Werkzeug dargestellt. Entwicklung und Text wurden mit Unterstützung von OpenAI Codex erstellt; siehe [AI-ASSISTANCE.md](Dokumentation/AI-ASSISTANCE.md).

Es gibt keine zusätzliche Zusicherung, dass jede Diagnose richtig, jede persönliche Angabe entfernt oder das Werkzeug für jeden Einsatzzweck geeignet ist. Haftungsbeschränkungen können nur im gesetzlich zulässigen Umfang gelten. Ein Haftungshinweis ist kein vollständiger Haftungsschutz und ersetzt keine individuelle Rechtsprüfung.

Die eigenen Skripte und die Dokumentation stehen unter der [MIT-Lizenz](LICENSE). Nutzung, Änderung und Weitergabe sind damit auch kommerziell erlaubt, soweit die entsprechenden Rechte bestehen. Die vorgeschriebenen Lizenz- und Urheberhinweise müssen erhalten bleiben. Der vollständige unveränderte Lizenztext steht in `LICENSE`.

Windows-Manifeste, MUM-/CAT-Dateien, Updatepakete, ISO-Abbilder, SFCFix und der experimentelle Reparaturhelfer sind nicht enthalten. Eine eigene Projektlizenz überträgt keine Rechte an solchen fremden Dateien.

Weitere Informationen: [Rechtliche Hinweise](LEGAL-NOTICE.md), [Sicherheit und Datenschutz](SECURITY.md), [Fremdmaterial und Referenzen](Dokumentation/THIRD-PARTY-NOTICES.md).

## Ursprung

Der historische Einzelfall und die dazugehörige Diskussion sind bei [Microsoft Q&A](https://learn.microsoft.com/en-us/answers/a/13110138) dokumentiert. Das Titelbild dient nur der Illustration; seine dargestellten Logzeilen und Felder sind keine echten Belege.

## Prüfsummen der Skripte

[SHA256SUMS.txt](SHA256SUMS.txt) enthält die SHA-256-Prüfsummen der vier Skripte. Ein Vergleich zeigt, ob die heruntergeladenen Dateien mit diesem Stand übereinstimmen. Er beweist weder Virenfreiheit noch die Vertrauenswürdigkeit einer fremden Downloadquelle.

Beispiel in PowerShell im Hauptordner des Repositorys:

~~~powershell
Get-FileHash -LiteralPath .\Diagnose\Windows-CBS-Diagnostic.ps1 -Algorithm SHA256
~~~
