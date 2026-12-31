# CBS Diagnostics and Report Privacy

![CBS diagnostics and report privacy – original case KB5143899, error 0x800f081f](assets/cbs-diagnostics-header.png)

**English** · [Deutsch](README.de.md)

Local tools for investigating Windows servicing evidence and preparing report copies for sharing. Each script has a separate role, described below.

> **Important:** This package does not repair Windows. It does not modify Windows files, manifests, registry settings, services or installed updates. Its only writes are new local diagnostic reports and redacted copies. Reports are not uploaded automatically, and repair files are not downloaded.

**Status:** early community version for diagnostics and report redaction. Project-owned scripts and documentation are licensed under MIT. The header is an AI-generated illustration, not a real report or test result.

## Repository structure

| Folder | Contents |
|---|---|
| [Diagnose](Diagnose/README.md) | Diagnostic script and its launcher |
| [Datenschutz](Datenschutz/README.md) | Report-redaction script and its launcher |
| [Reparatur](Reparatur/README.md) | Existing historical case reports; no executable repair tool |
| [Dokumentation](Dokumentation/README.md) | Verification evidence, AI-assistance disclosure and third-party references |

Licensing, legal/security notices, changelogs and script checksums remain at repository level. Each launcher stays beside its PowerShell script. The folder names are the same in both language versions.

## Background and purpose

The starting point was an individual case in which **KB5143899 failed with `0x800f081f` (`CBS_E_SOURCE_MISSING`)**. CBS named two missing HvService language manifests at version `10.0.26100.1`, for `en-US` and `de-DE`. The historical case report describes a successful installation after restoring them on that one PC.

The error code does not establish that the same files are missing on every affected computer. Different components, package dependencies or unsuitable repair sources can require different investigations and remedies. Sharing a KB number does not make two underlying failures identical.

This package collects findings rather than applying that repair. General CBS findings are separate from the two specific HvService reference-file checks. It is not a universal Windows Update repair tool.

## Our original case in brief

The affected PC was Windows 11 Home/Core, AMD64, build 26300.10251. KB5143899 failed with 0x800f081f. The investigation identified two absent HvService base language manifests at version 10.0.26100.1, for en-US and de-DE; newer related manifests were already present.

Two archived source-based DISM attempts returned exit 0 while the exact files remained absent. Matching source files were located separately, their identities and hashes checked, and existing related manifests inventoried before a targeted historical restoration. A laboratory copy/removal test preceded the separately authorized Windows intervention.

After the two files were added, the update reached InstallPending. Only after reboot did the records show build 26300.10253 and the target package Installed. The saved DISM ScanHealth and SFC verifyonly outputs then reported no corruption/integrity violations; the queried restart flags were false.

Read the [full case study](Reparatur/CASE-STUDY.md) for exact identities, reference hashes, the sequence and evidence limits. Archived records were reviewed for that write-up; Windows repair and health checks were not repeated. The sequence supports the missing-manifest lead but does not establish exclusive causality or a complete repair on a second affected PC.

## Feedback and change history

Use [New issue](https://github.com/charlie508010/CBS-Diagnostics-and-Report-Privacy/issues/new/choose) and choose the English or German diagnostic-report template. It asks for the system version, update/error details and the minimum necessary evidence. Attach only manually reviewed, redacted copies; do not upload original private logs or Windows payload files.

See [CHANGELOG.md](CHANGELOG.md) for the published change history. The scripts remain individually available in this repository; no separate ready-made download package is provided.

## What each script does

| File | Role | Output |
|---|---|---|
| [Windows-CBS-Diagnostic.ps1](Diagnose/Windows-CBS-Diagnostic.ps1) | Inspect Windows information, supported CBS error patterns and component identities | New diagnostic reports |
| [Start-Windows-CBS-Diagnostic.cmd](Diagnose/Start-Windows-CBS-Diagnostic.cmd) | Launch the diagnostic script and show its process exit code | The launched script writes the reports |
| [Protect-DiagnosticReports.ps1](Datenschutz/Protect-DiagnosticReports.ps1) | Replace recognized personal details in diagnostic reports | New redacted copies and a summary |
| [Start-Report-Privacy.cmd](Datenschutz/Start-Report-Privacy.cmd) | Launch the privacy filter, which asks for the report folder | The launched script writes the copies |

### Windows-CBS-Diagnostic.ps1: diagnostic analysis

Reads the Windows edition, display version, build and architecture, together with the selected CBS logs. It searches supported records for missing-source errors, unresolved components and missing manifests.

Where records contain the information, it retains component/package name, version, architecture, language and publisher token. Host and guest architectures are distinguished. For complete component identities, manifest presence and payload-directory presence are checked separately; missing identity fields are not guessed.

An additional case-specific check inspects the two known HvService manifests for presence, readability, size and SHA-256 against the documented references. Different bytes are reported as a difference, not automatically declared corrupt. Missing optional reference files alone do not prove a servicing defect.

The script does not invoke DISM or SFCFix, start a repair, or change the files it inspects.

### Start-Windows-CBS-Diagnostic.cmd: diagnostic launcher

Runs `Windows-CBS-Diagnostic.ps1` using installed Windows PowerShell, displays the process exit code and waits for a key press so the result can be read.

It does not elevate automatically or request an execution-policy bypass. Keep the launcher and its PowerShell script in the same folder with the exact filenames shown.

### Protect-DiagnosticReports.ps1: report redaction

Processes only `Diagnose.txt`, `Diagnose.json` and, when present, `Befunde.csv` in the selected report folder. It does not scan arbitrary files elsewhere on the PC or edit the original reports.

Recognized patterns include user-profile names, local user/computer identifiers, emails, Windows SIDs, network paths, IP/MAC addresses, URLs and recognizable credentials. Additional known names or strings can be supplied explicitly.

Technical identifiers, hashes, error codes and timestamps are retained where appropriate. Recognized component versions are not blindly treated as IP addresses. A new output folder is created; existing output folders are refused. Original report contents are checked for changes before and after processing.

The follow-up check covers the implemented patterns only. **It does not guarantee complete anonymization.**

### Start-Report-Privacy.cmd: privacy-filter launcher

Runs `Protect-DiagnosticReports.ps1`. The PowerShell script asks for the folder containing the diagnostic reports and then prints the location of the new redacted copies.

This launcher also makes no execution-policy changes and performs no upload. Keep both privacy-filter files together.

## Requirements

- Windows with Windows PowerShell 5.1. The recorded checks used `5.1.26100.10248`.
- A writable local folder outside the Windows directory.
- Read access to the selected logs and reference files.

Other Windows builds may differ in log formats and permissions. Diagnostic use is not restricted to the old repair helper's starting build, but universal compatibility is not claimed.

If log access is denied, review the code and error before deciding whether administrator access is needed. Do not disable protective software or execution policies to run the tools. Investigate security alerts rather than assuming they are false positives.

## Step-by-step use

1. Save the diagnosis pair under Diagnose/ and the privacy pair under Datenschutz/. Keep each launcher beside its PowerShell script and review the source before execution.
2. Run `Diagnose/Start-Windows-CBS-Diagnostic.cmd`.
3. Note the new folder under `Diagnose/Protokolle` and read `Diagnose.txt`.
4. Before sharing reports, run `Datenschutz/Start-Report-Privacy.cmd`.
5. Enter the full path of that diagnostic report folder.
6. Manually review the copies in the new `Bereinigt_…` subfolder.
7. Share only the reviewed copies or the minimum necessary excerpts.

For Microsoft Q&A `.txt` attachments, show file extensions in Explorer and remove only the final `.txt` from each filename. Normal GitHub script downloads already have their executable script extensions and do not need that rename.

### Optional direct PowerShell commands

Run from the repository root and replace the example paths with your own:

```powershell
.\Diagnose\Windows-CBS-Diagnostic.ps1
.\Diagnose\Windows-CBS-Diagnostic.ps1 -LogPath 'E:\CBS-Logs'
.\Datenschutz\Protect-DiagnosticReports.ps1 -ReportDirectory 'E:\CBS-Reports\Diagnosis'
.\Datenschutz\Protect-DiagnosticReports.ps1 -ReportDirectory 'E:\CBS-Reports\Diagnosis' -AdditionalSensitiveText 'Example Name','Example Organisation'
```

## Output files

| File | Contents |
|---|---|
| `Diagnose.txt` | Readable findings, reference checks and scan limitations |
| `Diagnose.json` | Structured Windows, component, file and coverage information |
| `Befunde.csv` | Individual component findings, when records were collected |
| `Privacy-Check.json` | Replacement counts and privacy-filter limitations, in the redacted folder |

Exit code `0` means the respective process created its reports or copies. It is not a certificate of healthy Windows or complete anonymization.

## Manual privacy review

Open the redacted files in a text editor. Use **Ctrl+F** to search for your name, usernames, computer name, organisation, email domain, known IP addresses and private folder names.

Also inspect `@`, `Users\`, `\\`, `UserName`, `ComputerName`, `HostName` and `S-1-5-21-`. Review each match in context: an existing placeholder can be correct while a later folder name still identifies someone.

Unrecognized names, telephone numbers, serial numbers and free text may remain. An address identical to a recognized component version may be retained. A successful pattern recheck is not privacy clearance.

Edit remaining details only in the redacted copies. Preserve JSON/CSV formatting. Do not indiscriminately remove build numbers, component identities, hashes, error codes or original log timestamps.

## Diagnostic limitations

By default, the tool reads the **six most recently modified plain CBS logs**, up to the **last 16 MiB of each**. The general component evidence list is capped at **500 records** by default. Truncation and uninspected CAB archives are reported.

Partial coverage can miss a fault. Old errors can remain after files have been restored, and file presence alone does not establish a consistent component store. Temporal proximity is a lead for investigation, not sole proof of cause.

This is not a full package/registry consistency or Windows integrity checker. `OriginalRepairHelperVersionMatch` refers only to the historical helper's version restriction; it is not repair authorization.

## We would like to extend the diagnosis

We would like to add more evidence-backed cases. **`0x800f081f` can involve different missing components or repair sources; one repair procedure does not automatically fit every case.**

Useful feedback includes Windows edition/build/architecture, the affected KB, exact error code, attempt time, the named component/package identity and the actual outcomes of steps already tried. Share only necessary, manually reviewed excerpts. Do not upload complete private evidence archives or credentials.

Additional cases can help improve recognition, explanations and regression tests. Each case must first be investigated and checked. Extending diagnostic recognition does not automatically authorize repairs or support more Windows versions for protected-store changes. Use this repository's issues to share reproducible cases and suggestions.

## Verification and open questions

The parent review passed **82 internal cases**: 29 existing diagnostic cases, 14 privacy cases, 35 new parser/preflight cases and four isolated entry tests of the separate experimental repair helper.

That total is not exclusively a test count for the four scripts in this package. See [EVIDENCE.md](Dokumentation/EVIDENCE.md). The normal diagnostic command and report redaction ran on the original already-updated PC. No complete repair was performed during those checks.

Independent security review and a complete second affected-PC repair confirmation are still absent. These checks are not a malware-free certificate or a guarantee for every system.

## Security, licensing and legal notes

This is an independent community project, not an official tool reviewed, approved or supported by Microsoft or OpenAI. OpenAI Codex assisted with development and wording; see [AI-ASSISTANCE.md](Dokumentation/AI-ASSISTANCE.md).

No additional promise is made that every finding is correct, every personal detail is removed or the tools fit every purpose. Any liability limitation can operate only to the extent allowed by applicable law. A disclaimer is not blanket immunity or an individually reviewed legal opinion.

Project-owned scripts and documentation are licensed under the [MIT License](LICENSE). It permits use, modification and redistribution, including commercial reuse, to the extent the licensor holds the necessary rights. Retain the required license and copyright notices. The complete unmodified license text is in `LICENSE`.

Windows manifests, MUM/CAT files, update packages, ISOs, SFCFix and the experimental repair helper are not included. A project license does not grant rights to third-party payloads.

Further information: [Legal notice](LEGAL-NOTICE.md), [Security and privacy](SECURITY.md), [Third-party materials and references](Dokumentation/THIRD-PARTY-NOTICES.md).

## Original case

The historical individual case and discussion are documented on [Microsoft Q&A](https://learn.microsoft.com/en-us/answers/a/13110138). The header is illustrative; its displayed log rows and report fields are not actual evidence.

## Script checksums

[SHA256SUMS.txt](SHA256SUMS.txt) records SHA-256 hashes for the four scripts. Comparing a download with these hashes checks file identity, not malware freedom or the trustworthiness of a different download source.

Example from the repository root in PowerShell:

~~~powershell
Get-FileHash -LiteralPath .\Diagnose\Windows-CBS-Diagnostic.ps1 -Algorithm SHA256
~~~
