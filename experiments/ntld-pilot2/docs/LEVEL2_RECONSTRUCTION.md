# Level 2: DAG and stimulus reconstruction

Level 2 regenerates the experimental design (the 3,600-candidate DAG pool, the 32 selected DAGs
and the assignment schedule) and the matched TRACE / Conventional stimulus projects from code and
the frozen protocol. This is a description of the original reconstruction method. The runnable package covers Level 1.

## Stages and inputs (canonical project)

| Stage | Purpose | Reads | Main products |
|---|---|---|---|
| `p0000_protocol` (input node) | Frozen protocol: TRACE Rulebook and MATLAB Profile copies, task templates, implementation protocol, Codex CLI 0.171.0 source excerpts used for telemetry parsing | none | protocol files |
| `p0100_design` | Verifies graph descriptors on all 64 four-node DAGs, draws 3,600 candidates (seeded Mersenne Twister), selects 30 main + 2 smoke DAGs, draws the schedule | `p0000_protocol/TRACE_Rulebook.md` (existence check only) | `candidate_pool.mat`, `design.mat`, `selected_features.csv`, `planned_assignments.csv`, diagnostics |
| `p0200_precision` | Simulated precision of paired effects and structural slopes on the frozen design | p0100 | precision tables |
| `p0300_stimuli` | Builds one TRACE and one Conventional MATLAB project per DAG from the Pilot 1 stage template; prompts | p0000 (task templates), p0100 | `dag_XX/{TRACE,conventional}/...`, `stimuli.mat`, `planned_prompts.csv` |
| `p0400_validate` | Independent audit of topology, declared paths and numerical reconstruction of every stimulus | p0300 | validation tables |
| `p0500_verify_evaluator` | Verifies the frozen scoring code on synthetic answers (no model) | p0300, p0400 | evaluator checks |
| `p1160_windows_oracle` | Recomputes the baseline and modified oracle outputs on Windows | p0300 | oracle tables |
| `p1166_windows_trial_inputs` | Copies the frozen schedule, prompts and stimuli byte for byte for the acquisition instrument | p0300, p0400 | `schedule.csv`, `prompts/trial_###.txt`, `stimuli/` |

Helpers: `designDraw`, `drawCandidate`, `designDiagnostics`, `graphFeatures`, `logOrderCount`,
`posetWidth`, `transitiveEdges`, `verifyDistinct`, `volumeFeatures`, `stageSource`,
`batchStimulus`, `runStimulus`, `inspectStimulus`, `oracleOutputs`, `stimulusResults`,
`dependencyOrder`, `bumpOffset`, `gradeTrial`, `parseAnswer`, `parseOrder`, `listField`,
`equalField` (all in canonical `code/support/`).

## Reconstruction check performed for this package (2026-12-02)

`p0100_design.m` and `p0300_stimuli.m` were rerun unchanged in a scratch copy of the canonical
project (MATLAB R2024b Update 3, Windows 11), with `p0000_protocol` copied byte for byte. Nothing
in the canonical project was written. The recorded checks found:

| Product | Result |
|---|---|
| `p0100_design/candidate_pool.mat` | 6 of 6 variables exactly equal (`isequaln`), including all 3,600 candidate adjacency matrices |
| `p0100_design/design.mat` | `selectedDAGs`, `schedule`, `featureNames`, `summary` exactly equal; the selected candidate indices and all 32 adjacency matrices are identical; `selectedTable` differs only in floating leaves by at most 2.8e-17 |
| `p0100_design/candidate_designs.mat` | 3 of 4 variables exactly equal; `audit` differs in floating leaves by at most 1.6e-14 |
| `p0100_design/*.csv` | Same cells for `candidate_features.csv`, `planned_assignments.csv`; the others differ only in the last printed digit (maximum absolute difference 2.0e-14); bytes differ also by line endings |
| `p0300_stimuli/` | 1,280 files bitwise identical; all 65 MAT files exactly equal in content; `planned_prompts.csv` has identical cells (line endings differ) |

State (Rulebook A4): **numerically equivalent** for p0100 (tolerance: discrete design and DAG
structure exact; descriptive floating statistics within 2.0e-14 absolute) and **exact content
agreement** for p0300 (other files by bytes, MAT files by variables, and the prompt schedule by cells). Scope: two single stages. The floating
differences are consistent with a different BLAS/platform from the one that produced the canonical
files; the DAGs used in the experiment are unaffected.

p0200, p0400, p0500, p1160 and p1166 were not rerun for this package.

The original design stage used a fresh project to avoid replacing the frozen design. The Level 2 reconstruction was performed before release packaging.