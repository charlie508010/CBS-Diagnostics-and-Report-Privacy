# Case study: KB5143899, 0x800f081f and two missing HvService manifests

English · [Deutsch](CASE-STUDY.de.md) · [Project overview](../README.md)

This is the history of one affected PC, not a universal Windows repair procedure. The repair took place on 27 December 2026. Archived local records were checked again for this write-up on 30 December; no repair, update installation or Windows health scan was repeated for this documentation.

## Starting point

On the original Windows 11 Home PC, KB5143899 repeatedly failed with `0x800f081f / CBS_E_SOURCE_MISSING`. The recorded system identifiers before the targeted intervention were:

| Field | Recorded value |
|---|---|
| EditionID | Core (Home) |
| DisplayVersion | 26H2 |
| Architecture | AMD64 / x64 |
| Build and UBR | 26300.10251 |
| Target update | KB5143899 |

These are the identifiers in the case records, not a compatibility promise for other installations.

The earlier investigation had tried DISM, SFC, image-based repair sources and an offline attempt without resolving the update problem. Some individual tool invocations completed successfully. That distinction became important: process success did not demonstrate that the two specific missing files had been restored.

## The diagnostic lead

The original investigation associated the CBS missing-source failure with the base `hvservice.inf-languagepack` component for two languages. A saved local precheck independently recorded both expected files as absent from `C:\Windows\WinSxS\Manifests`:

~~~text
amd64_hvservice.inf-languagepack_31bf3856ad364e35_10.0.26100.1_en-us_04431fd75d62922c.manifest
amd64_hvservice.inf-languagepack_31bf3856ad364e35_10.0.26100.1_de-de_5b5249de6e848667.manifest
~~~

The relevant identity was not just “Hyper-V” or the visible update number. Architecture, component name, publisher token, base version and language all mattered.

Newer HvService language manifests were already present. They did not substitute for the absent `10.0.26100.1` identities in this case. Related resource manifests also existed; a similar filename did not make them the missing language-pack manifest.

The original complete CBS log is not published here. The archived absence checks and later outcomes support this account, but readers cannot independently reconstruct every original CBS line from this repository. For their own PC, the first step remains to identify the component in the relevant failed-attempt logs.

## What the unsuccessful attempts taught us

Two archived source-based DISM attempts are particularly useful:

| Archived attempt | DISM process exit | Both target manifests afterward |
|---|---:|---|
| Repair-source test, approximately 03:05 | 0 | Still absent |
| Full-source test, approximately 03:22 | 0 | Still absent |

The records also show pending servicing/restart state during the investigation. That had to be treated separately from whether the files existed and whether the target update had committed.

This is why the case is not summarized as “DISM always failed.” The observable problem was that the tested attempts did not restore the exact missing identities or resolve the update, despite some successful process exits. Likewise, an SFC result or an un-scripted SFCFix analysis did not by itself establish that those identities were available to servicing.

## Finding and checking the source files

The English manifest was obtained from a Windows installation image. The source record identifies an official English Windows ISO. A separate comparison recorded the same English-file SHA-256 in the Home and Pro image indexes. That supported using that particular file for this Home case; it is not evidence that arbitrary editions or image versions are interchangeable.

The German file came from a separate existing Windows source. The local provenance record also documented byte identity with the corresponding file in a preserved Windows image. An English-only source was not treated as sufficient evidence for the German file.

The reference hashes retained for the case were:

| Language | SHA-256 |
|---|---|
| en-US | `C0C25225701E8CC8CD0043096D307F035E33DB81B9FADCF427D4003CC34E4919` |
| de-DE | `20EDB4A8F84C992B217B587185FB86397EE69052485892EE74A1FC6745BCDE15` |

These hashes identify the reference bytes used in this case. A matching hash is not a Microsoft approval, malware certificate or proof that the file is appropriate for a different system.

The repository does not supply these manifests or other Microsoft payloads. External source material must be obtained separately under its publisher's terms. No download package of repair inputs is provided.

## The historical intervention

Before writing to Windows, the preparation recorded existing related manifests, their hashes and permissions, as well as which target files were absent.

The copy operation and its removal were first exercised in a local laboratory folder. That tested the file-handling procedure, not a Windows repair or a rollback of an installed update.

The subsequent, separately authorized Windows intervention used SFCFix 3.0.2.1 with a narrowly targeted script to add the two missing base manifests. Its log records the copy between 04:16:58 and 04:17:03. The follow-up result recorded both target files present with matching reference hashes, no changed previously inventoried manifests, and an unchanged directory ACL according to the comparison performed.

This describes what happened historically. It is not an instruction to take ownership of WinSxS, copy these files into another PC or run a privileged helper. The current public diagnostic and privacy scripts do none of those things.

## Update staging, reboot and final checks

The archived sequence separates the milestones:

| Stage | Recorded observation |
|---|---|
| After the targeted copy | Both base manifests present; reference hashes matched |
| Update attempt, recorded at 04:21:44 +01:00 | DISM exit 0; target RollupFix package was `InstallPending` |
| Before reboot | System still at 26300.10251; final confirmation explicitly outstanding |
| Boot time recorded afterward | 04:24:53 +01:00 on 27 December |
| Final recorded system | Build 26300.10253, EditionID Core |
| Final target package state | `Installed` |
| DISM ScanHealth | Exit 0; output reported no component-store corruption |
| SFC verifyonly | Exit 0; output reported no integrity violations |
| Restart flags queried | CBS and Windows Update flags both false |

The final target package identity was:

~~~text
Package_for_RollupFix~31bf3856ad364e35~amd64~~26100.10253.1.1
~~~

An `InstallPending` result was not counted as the completed outcome. The post-reboot package state, build and health-check output supplied the later evidence. These are historical results from the original PC, not a fresh assessment of its present health or another computer.

## Evidence provenance

The following local archive records were re-read for this account. Full logs and private working directories are not bundled. The hashes identify the retained originals; they do not make unpublished evidence independently accessible.

| Local archive record | What it records | SHA-256 |
|---|---|---|
| `Backups/20261227_041657_8bb14e92/Vorher-Fehlend.json` | Both target manifests absent before the copy | `D594C149D171DE970693CA0250688DEC622B36A1907BEE18ABB3295F1D90A2EB` |
| `Windows-Pilot_20261227_041651/Ergebnis.json` | Post-copy file/hash and comparison results | `6D6DB2B047DDC7EDEAA8BB0104F65E0872D87147C2E4C179F1FD5DC84217B21A` |
| `Windows-Pilot_20261227_041651/Update-Ergebnis.json` | Successful process exit, still InstallPending | `6CA8B7B43F0E342865C9D0D3DC927FB31634191FCF757D6B3B850F35B598F37A` |
| `Endpruefung_20261227_042843/Ergebnis.json` | Post-reboot build, exits and restart flags | `F5BB04C64EF1BC09D127D557156ACA576D25ABF9BFC37C64BC7AA1AC7C5E3B89` |
| `Endpruefung_20261227_042843/Paketstatus.json` | Target package Installed | `91B52D4AF39A2498B599F3964DDFFA84029AC1675429AB2437B2C4B345191104` |

The earlier public discussion is on [Microsoft Q&A](https://learn.microsoft.com/en-us/answers/a/13110138). Script testing and its separate limitations are documented in [EVIDENCE.md](../Dokumentation/EVIDENCE.md). OpenAI Codex assisted with the investigation and this write-up; see [AI-ASSISTANCE.md](../Dokumentation/AI-ASSISTANCE.md).

## What carries over to another case

The sequence is consistent with the missing manifests being a blocker. It does not establish exclusive causality, explain why the files disappeared, or confirm the complete repair on a second affected PC. Hyper-V-related names alone also do not establish how the original damage arose.

For another system, collect its Windows/build details, the exact failed-attempt time, the matching component identity and the current file state. A shared error code, KB number or filename is insufficient. The [diagnostic script](../README.md#what-each-script-does) can help collect evidence; partial log coverage and historical entries still require review.

Share only necessary, manually checked, redacted excerpts through the [diagnostic issue templates](https://github.com/charlie508010/CBS-Diagnostics-and-Report-Privacy/issues/new/choose). Additional reproducible cases can help extend recognition and tests. They do not automatically extend repair compatibility.

A file backup and a laboratory removal test do not guarantee rollback of a partially installed Windows update. The project makes no universal repair or anonymization guarantee; [legal and operational limits](../LEGAL-NOTICE.md) remain applicable.