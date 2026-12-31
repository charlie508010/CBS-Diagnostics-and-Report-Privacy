# Changelog

English · [Deutsch](CHANGELOG.de.md)

This log records changes to the published repository. A documentation entry is not a new script version or a GitHub Release.

## 2026-12-31 — Repository layout

- Grouped the existing scripts into Diagnose/ and Datenschutz/, keeping each launcher beside its PowerShell script.
- Grouped historical case reports under Reparatur/ and supporting documentation under Dokumentation/.
- Updated navigation, usage paths, report-sharing instructions and checksum paths; executable script bytes are unchanged.
- Added folder indexes. No repair helper or ready-made download package was added.

## 2026-12-30 — Original case documentation

- Added English and German case studies covering system identifiers, the missing manifests, source checks, the targeted historical intervention and the post-reboot outcome.
- Re-read archived local records and distinguished process exit 0, missing-file state, InstallPending, Installed and health-check output.
- Added a case summary to both READMEs and linked the evidence review.
- Documentation only: scripts, checksums and licensing are unchanged; no repair or health scan was run and no download package was created.

## 2026-12-30 — Repository guidance

### Added

- English and German issue templates for script problems and diagnostic findings.
- Instructions for attaching only necessary, manually reviewed, redacted report copies.
- Explicit separation of update-attempt time, diagnostic time and historical log evidence.
- English and German changelogs, linked from both READMEs.

### Unchanged

- The four executable scripts and their published checksums.
- Diagnostic and privacy-filter limitations; no guarantee of complete anonymization or universal compatibility.

Scripts remain individually available in the repository. No separate ready-made download package or GitHub Release was created.

## 2026-12-30 — Initial repository publication

- Published Windows-CBS-Diagnostic.ps1 (header version 1.1) and its command launcher.
- Published Protect-DiagnosticReports.ps1 and its command launcher.
- Added English and German usage instructions, privacy review guidance and the illustrative header image.
- Added MIT licensing, legal and security notices, AI-assistance disclosure, third-party references and script checksums.
- Documented the scope and limitations of the existing internal verification in EVIDENCE.md.

The initial package contains diagnosis and report-redaction tools. It does not contain a Windows repair helper, Windows manifests, update packages, ISOs or SFCFix. The historical repair outcome on one PC does not establish a general repair.