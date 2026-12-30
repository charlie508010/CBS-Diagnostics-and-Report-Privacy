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