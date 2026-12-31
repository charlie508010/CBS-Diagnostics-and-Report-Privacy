---
name: "Diagnostic report (English)"
about: "Report a script problem or share a manually reviewed, redacted diagnostic finding."
title: "[Diagnosis] "
---

## Before posting

This issue and its attachments are public. The tools create local reports; they do not upload them or repair Windows.

- [ ] I read the relevant instructions and limitations in README.md.
- [ ] I will share only necessary excerpts or manually reviewed, redacted copies.
- [ ] I checked for names, usernames, computer/domain names, private paths, email/IP addresses, credentials and other personal details. Running the privacy filter alone is not sufficient.

Do not upload original CBS logs, the original report folder, Windows files, manifests, update packages, ISOs or credentials. If you cannot safely remove personal details, describe the finding without attaching a file. Redaction is not guaranteed anonymization.

## What happened?

Describe the Windows update problem or the diagnostic/privacy script problem.
What did you expect, and what actually happened?

## System and tool details

- Windows edition (Home/Pro/etc.):
- Windows version and full build including UBR:
- Architecture (x64/ARM64/etc.):
- PowerShell version:
- Script filename:
- Script version/comment or Git commit (if known):
- Affected update (KB number):
- Exact error code:
- Time of the failed update attempt, including time zone:
- Time when the diagnostic report was created, including time zone:

## Relevant findings

- Exact component/package identity from the report, if present:
- Manifest/payload presence finding:
- Log coverage, truncation or access warnings:
- Is the log entry from the current failed attempt or an older attempt?
- Steps already tried and their actual outcomes:

File presence, matching names and historical errors do not by themselves establish the cause. Do not apply a repair for a different case solely because the error code matches.

## Reviewed excerpts or optional attachments

Prefer the smallest useful excerpt in a code block. You may instead attach a manually reviewed, redacted report copy if needed.

1. Run Datenschutz/Start-Report-Privacy.cmd on your diagnostic report folder.
2. Open the new Bereinigt_... copies and review them manually as described in README.md.
3. Share only necessary files from that subfolder. If GitHub does not accept a file extension, make an additional copy with a final .txt extension; keep the contents unchanged.
4. In the GitHub issue editor, attach the reviewed copy or paste a short reviewed excerpt. Check the preview and attachments before submitting.

Do not create a ZIP of the original report folder. A ZIP does not remove personal information. Sharing a report does not authorize Windows changes.

<!-- Replace this comment with the minimum reviewed evidence. Do not paste private original logs. -->