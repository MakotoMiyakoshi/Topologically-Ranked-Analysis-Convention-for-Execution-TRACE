# Input provenance

The five ranked input directories in `project/` supply the fixed data for Level 1. Input hashes are recorded in the delivered `SHA256SUMS.txt` and in the stage's `input_hashes.sha256`. The source research project and evidence were treated as read-only.

| Input node | Data used by the analysis |
| --- | --- |
| p0100 | Synthetic candidate DAG pool, selected DAGs and structural features |
| p1180 | Fixed paired observations and historical primary regression benchmark |
| p1200 | Structural and paired outcome tables, sensitivity results, and historical benchmarks |
| p1210 | DAG 8 rescue grading, the replacement pairing, and comparison with the original model |
| p1215 | Derived launch-level measurements and provenance attestations for the DAG 8 replacement |

The frozen p1200 report lists four historical figure filenames as text. Those figures are outside this package. p1220 checks that the report is nonempty.

The p1210 rescue and retest trial summaries preserve their analytical values. Their `answerSource` field reads `withheld`. The existing `sessionId` fields carry the string forms of public launch numbers for schema compatibility. The p1215 derived input uses the same convention. The Level 1 code asserts that the labels agree with the provenance launch numbers. File-level seal evidence is described by record filename and digest, with private directory prefixes omitted.

| Launch | Condition | Input tokens | Runtime (seconds, rounded) | Role |
| ---: | --- | ---: | ---: | --- |
| 130 | Conventional | | | Excluded strict failure |
| 131 | TRACE | 52,274 | 21.22 | Replacement pair |
| 132 | Conventional | 51,881 | 17.58 | Replacement pair |

The data owner verified 108 and 78 files in the two rescue seals. The successful launches used a 300 s launcher watchdog and both completed within 120 s. The derived input records the prompt equality and timeout checks. The prior model-visible-context audit compared each rescue context with the corresponding original after normalization and reported equality. Level 1 rechecks the recorded measurements and their consistency with the frozen grading summaries. Independent re-verification of the raw events, the seals, and the context comparison requires access to the private evidence.

The source hashes in `reference_results/canonical-p1220.sha256` identify the original output files. The canonical files that carry private identifiers or paths are held separately. The selected tables shared here are exact copies of their canonical counterparts.
