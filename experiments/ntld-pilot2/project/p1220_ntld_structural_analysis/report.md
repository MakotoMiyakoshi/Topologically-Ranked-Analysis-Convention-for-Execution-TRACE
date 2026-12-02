# TRACE Pilot 2, p1220: NTLD-based structural analysis (primary n = 30)

## 1. Question, estimand and analysis set

Question: under which dependency structures does TRACE reduce LLM input-token use relative to Conventional execution, and does normalized total linear discrepancy (NTLD) carry structural or predictive information beyond the incomparability fraction?

The estimand is unchanged from p1180/p1200: for each DAG d, Delta_d = T(d, TRACE) - T(d, Conventional), Task A raw input tokens. Negative values favor TRACE. The DAG is the independent unit. The model is Delta_d = b0 + b1 Z_d + b2 I(N_d = 24) + e_d, with HC3 covariance and 9,999 stage-stratified residual permutations; Z is the moderator centered within stage over all 30 main DAGs and divided by the pooled within-stage SD (denominator 30 - 2).

**Primary analysis set (updated 2026-12-01 by PI decision): all 30 main DAGs, 15 per stage, with 30 complete Task A pairs.** DAG 8 now contributes the authorized rescue replacement pair (section 2). The previous primary analysis used 29 pairs because the original DAG 8 Conventional session (trial_043) never completed; it is preserved as the **historical n = 29 analysis** in `legacy_n29/` and compared in section 10.

Findings are labeled **primary** (the 30-pair model for each moderator), **sensitivity** (common support, joint success, joint success within common support), **exploratory** (model comparison, simultaneous models, bootstrap crossovers, advantage regions), or **historical** (n = 29). NTLD was introduced after the incomparability result was known, so no NTLD analysis is confirmatory.

## 2. DAG 8 replacement pair and its verification

**Why DAG 8 was replaced.** In the main campaign the DAG 8 Conventional session (trial_043) ended as an incomplete turn at the 120 s limit without complete token telemetry, so DAG 8 had no paired outcome. The PI authorized a rescue experiment. Its first Conventional session (launch 130) failed strict grading because of the CMD/MXC filesystem-access problem and stays excluded; after that environment defect was corrected, launch 132 repeated the Conventional session. The PI decided that the valid pair of launch 131 (TRACE) and launch 132 (Conventional) replaces the missing original pair in the primary analysis. trial_043/044 and launch 130 remain historical evidence only; trial_044 is not combined with launch 132.

**Sealed evidence (Level 1 reproduction).** The sealed rescue records are not part of this reproduction. The data owner ran `the private extraction tool` on both sealed evidence sets; it matched each set to its seal (reconciliation and evidence-manifest SHA-256), re-hashed every listed file (108 files for `rescue-dag08`, launches 130/131, and 78 for `rescue-dag08-retest132`, launch 132; all unchanged) and applied the canonical p1220 record checks. p1220 reads the resulting approved extract `p1215_dag08_rescue_sealed_extract/dag08_sealed_extract.json`, rechecks the recorded values against the same criteria and against p1210, and lists it in `input_hashes.sha256`.

**Session-to-condition mapping, as recorded in the extract from the sealed `assignment.json` and `session.json` records** (not from narrative labels; the directive's provisional table listed the Conventional session ID for both conditions):

| Condition | Launch | Record | Launch label | Raw input tokens | Runtime (s) | Launcher watchdog (s) | Source trial |
|---|---:|---|---|---:|---:|---:|---|
| TRACE | 131 | rescue_dag08_trace_300s | 131 | 52274 | 21.2214 | 300 | trial_044 (frozen prompt identical) |
| Conventional | 132 | rescue_dag08_conventional_300s_retest132 | 132 | 51881 | 17.5801 | 300 | trial_043 (frozen prompt identical) |

The sealed assignments give condition 1 (TRACE, source trial_044) and condition 2 (Conventional, source trial_043) for DAG 8, Task A, candidate 1248, matching the p1200 identifiers of the original pair. p1210's strict grading of both sessions is success, with the same launch labels, raw inputs and runtimes as the seal. Delta_8 = 52274 - 51881 = +393 tokens.

**Why the 300 s external timeout does not invalidate the pair.** Both sessions finished in 21.2 s (TRACE) and 17.6 s (Conventional), with exit status 0 and no timeout, inside the original 120 s Task A completion criterion. The 300 s value existed only in the launcher: `Invoke-Recorded` in `windows-campaign.psm1` uses it solely in `WaitForExit(TimeoutMs)` to kill an overrunning process, and the prompt is the frozen prompt file sent on standard input. The extract records that each session's `prompt.txt` is byte-identical to the frozen p1166 prompt (trial_044 for TRACE, trial_043 for Conventional) and that no codex command-line argument mentions a timeout. An audit outside the stage (log kept private by the data owner; result recorded in the extract) compared the complete model-visible context of each rescue session (base instructions, developer and environment messages, tool definitions and user prompt) with the original trial_044/trial_043 session run under the 120 s limit: after normalizing launch labels, timestamps, the random codex helper folder name and workspace paths, the contexts are identical, and the codex argument lists are identical. The only 300000 in that context is the generic poll-interval documentation of the shell tool, present in the original sessions too. The task conditions visible to the model were therefore unchanged.

| Phase | Condition | Source | Launch | Session | Raw input | Runtime (s) | Strict success | Class | Role |
|---|---|---|---:|---|---:|---:|---|---|---|
| original | TRACE | trial_044 | - | - | 75885 | 37.5 | 1 | success | historical only: its Conventional partner never completed |
| original | Conventional | trial_043 | - | - | not available | 120.1 | not scorable | incomplete_turn | historical only: incomplete turn, no complete token telemetry |
| rescue | Conventional | rescue_dag08_conventional_300s | 130 | 130 | 139132 | 71.3 | 0 | execution_order | excluded: strict failure caused by the CMD/MXC filesystem-access problem |
| rescue | TRACE | rescue_dag08_trace_300s | 131 | 131 | 52274 | 21.2 | 1 | success | PRIMARY: DAG 8 TRACE observation |
| rescue retest | Conventional | rescue_dag08_conventional_300s_retest132 | 132 | 132 | 51881 | 17.6 | 1 | success | PRIMARY: DAG 8 Conventional observation |

## 3. Inputs and verification

p1220 read 17 files (p0100, p1180, p1200, p1210 and the approved DAG 8 extract p1215), hashed them before use, and confirmed after the analysis that every hash was unchanged (`input_hashes.sha256`). The 30 DAG adjacency matrices from `candidate_pool.mat` are identical to `design.mat` `selectedDAGs(1:30)` and agree with `selected_features.csv`, p1180 `paired.mat` and the p1200 tables.
- **Historical n = 29 incomparability model:** reproduced against p1180 `statistics.json` and p1200 `model_results.json` in all 14 stored fields (maximum absolute differences 0 and 0; acceptance |difference| <= 1e-10 + 1e-10 |reference|). The historical sensitivity models (maximum difference 0), all eight historical point crossovers and supports (4.996e-16) and the p1210 record of the original model (3.63798e-11) were reproduced as well.
- **Structural standardization:** within-stage means and pooled scales are identical in the n = 29 and n = 30 sets (they use only the 30 structural values), and the incomparability scale equals the p1200 value.
- **Implementation cross-checks (both analysis sets):** the p1220 fitting function agrees with `moderatorStats` for all models; log-likelihood and R-squared agree with `fitlm`; LOOCV predictions agree with `fitlm`/`predict` (maximum absolute difference 2.5e-11 tokens); all 800,000 bootstrap refits agree with p1200's independent `tracePilot2Bootstrap` (identical validity flags; maximum relative differences 9e-12 for coefficients and 2.1e-11 for crossings; 2.2e-11 tokens for bootstrap pointwise bounds).
- **Code Analyzer:** zero findings for the primary script and all 10 helpers it calls.

## 4. NTLD definition and mathematical validation

For each DAG the transitive closure gives each vertex's strict downset D(x) (column sums of the reachability matrix) and strict upset U(x) (row sums). Vertices are sorted by ascending net height |D(x)| - |U(x)|, ties by vertex index; the order is always a linear extension. TLD is the sum of position distances over incomparable pairs and NTLD = TLD / C(N+1,3). Net-height ordering minimizes TLD (Howard, Shull, Streib and Trenk, 2010, Discrete Mathematics 310(5), 1022-1025, doi:10.1016/j.disc.2009.10.015). Equivalently TLD = C(N+1,3) - sum(position x net height), so the ascending sort is optimal by the rearrangement inequality and ties do not change TLD. NTLD = incomparability fraction x separation factor, with separation factor = 3 x mean incomparable-pair distance / (N+1). NTLD is a study-specific working name.

| Case | Net-height TLD | Brute-force minimum TLD | Linear extensions | Abs. error / identity error / tie-reversal error | Pass |
|---|---:|---:|---:|---:|---|
| chain | 0 | 0 | 1 | 0 / 0 / 0 | true |
| antichain | 10 | 10 | 24 | 0 / 0 / 0 | true |
| fork | 1 | 1 | 2 | 0 / 0 / 0 | true |
| merge | 1 | 1 | 2 | 0 / 0 / 0 | true |
| transitive edge | 0 | 0 | 1 | 0 / 0 / 0 | true |
| all 64 upper triangular 4 node DAGs | - | - | 315 | 0 / 0 / 0 | true |
| selected 30 main DAGs identity and tie reversal | - | - | - | - / 0 / 0 | true |

## 5. Structural description

| Stages | NTLD mean | NTLD SD | NTLD range | Incomparability mean | Separation mean | Complete pairs |
|---:|---:|---:|---:|---:|---:|---:|
| 12 | 0.389744 | 0.223729 | 0.0874-0.7937 | 0.512121 | 0.718072 | 15 |
| 24 | 0.390551 | 0.271957 | 0.0826-0.8200 | 0.509903 | 0.704431 | 15 |

| Sample | Variable 1 | Variable 2 | n | Pearson r | Spearman rho |
|---|---|---|---:|---:|---:|
| all | incomparability | ntld | 30 | 0.9790 | 0.9737 |
| all | incomparability | separation factor | 30 | 0.7080 | 0.7396 |
| all | ntld | separation factor | 30 | 0.8119 | 0.8442 |
| all | incomparability | raw delta | 30 | 0.4249 | 0.3730 |
| all | ntld | raw delta | 30 | 0.4263 | 0.3885 |
| all | separation factor | raw delta | 30 | 0.3979 | 0.2848 |
| 12 stage | incomparability | ntld | 15 | 0.9846 | 0.9848 |
| 12 stage | incomparability | separation factor | 15 | 0.7880 | 0.7775 |
| 12 stage | ntld | separation factor | 15 | 0.8642 | 0.8464 |
| 12 stage | incomparability | raw delta | 15 | 0.6266 | 0.5737 |
| 12 stage | ntld | raw delta | 15 | 0.6307 | 0.5964 |
| 12 stage | separation factor | raw delta | 15 | 0.5675 | 0.5143 |
| 24 stage | incomparability | ntld | 15 | 0.9759 | 0.9508 |
| 24 stage | incomparability | separation factor | 15 | 0.6702 | 0.6858 |
| 24 stage | ntld | separation factor | 15 | 0.7895 | 0.8318 |
| 24 stage | incomparability | raw delta | 15 | 0.2680 | 0.2236 |
| 24 stage | ntld | raw delta | 15 | 0.2831 | 0.3056 |
| 24 stage | separation factor | raw delta | 15 | 0.2966 | 0.1734 |
| pooled within stage | incomparability | ntld | 30 | 0.9790 | 0.9737 |
| pooled within stage | incomparability | separation factor | 30 | 0.7085 | 0.7285 |
| pooled within stage | ntld | separation factor | 30 | 0.8127 | 0.8344 |
| pooled within stage | incomparability | raw delta | 30 | 0.4346 | 0.3937 |
| pooled within stage | ntld | raw delta | 30 | 0.4375 | 0.4192 |
| pooled within stage | separation factor | raw delta | 30 | 0.3985 | 0.3391 |

NTLD is almost a monotone transform of incomparability (Pearson r = 0.9790 overall, 0.9790 pooled within stage). The separation factor carries what distinguishes them (r with incomparability 0.7080 overall, 0.7085 within stage). Correlations with raw delta use the 30 primary pairs; p-values in the CSV are descriptive only.

## 6. Primary results (n = 30)

The paired mean difference over the 30 primary pairs was -3646.27 tokens (95% CI -12148.73 to 4856.20; paired t(29) = -0.877, p = 0.3876): an average token saving was not established.

**Primary (incomparability):** standardized slope 9821.70 tokens per pooled within-stage SD (HC3 95% CI 2071.49 to 17571.91; HC3 p = 0.01493; permutation p = 0.0161 with seed 202611296; R-squared 0.2284).
**Primary (NTLD):** standardized slope 9887.25 tokens per pooled within-stage SD of NTLD (scale 0.249013; HC3 95% CI 1032.08 to 18742.43; HC3 p = 0.03000; permutation p = 0.0303 with seed 2026120122; R-squared 0.2308).

In both models, structurally more parallel DAGs (more incomparable pairs, larger NTLD) shift the paired difference toward Conventional; less parallel DAGs favor TRACE. The NTLD slope answers the same question as the incomparability slope on a different structural scale; its significance alone does not show that NTLD adds information (section 8).

## 7. Sensitivity analyses (n = 30 data)

Common support keeps DAGs whose moderator value lies inside both stages' 30-DAG ranges. Joint success now excludes only DAGs 13 and 20 (TRACE strict failures): 28 DAGs, 14 per stage; DAG 8 is a strict-success pair and stays in. Joint common support applies both restrictions with the same 30-DAG bounds. Analysis-set sizes for NTLD: primary 30, common support 26, joint success 28, joint common support 24.

| Moderator | Analysis set | n | Standardized slope | HC3 95% CI | HC3 p | Permutation p | Adj. R-squared |
|---|---|---:|---:|---:|---:|---:|---:|
| incomparability | primary | 30 | 9821.70 | 2071.49 to 17571.91 | 0.01493 | 0.0161 | 0.1712 |
| incomparability | common support | 28 | 7884.50 | -782.16 to 16551.16 | 0.07271 | n/a | 0.1368 |
| incomparability | joint success | 28 | 10172.74 | 2297.59 to 18047.88 | 0.01343 | n/a | 0.1838 |
| incomparability | joint common support | 26 | 8264.73 | -744.12 to 17273.59 | 0.07035 | n/a | 0.1442 |
| ntld | primary | 30 | 9887.25 | 1032.08 to 18742.43 | 0.03000 | 0.0303 | 0.1738 |
| ntld | common support | 26 | 11063.83 | -828.00 to 22955.66 | 0.06673 | n/a | 0.1516 |
| ntld | joint success | 28 | 9895.81 | 843.76 to 18947.85 | 0.03339 | n/a | 0.1740 |
| ntld | joint common support | 24 | 11656.57 | -1048.99 to 24362.13 | 0.07017 | n/a | 0.1603 |

Joint-success analyses condition on post-assignment outcomes and may be selection biased.

## 8. Does NTLD add information beyond incomparability? (exploratory, n = 30)

All four models use the same 30 pairs. AIC = -2 logL + 2k with the Gaussian ML variance RSS/n and k = coefficients + 1; `fitlm` reports AIC lower by exactly 2 because it counts only coefficients. Leave-one-DAG-out (LOOCV) refits the within-stage means and pooled scale on the 29 training DAGs of each fold. Because the model includes a stage indicator, this preprocessing only reparameterizes the fit, so held-out structure cannot leak into the predictions.

| Model | k | AIC | AICc | Adj. R-squared | LOOCV RMSE | LOOCV MAE |
|---|---:|---:|---:|---:|---:|---:|
| incomparability | 4 | 686.33 | 687.93 | 0.1712 | 21719.9 | 17448.3 |
| ntld | 4 | 686.24 | 687.84 | 0.1738 | 21876.6 | 17629.0 |
| incomparability plus ntld | 5 | 688.20 | 690.70 | 0.1431 | 22541.8 | 18151.7 |
| incomparability plus separation | 5 | 687.72 | 690.22 | 0.1568 | 22541.8 | 17843.6 |

NTLD minus incomparability: delta AIC = -0.09, delta AICc = -0.09, delta LOOCV RMSE = 156.7 tokens, delta LOOCV MAE = 180.7 tokens. Reading: the AIC difference is below 2, so neither single-moderator model is meaningfully preferred, and NTLD did not improve held-out prediction.

| Simultaneous model | Term | Coefficient | HC3 SE | HC3 95% CI | HC3 p | VIF |
|---|---|---:|---:|---:|---:|---:|
| incomparability plus ntld | incomparability | 3419.42 | 19037.70 | -35713.14 to 42551.98 | 0.8588 | 24.05 |
| incomparability plus ntld | ntld | 6539.67 | 21240.23 | -37120.26 to 50199.59 | 0.7606 | 24.05 |
| incomparability plus ntld | stage24 | -9886.00 | 8231.12 | -26805.31 to 7033.31 | 0.2406 | 1.00 |
| incomparability plus separation | incomparability | 6909.06 | 4458.61 | -2255.74 to 16073.87 | 0.1333 | 2.01 |
| incomparability plus separation | separation factor | 4111.28 | 6798.45 | -9863.13 to 18085.69 | 0.5506 | 2.01 |
| incomparability plus separation | stage24 | -9886.00 | 8231.11 | -26805.29 to 7033.29 | 0.2406 | 1.00 |

In the incomparability + NTLD model the structural VIF is 24.1, so the partial coefficients are unstable and cannot be read as separate effects (NTLD partial coefficient 6539.67, HC3 p = 0.7606; incomparability 3419.42, HC3 p = 0.8588). The incomparability + separation-factor model separates the two NTLD components (VIF 2.01): the separation-factor partial coefficient is 4111.28 (HC3 p = 0.5506). Overall, there is no evidence that NTLD carries information beyond incomparability.

## 9. Bootstrap and crossover (exploratory, n = 30)

50000 DAG-level stratified bootstrap replicates (seed 2026120102, Mersenne Twister; the same seed and indices as the historical analysis) drew 15 DAGs with replacement from each stage, with identical indices for both moderators. Each replicate recomputed within-stage means and the pooled scale; all 30 outcomes are observed, so no draw has missing outcomes. Observed support is the range of moderator values with outcomes in the model. Percentile intervals use all finite crossings, including those outside support.

| Moderator | Analysis set | Stages | n | Observed support | Point crossover (location) | Bootstrap 95% interval | Valid / rank-deficient / other invalid | Positive slope % | Finite % | Within support % |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| incomparability | primary | 12 | 15 | 0.136-0.894 | 0.4792 (inside) | 0.1509 to 0.9000 | 50000 / 0 / 0 | 99.4 | 100.0 | 95.1 |
| incomparability | primary | 24 | 15 | 0.163-0.899 | 0.7279 (inside) | 0.4238 to 1.3734 | 50000 / 0 / 0 | 99.4 | 100.0 | 80.5 |
| incomparability | common support | 12 | 14 | 0.197-0.894 | 0.4378 (inside) | -0.3074 to 1.1013 | 50000 / 0 / 0 | 97.6 | 100.0 | 84.7 |
| incomparability | common support | 24 | 14 | 0.163-0.891 | 0.8226 (inside) | 0.2872 to 2.2943 | 50000 / 0 / 0 | 97.6 | 100.0 | 59.9 |
| incomparability | joint success | 12 | 14 | 0.136-0.894 | 0.4586 (inside) | 0.1019 to 0.8376 | 50000 / 0 / 0 | 99.5 | 100.0 | 95.1 |
| incomparability | joint success | 24 | 14 | 0.163-0.899 | 0.6812 (inside) | 0.3764 to 1.2574 | 50000 / 0 / 0 | 99.5 | 100.0 | 86.1 |
| incomparability | joint common support | 12 | 13 | 0.197-0.894 | 0.4100 (inside) | -0.4167 to 0.9884 | 50000 / 0 / 0 | 97.9 | 100.0 | 83.1 |
| incomparability | joint common support | 24 | 13 | 0.163-0.891 | 0.7604 (inside) | 0.2865 to 2.0622 | 50000 / 0 / 0 | 97.9 | 100.0 | 68.6 |
| ntld | primary | 12 | 15 | 0.087-0.794 | 0.3571 (inside) | -0.0155 to 0.8036 | 50000 / 0 / 0 | 99.1 | 100.0 | 93.1 |
| ntld | primary | 24 | 15 | 0.083-0.820 | 0.6069 (inside) | 0.2944 to 1.3280 | 50000 / 0 / 0 | 99.1 | 100.0 | 83.9 |
| ntld | common support | 12 | 15 | 0.087-0.794 | 0.3606 (inside) | 0.0002 to 0.8386 | 50000 / 0 / 0 | 98.7 | 100.0 | 93.6 |
| ntld | common support | 24 | 11 | 0.103-0.650 | 0.5279 (inside) | 0.1659 to 1.2855 | 50000 / 0 / 0 | 98.7 | 100.0 | 71.6 |
| ntld | joint success | 12 | 14 | 0.087-0.794 | 0.3361 (inside) | -0.1054 to 0.7651 | 50000 / 0 / 0 | 99.1 | 100.0 | 91.4 |
| ntld | joint success | 24 | 14 | 0.083-0.820 | 0.5726 (inside) | 0.2368 to 1.2637 | 50000 / 0 / 0 | 99.1 | 100.0 | 86.4 |
| ntld | joint common support | 12 | 14 | 0.087-0.794 | 0.3452 (inside) | -0.0386 to 0.7590 | 50000 / 0 / 0 | 98.9 | 100.0 | 93.5 |
| ntld | joint common support | 24 | 10 | 0.103-0.650 | 0.4693 (inside) | 0.1060 to 1.1487 | 50000 / 0 / 0 | 98.9 | 100.0 | 78.8 |

Point zero crossings are model-based estimates, not decision thresholds.

**Advantage regions for the primary NTLD model** (observed support; 101-point grid per stage; `advantage_regions.csv` covers every model):

| Method | Stages | Region | NTLD range |
|---|---:|---|---:|
| HC3 pointwise mean CI | 12 | uncertain | 0.0874-0.7937 |
| HC3 pointwise mean CI | 24 | TRACE savings | 0.0826-0.2596 |
| HC3 pointwise mean CI | 24 | uncertain | 0.2670-0.8200 |
| bootstrap percentile pointwise mean CI | 12 | uncertain | 0.0874-0.7937 |
| bootstrap percentile pointwise mean CI | 24 | TRACE savings | 0.0826-0.3112 |
| bootstrap percentile pointwise mean CI | 24 | uncertain | 0.3186-0.8200 |

Both bands are pointwise 95% intervals for the conditional mean, not simultaneous bands and not prediction intervals; `prediction_grid.csv` also gives the much wider approximate 95% prediction interval for a new DAG.

## 10. Historical n = 29 comparison: how the results changed

The historical analysis (DAG 8 missing; joint success excluding DAGs 8, 13 and 20) is kept unchanged in `legacy_n29/`. Its incomparability model is the p1180/p1200 primary result, reproduced exactly; its NTLD model is the earlier p1220 n = 29 result. p1180 and p1200 remain immutable historical records and are not expected to equal the n = 30 estimates.

Paired mean difference: historical n = 29 -3785.55 tokens (95% CI -12595.17 to 5024.06, p = 0.3862; reproduces p1200) versus primary n = 30 -3646.27 tokens (95% CI -12148.73 to 4856.20, p = 0.3876).

| Moderator | Analysis | n | Standardized slope | HC3 95% CI | HC3 p | Permutation p | R-squared |
|---|---|---:|---:|---:|---:|---:|---:|
| incomparability | historical n = 29 | 29 | 9822.18 | 2045.57 to 17598.78 | 0.01530 | 0.0159 | 0.2276 |
| incomparability | primary n = 30 | 30 | 9821.70 | 2071.49 to 17571.91 | 0.01493 | 0.0161 | 0.2284 |
| ntld | historical n = 29 | 29 | 9887.53 | 1004.07 to 18771.00 | 0.03052 | 0.0291 | 0.2300 |
| ntld | primary n = 30 | 30 | 9887.25 | 1032.08 to 18742.43 | 0.03000 | 0.0303 | 0.2308 |

| Moderator | Stages | Historical n = 29 crossover (bootstrap 95%) | Primary n = 30 crossover (bootstrap 95%) | Within support % (n = 29 / n = 30) |
|---|---:|---:|---:|---:|
| incomparability | 12 | 0.4774 (0.1138 to 0.9405) | 0.4792 (0.1509 to 0.9000) | 94.2 / 95.1 |
| incomparability | 24 | 0.7279 (0.4232 to 1.3850) | 0.7279 (0.4238 to 1.3734) | 80.5 / 80.5 |
| ntld | 12 | 0.3553 (-0.0542 to 0.8482) | 0.3571 (-0.0155 to 0.8036) | 92.0 / 93.1 |
| ntld | 24 | 0.6069 (0.2937 to 1.3441) | 0.6069 (0.2944 to 1.3280) | 83.9 / 83.9 |

Adding DAG 8 (Delta = +393 at NTLD 0.3916, incomparability 0.5152, a 12-stage DAG near the middle of the structural range) changed the incomparability slope from 9822.18 to 9821.70 and the NTLD slope from 9887.53 to 9887.25 (HC3 p 0.01530 to 0.01493 and 0.03052 to 0.03000; permutation p 0.0159 to 0.0161 and 0.0291 to 0.0303). NTLD minus incomparability: delta AIC -0.09 to -0.09 and delta LOOCV RMSE 159.7 to 156.7 tokens; separation-factor partial HC3 p 0.5499 to 0.5506.

The scientific interpretation is unchanged: both slopes keep their sign, and their significance status (HC3 and permutation, 5% level) is the same as in the historical n = 29 analysis. The conclusion about NTLD versus incomparability is unchanged: the same AIC reading, the same LOOCV direction and the same separation-factor result as at n = 29.

## 11. Failure-aware interpretation

| DAG | Stages | TRACE class | Conventional class | Delta (primary) | NTLD | In primary | In joint success |
|---:|---:|---|---|---:|---:|---|---|
| 8 | 12 | success | success | +393 | 0.3916 | yes (rescue replacement pair) | yes |
| 13 | 12 | incorrect_answer | success | -14065 | 0.2972 | yes | no |
| 20 | 24 | execution_order | success | -25195 | 0.4504 | yes | no |

DAG 8 is a both-successful pair in the primary analysis: TRACE used 393 more raw input tokens than Conventional in this single observation (52274 vs 51881). Its provenance as the authorized rescue replacement pair (launches 131/132) is recorded in `failure_aware_classification.csv` (`pair_source`, `original_*` columns), `dag08_rescue_supplement.csv` and `analysis_manifest.json`, and it is marked in Figures 1 and 3. DAGs 13 and 20 keep their original observed token values in the primary analysis even though TRACE failed strict grading (incorrect answer; execution order); lower token use on a failed task is not an efficiency gain, so they are dropped in the joint-success sensitivity.

## 12. Figures

- `figure1_ntld_regression.png`: primary n = 30 NTLD model by stage: all 30 pairs (DAG 8 ringed as the rescue replacement pair), fitted mean, pointwise 95% HC3 mean CI (shaded), approximate 95% prediction interval (dashed), observed-support bounds, point crossover, and the historical n = 29 fitted mean (gray dash-dot) for comparison.
- `figure2_ntld_vs_incomparability.png`: NTLD and the separation factor against incomparability for all 30 DAGs (structure only).
- `figure3_performance_aware_ntld.png`: the 30 primary pairs by strict-success class; DAG 8 is both-successful and ringed for provenance.

All three are US Letter landscape (11 x 8.5 in, 240 dpi) with no text smaller than 10 pt.

## 13. Limitations

NTLD and incomparability are nearly collinear, so 30 pairs give little power to separate them. NTLD was proposed after the incomparability result, so its p-value is not confirmatory. The DAG 8 pair comes from a later rescue session under the same frozen prompt and model-visible context, but on a different date and after an environment correction; it is one of 30 pairs. Model comparison, LOOCV, simultaneous models, crossovers and advantage regions are exploratory. Joint-success analyses condition on post-assignment outcomes. The pilot establishes no universal threshold and no correctness-preserving guarantee for TRACE.

## 14. Reproducibility, provenance and TRACE

MATLAB 24.2.0.2806996 (R2024b) Update 3 on PCWIN64. TRACE Rulebook v1.6.1 (blob 77992ec6013f1e2a5e0832ecd970fb5ccbd55446) and MATLAB Profile v1.2.4 (blob 38dd8b6a255a08f22d01ac3bd8574ddb43acefbf), specification commit 5ab11eb7071037e5b4e86da684e068aae20c6277. Seeds (unchanged from the historical analysis): bootstrap 2026120102; incomparability permutation 202611296; NTLD permutation 2026120122. Level 1 reproduction: the sealed evidence is represented by the approved extract in `p1215_dag08_rescue_sealed_extract`; no environment variable, sealed log or file outside the project root is read. Inventories: `input_hashes.sha256`, `implementation_hashes.sha256`, `output_hashes.sha256` (excludes itself; includes `legacy_n29/`).

The earlier Python NTLD benchmark referred to the historical n = 29 data. The stage means, scale, slope, HC3 SE and correlation agree to the benchmark's printed precision. The p-value and CI differ only by reference distribution: with a normal reference instead of t(26), the historical estimate gives HC3 p = 0.0221 (CI 1417.08 to 18357.99).

**p1200 packaging discrepancy (L1 adaptation A6: not evaluated):** the Level 1 input node `p1200_structural_advantage_analysis` holds only the 7 p1200 products this stage reads (the p1200 manifest lists 24), and the p1200 archive is not included, so the live-directory and archive comparison of the canonical stage is not meaningful here; the canonical result is kept in the reference outputs. The zeros under `verification.primary` and `verification.pairedMean` in the p1200 manifest are maximum absolute differences stored by `tracePilot2Audit`, so a zero records exact agreement (all stored values are zero).
