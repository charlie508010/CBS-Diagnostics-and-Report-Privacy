# Diagnose / Diagnostics

[English overview](../README.md) · [Deutsche Übersicht](../README.de.md)

## English

This folder contains the existing read-only Windows CBS diagnostic tool:

- [Start-Windows-CBS-Diagnostic.cmd](Start-Windows-CBS-Diagnostic.cmd) launches the tool.
- [Windows-CBS-Diagnostic.ps1](Windows-CBS-Diagnostic.ps1) performs the analysis.

Keep these two files together. Reports are created under `Diagnose/Protokolle/` by default. To prepare report copies for sharing, use the separate [Datenschutz](../Datenschutz/README.md) folder and supply the report folder path.

Read the [requirements and limitations](../README.md#requirements) before running a script. No Windows repair or automatic upload is performed.

## Deutsch

Hier liegen die beiden vorhandenen Diagnosedateien. Die CMD-Datei startet das PowerShell-Skript; beide müssen zusammenbleiben. Neue Berichte entstehen standardmäßig unter `Diagnose/Protokolle/`.

Zum Bereinigen der Berichte vor dem Teilen den Bereich [Datenschutz](../Datenschutz/README.md) verwenden und den vollständigen Berichtsordner angeben. [Voraussetzungen und Grenzen](../README.de.md#voraussetzungen) vorher lesen. Die Diagnose repariert Windows nicht und lädt nichts automatisch hoch.