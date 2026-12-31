# Fallbericht: KB5143899, 0x800f081f und zwei fehlende HvService-Manifeste

[English](CASE-STUDY.md) · Deutsch · [Projektübersicht](../README.de.md)

Hier beschreiben wir den Verlauf auf einem einzelnen betroffenen PC. Es handelt sich nicht um eine allgemeine Windows-Reparaturanleitung. Die Reparatur fand am 27. Dezember 2026 statt. Für diesen Bericht wurden die archivierten lokalen Nachweise am 30. Dezember erneut gelesen. Dabei wurde weder eine Reparatur oder Updateinstallation noch eine Windows-Gesundheitsprüfung wiederholt.

## Ausgangslage

Auf dem ursprünglichen Windows-11-Home-PC scheiterte KB5143899 wiederholt mit `0x800f081f / CBS_E_SOURCE_MISSING`. Vor dem gezielten Eingriff waren folgende Systemangaben dokumentiert:

| Angabe | Dokumentierter Wert |
|---|---|
| EditionID | Core (Home) |
| DisplayVersion | 26H2 |
| Architektur | AMD64 / x64 |
| Build einschließlich UBR | 26300.10251 |
| Zielupdate | KB5143899 |

Diese Angaben stammen aus den Fallunterlagen. Daraus folgt keine Kompatibilitätszusage für andere Installationen.

Zuvor waren DISM, SFC, Reparaturquellen aus Windows-Abbildern und ein Offlineversuch ausprobiert worden, ohne das Updateproblem zu lösen. Einzelne Werkzeugaufrufe liefen durchaus erfolgreich durch. Genau diese Unterscheidung wurde wichtig: Ein erfolgreicher Prozess belegte nicht, dass die beiden konkret benötigten Dateien wieder vorhanden waren.

## Der entscheidende Diagnosehinweis

Die ursprüngliche Untersuchung ordnete den CBS-Fehler der Basiskomponente `hvservice.inf-languagepack` für zwei Sprachen zu. Eine gespeicherte lokale Vorprüfung bestätigte unabhängig davon, dass beide erwarteten Dateien unter `C:\Windows\WinSxS\Manifests` fehlten:

~~~text
amd64_hvservice.inf-languagepack_31bf3856ad364e35_10.0.26100.1_en-us_04431fd75d62922c.manifest
amd64_hvservice.inf-languagepack_31bf3856ad364e35_10.0.26100.1_de-de_5b5249de6e848667.manifest
~~~

Entscheidend war nicht nur die Bezeichnung „Hyper-V“ oder die sichtbare KB-Nummer. Architektur, Komponentenname, Publisher-Token, Basisversion und Sprache mussten zusammenpassen.

Neuere HvService-Sprachmanifeste waren bereits vorhanden. Sie ersetzten in diesem Fall die fehlenden Identitäten mit Version `10.0.26100.1` nicht. Auch verwandte Ressourcenmanifeste waren vorhanden; ein ähnlicher Dateiname machte sie nicht zu dem gesuchten Sprachpaketmanifest.

Das vollständige ursprüngliche CBS-Protokoll wird hier nicht veröffentlicht. Die archivierten Fehlbestandsprüfungen und späteren Ergebnisse stützen diesen Bericht. Aus diesem Repository lässt sich aber nicht jede ursprüngliche CBS-Zeile unabhängig rekonstruieren. Auf einem anderen PC muss deshalb zunächst dessen tatsächlich betroffene Komponente im passenden Protokoll zum fehlgeschlagenen Versuch ermittelt werden.

## Was die erfolglosen Versuche gezeigt haben

Zwei archivierte DISM-Versuche mit Reparaturquellen verdeutlichen das Problem:

| Archivierter Versuch | DISM-Prozess-Exitcode | Beide Zielmanifeste danach |
|---|---:|---|
| Reparaturquellentest, ungefähr 03:05 Uhr | 0 | Weiterhin nicht vorhanden |
| Vollquellentest, ungefähr 03:22 Uhr | 0 | Weiterhin nicht vorhanden |

Während der Untersuchung war außerdem ein ausstehender Servicing-/Neustartzustand dokumentiert. Dieser Zustand musste getrennt davon betrachtet werden, ob die Dateien existierten und ob das Zielupdate bereits abgeschlossen war.

Deshalb lautet die Aussage nicht „DISM ist immer fehlgeschlagen“. Nachweisbar ist: Die getesteten Versuche stellten die konkret fehlenden Identitäten nicht wieder her beziehungsweise lösten das Updateproblem nicht, obwohl einzelne Prozesse Exitcode 0 meldeten. Auch ein SFC-Ergebnis oder eine allgemeine SFCFix-Analyse ohne gezieltes Skript belegte für sich allein nicht, dass diese Identitäten für die Windows-Wartung verfügbar waren.

## Wie die Quelldateien gefunden und geprüft wurden

Das englische Manifest wurde aus einem Windows-Installationsabbild gewonnen. Der Herkunftsnachweis nennt eine offizielle englische Windows-ISO. Ein gesonderter Vergleich dokumentierte für genau diese englische Datei denselben SHA-256 im Home- und Pro-Abbildindex. Das stützte die Verwendung dieser konkreten Datei im Home-Fall; beliebige Editionen oder Abbildversionen werden dadurch nicht austauschbar.

Die deutsche Datei stammte aus einer getrennten vorhandenen Windows-Quelle. Der lokale Herkunftsnachweis dokumentierte zusätzlich Bytegleichheit mit der entsprechenden Datei in einem erhaltenen Windows-Abbild. Eine rein englische Quelle wurde nicht als ausreichender Nachweis für die deutsche Datei behandelt.

Für diesen Fall wurden folgende Referenzhashes festgehalten:

| Sprache | SHA-256 |
|---|---|
| en-US | `C0C25225701E8CC8CD0043096D307F035E33DB81B9FADCF427D4003CC34E4919` |
| de-DE | `20EDB4A8F84C992B217B587185FB86397EE69052485892EE74A1FC6745BCDE15` |

Diese Hashes kennzeichnen die in diesem Fall verwendeten Referenzbytes. Ein passender Hash ist keine Microsoft-Freigabe, kein Malware-Zertifikat und kein Beweis der Eignung für ein anderes System.

Das Repository liefert diese Manifeste und andere Microsoft-Nutzdateien nicht mit. Externe Quellen müssen getrennt unter den Bedingungen ihres Herausgebers beschafft werden. Ein Downloadpaket mit Reparaturdateien wird nicht angeboten.

## Der damalige Eingriff

Vor Schreibzugriffen auf Windows wurden die vorhandenen verwandten Manifeste, ihre Hashes und Berechtigungen sowie die fehlenden Zieldateien erfasst.

Das Kopieren und die Rücknahme wurden zunächst in einem lokalen Laborordner erprobt. Das prüfte den Dateiumgang, nicht eine Windows-Reparatur oder die Rücknahme eines installierten Updates.

Der anschließend gesondert freigegebene Windows-Eingriff verwendete SFCFix 3.0.2.1 mit einem gezielt auf die beiden fehlenden Basismanifeste begrenzten Skript. Das Protokoll dokumentiert den Kopiervorgang zwischen 04:16:58 und 04:17:03 Uhr. Die anschließende Prüfung meldete beide Zieldateien mit passenden Referenzhashes, keine geänderten zuvor inventarisierten Manifeste und eine nach dem ausgeführten Vergleich unveränderte Verzeichnis-ACL.

Das beschreibt den historischen Ablauf. Es ist keine Aufforderung, WinSxS-Besitzrechte zu übernehmen, diese Dateien auf einem anderen PC einzufügen oder einen privilegierten Helfer auszuführen. Die heute veröffentlichten Diagnose- und Datenschutzskripte führen solche Eingriffe nicht aus.

## Updatevorbereitung, Neustart und Abschlussprüfungen

Die Nachweise trennen die einzelnen Schritte:

| Schritt | Dokumentierter Befund |
|---|---|
| Nach dem gezielten Kopieren | Beide Basismanifeste vorhanden; Referenzhashes stimmten |
| Updateversuch, protokolliert um 04:21:44 Uhr, +01:00 | DISM-Exitcode 0; Zielpaket im Zustand `InstallPending` |
| Vor dem Neustart | Weiterhin Build 26300.10251; endgültige Bestätigung ausdrücklich offen |
| Später erfasste Startzeit | 27. Dezember, 04:24:53 Uhr, +01:00 |
| Abschließend erfasster Systemstand | Build 26300.10253, EditionID Core |
| Abschließender Zustand des Zielpakets | `Installed` |
| DISM ScanHealth | Exitcode 0; Ausgabe meldete keine Komponentenspeicherbeschädigung |
| SFC verifyonly | Exitcode 0; Ausgabe meldete keine Integritätsverletzungen |
| Abgefragte Neustartmarkierungen | CBS und Windows Update jeweils false |

Die vollständige Identität des Zielpakets lautete:

~~~text
Package_for_RollupFix~31bf3856ad364e35~amd64~~26100.10253.1.1
~~~

`InstallPending` wurde nicht als fertiges Ergebnis gewertet. Erst Paketstatus, Build und Prüfausgaben nach dem Neustart lieferten die späteren Nachweise. Das sind historische Ergebnisse des ursprünglichen PCs, keine neue Aussage über seinen heutigen Zustand oder einen anderen Rechner.

## Herkunft der Nachweise

Für diesen Bericht wurden die folgenden lokalen Archivdateien erneut gelesen. Vollständige Protokolle und private Arbeitsordner werden nicht mitgeliefert. Die Hashes kennzeichnen die aufbewahrten Originale; unveröffentlichte Nachweise werden dadurch nicht unabhängig zugänglich.

| Lokale Archivdatei | Enthaltener Nachweis | SHA-256 |
|---|---|---|
| `Backups/20261227_041657_8bb14e92/Vorher-Fehlend.json` | Beide Zielmanifeste vor dem Kopieren nicht vorhanden | `D594C149D171DE970693CA0250688DEC622B36A1907BEE18ABB3295F1D90A2EB` |
| `Windows-Pilot_20261227_041651/Ergebnis.json` | Datei-/Hashprüfung und Vergleiche nach dem Kopieren | `6D6DB2B047DDC7EDEAA8BB0104F65E0872D87147C2E4C179F1FD5DC84217B21A` |
| `Windows-Pilot_20261227_041651/Update-Ergebnis.json` | Erfolgreicher Prozess, aber noch InstallPending | `6CA8B7B43F0E342865C9D0D3DC927FB31634191FCF757D6B3B850F35B598F37A` |
| `Endpruefung_20261227_042843/Ergebnis.json` | Build, Exitcodes und Neustartmarkierungen nach dem Neustart | `F5BB04C64EF1BC09D127D557156ACA576D25ABF9BFC37C64BC7AA1AC7C5E3B89` |
| `Endpruefung_20261227_042843/Paketstatus.json` | Zielpaket im Zustand Installed | `91B52D4AF39A2498B599F3964DDFFA84029AC1675429AB2437B2C4B345191104` |

Die frühere öffentliche Diskussion steht bei [Microsoft Q&A](https://learn.microsoft.com/en-us/answers/a/13110138). Skriptprüfungen und ihre gesonderten Grenzen sind in [EVIDENCE.md](../Dokumentation/EVIDENCE.md) beschrieben. OpenAI Codex unterstützte Untersuchung und Formulierung; siehe [AI-ASSISTANCE.md](../Dokumentation/AI-ASSISTANCE.md).

## Was sich auf andere Fälle übertragen lässt

Der Verlauf ist damit vereinbar, dass die fehlenden Manifeste ein Hindernis waren. Er beweist weder eine ausschließliche Ursache noch, weshalb die Dateien verschwanden. Eine vollständige Reparatur auf einem zweiten betroffenen PC ist weiterhin nicht bestätigt. Auch ein Hyper-V-bezogener Komponentenname erklärt allein nicht die Entstehung des ursprünglichen Fehlers.

Für einen anderen Rechner müssen dessen Windows-/Buildangaben, Zeitpunkt des fehlgeschlagenen Versuchs, passende Komponentenidentität und aktueller Dateistand erfasst werden. Gleicher Fehlercode, gleiche KB-Nummer oder ähnliche Dateinamen reichen nicht. Das [Diagnoseskript](../README.de.md#was-macht-welches-skript) kann Befunde sammeln; begrenzte Protokollabdeckung und ältere Einträge müssen weiterhin berücksichtigt werden.

Nur notwendige, manuell geprüfte und bereinigte Auszüge über die [Diagnosevorlagen](https://github.com/charlie508010/CBS-Diagnostics-and-Report-Privacy/issues/new/choose) teilen. Weitere nachvollziehbare Fälle können Erkennung und Tests erweitern. Sie erweitern nicht automatisch die Reparaturkompatibilität.

Eine Dateisicherung und eine Rücknahmeprobe im Labor garantieren keinen Rollback einer teilweise installierten Windows-Aktualisierung. Es gibt keine allgemeine Reparatur- oder Anonymisierungsgarantie; die [rechtlichen und betrieblichen Grenzen](../LEGAL-NOTICE.md) gelten weiterhin.