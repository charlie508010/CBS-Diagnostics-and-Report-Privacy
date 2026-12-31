# Evidence and limits

Observed in the parent review on Windows PowerShell 5.1.26100.10248:

| Check | Result | What it establishes |
|---|---|---|
| Existing diagnostic cases | 29 passed | The listed synthetic/parser and file-state cases |
| Existing privacy cases | 14 passed | Recognized fixture patterns removed, originals preserved |
| New parser/preflight cases | 35 passed | Specified identity, timestamp and blocking behavior |
| Isolated repair-entry cases | 4 passed | Blocking with synthetic paths/registry and forbidden calls |
| Normal diagnostic command | Exit 0 | Report creation on the original already-updated PC |
| Privacy filter on that report | Exit 0 | Redacted-copy generation on that report |
| Repair helper WITHOUT repair flag | Exit 0, already installed | No repair requested or performed |

The total 82 cases concern the parent review, including a separate experimental repair
preflight that is not shipped in this package. The total is not 82 tests exclusively
of the four published scripts and is not third-party validation. The four scripts
are byte-identical copies of the corresponding checked files; hashes are recorded separately.

Reported historical case: the original PC progressed to build 26300.10253 after two missing manifests
were restored. Reported historical DISM/SFC results were clean. Those old checks were not
repeated as part of this licensing task. The entire old repair procedure was not rerun.

Inferred: restoring the missing manifests plausibly removed the observed blocker.
Unresolved: exclusive causality, a complete second affected-PC repair, comprehensive
security review and general compatibility. The MIT license has been selected.

A successful process, update staging, reboot commit and component-store integrity are
separate evidence items. Do not merge them into one success claim. The tools do not
provide automatic authority for protected-store writes or independent human acceptance.

## Archived case records reviewed on 2026-12-30

The [English case study](../Reparatur/CASE-STUDY.md) and [German case study](../Reparatur/CASE-STUDY.de.md)
now document the historical sequence in more detail. The earlier paragraph labels the outcome
as reported historical evidence; for this documentation review, local archived records were
also re-read, including absence inventories, two source-based DISM results, SFCFix's targeted
copy log, the update result, the pre-reboot summary, the post-reboot package state and the
ScanHealth/SFC output.

The reviewed records distinguish two earlier DISM exit-0 results with both files still absent,
the subsequent matched-file copy, InstallPending before reboot, and Installed/build 26300.10253
afterward. The case-study provenance table records selected archive-file SHA-256 values.
The full private archives and original complete CBS log are not published; the table is not
a substitute for public raw evidence or independent reproduction.

No repair, update installation, DISM health scan or SFC check was repeated for this write-up.
The historical tests and current documentation review are separate. Complete second-PC
repair confirmation and exclusive causality remain unresolved.
