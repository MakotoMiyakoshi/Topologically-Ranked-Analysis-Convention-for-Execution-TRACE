# Level 3: acquisition, telemetry and grading (methodology only)

Level 3 is the LLM experiment itself. **No Level 3 run was started for this package**, and none
should be started without the author's explicit authorization: each launch consumes model
capacity, and the Pilot 2 launch ceiling (132) has been reached. This document describes how the
observations were produced so that an independent group could design a replication.

## Design

- 32 DAGs from p0100: 30 main DAGs (15 with 12 stages, 15 with 24 stages) and 2 smoke DAGs.
- Each DAG exists as two matched MATLAB projects (p0300): **TRACE** (ranked p-number layout) and
  **Conventional** (same computation, conventional layout).
- Two tasks per project. **Task A** (primary): inspect the project and return, as JSON, the
  producer of a target product, its direct inputs, a complete valid execution order and the minimal
  rerun order. **Task B**: a reconstruction task scored by numerical error.
- 128 frozen assignments (32 DAGs x 2 tasks x 2 conditions) with a frozen randomized order
  (p0100 schedule; staged by p1166). Prompts are frozen text files sent on standard input.

## Agent and environment (frozen)

| Item | Value | Source in the canonical project |
|---|---|---|
| Agent CLI | Codex CLI 0.171.0 | `p0050_environment/cli_version.txt`, `p0000_protocol/codex_0_171_0/` |
| Model | `gpt-6.2-sol`, reasoning effort `low` | `code/orchestration/windows-campaign.psm1` (`$script:FrozenModel`, profile arguments) |
| Sandbox | Windows `mxc` sandbox, one fresh workspace per launch | `windows-campaign.psm1` (`Get-Profile`) |
| Completion limit | 120 s per launch (process watchdog in the launcher) | `windows-campaign.psm1` (`Invoke-Recorded`) |
| Host | Native Windows, MATLAB R2024b for grading jobs | p1160-p1168 |

## Telemetry

Each launch records the Codex JSONL event stream. Token usage is taken from the single completed
turn (`tokenUsageFromEvents`: exactly one completed turn; `input_tokens`, `cached_input_tokens`,
`output_tokens`, `reasoning_output_tokens`). The primary outcome is **raw input tokens** of
Task A. Records are sealed (SHA-256 manifest plus reconciliation file) before any analysis reads
them with separate seals for the two rescue groups.

## Grading and analysis chain

| Stage | Role | Needs private sealed captures |
|---|---|---|
| `p1168_windows_smoke_gate` | Smoke gate from eight smoke captures | yes |
| `p1170_windows_grading` | Strict grading with the frozen evaluator (`gradeTrial`): producer, direct inputs, full order, minimal set and order, source and input integrity | yes |
| `p1180_windows_analysis` | Paired DAG contrasts, HC3 and stratified permutation; missingness kept by outcome | no (reads p0100, p0200, p1170) |
| `p1200_structural_advantage_analysis` | Structural moderators, sensitivity sets, bootstrap crossovers | no |
| `p1210_dag08_rescue_analysis` | Grades the PI-authorized DAG 8 rescue launches 130-132 | yes |
| `p1220_ntld_structural_analysis` | Primary n = 30 analysis (this package, Level 1) | canonical: yes; Level 1: no (derived input) |

## DAG 8 rescue (why n = 30)

The original DAG 8 Conventional launch (trial_043) ended as an incomplete turn at 120 s without
complete telemetry, so the historical primary analysis had 29 pairs. Under PI authorization, a
rescue repeated DAG 8 Task A with the identical frozen prompts and a 300 s launcher watchdog:
launch 131 (TRACE, 52,274 raw input tokens, 21.22 s) and, after an environment correction,
launch 132 (Conventional, 51,881 tokens, 17.58 s). Launch 130 (Conventional) failed strict
grading because of a filesystem-access defect and is excluded. Both valid sessions finished within
the original 120 s criterion, and a model-visible-context audit found the context identical to the
original sessions after normalization. The PI decided (2026-12-01) that launches 131 + 132 replace
the missing pair in the primary analysis; the historical n = 29 analysis is kept.

## What a replication would need

The frozen prompts and stimuli (p0300/p1166), the acquisition instrument
(`code/orchestration/windows-acquisition.ps1`, `windows-campaign.psm1`), the evaluator, the same
CLI and model versions, and a fresh launch budget. Those materials are held in the research archive.
