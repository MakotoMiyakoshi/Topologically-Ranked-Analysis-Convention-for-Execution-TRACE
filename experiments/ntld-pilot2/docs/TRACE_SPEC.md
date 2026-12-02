# TRACE specification record

The Level 1 project was built and checked against these specifications. They were read from the
TRACE GitHub repository on 2026-12-02.

| Document | Version | Git blob SHA-1 | Commit (date) |
|---|---|---|---|
| `TRACE_Rulebook.md` | v1.6.1 | `77992ec6013f1e2a5e0832ecd970fb5ccbd55446` | `5ab11eb7071037e5b4e86da684e068aae20c6277` (2026-11-27) |
| `TRACE_MATLAB_Profile.md` | v1.2.4 | `38dd8b6a255a08f22d01ac3bd8574ddb43acefbf` | same commit |

Both documents are unchanged since the data owner's p1220 audit of 2026-12-01. The copies used in
that audit are byte-identical to the versions listed above. The documents are cited, not
redistributed, in this package.

## Rules relied on

| Area | Rules | How the Level 1 project meets them |
|---|---|---|
| Layout | L1, L2 | The project root holds only `code/` and ranked directories. `code/` holds only numbered scripts; helpers are in `code/support/`, the runner in `code/tools/`. |
| Naming | N1-N3 | Four-digit ranks, one primary script per rank, optional `zz` extensions (none used). |
| Data flow | D1-D5 | Reads target lower ranks through literal names; each stage writes only its own directory; the runner contains no p-number. |
| Outputs | O1, O2 | Each stage owns its directory through a marker file and removes its stale products before writing. |
| Execution | E1-E3, E6 | One fresh MATLAB session per script; order derived from the filenames; rank-based rerun with `'From'`. |
| Grouping | G3 (annotative ranks) | p1215 and p1221 sit next to p1210 and p1220. |
| Grouping | G7 (SHOULD) | **Deviation:** inherited input-node ranks are not the lowest rank of their chunk (see `ADAPTATIONS.md`). |
| Reporting | A1, A4 | New ranks were approved by the author; verification states are reported per A4 (`VERIFICATION_REPORT.md`). |
| MATLAB | M1-M6 | No nested functions; local functions contain only cosmetics, logging and wording; root derived from the script location, with an assertion that the folder is named `code`; no try/catch in stages; valid identifiers. |
