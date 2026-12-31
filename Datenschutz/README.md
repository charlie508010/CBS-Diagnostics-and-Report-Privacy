# Datenschutz / Report privacy

[English overview](../README.md) · [Deutsche Übersicht](../README.de.md)

## English

This folder contains the existing report-redaction tool:

- [Start-Report-Privacy.cmd](Start-Report-Privacy.cmd) launches the filter.
- [Protect-DiagnosticReports.ps1](Protect-DiagnosticReports.ps1) creates redacted report copies.

Keep these two files together. Enter the full path of a report folder produced by [Diagnose](../Diagnose/README.md). Copies are created in a new `Bereinigt_…` subfolder of that report folder; the originals are preserved.

The filter does not guarantee complete anonymization. Follow the [manual privacy review](../README.md#manual-privacy-review) before sharing. Nothing is uploaded automatically.

## Deutsch

Die CMD-Datei startet das vorhandene Bereinigungsskript; beide Dateien müssen zusammenbleiben. Den vollständigen Pfad des von [Diagnose](../Diagnose/README.md) erzeugten Berichtsordners angeben. Neue Kopien entstehen in dessen Unterordner `Bereinigt_…`; die Originalberichte bleiben erhalten.

Die automatische Bereinigung garantiert keine vollständige Anonymisierung. Vor jeder Weitergabe die [manuelle Datenschutzprüfung](../README.de.md#datenschutz-zusätzlich-manuell-prüfen) durchführen. Es wird nichts automatisch hochgeladen.