# TRACE Pilot 2 post hoc structural advantage analysis

## Scientific question and data

How does intrinsic DAG structure moderate the paired Task A raw input-token difference between TRACE and Conventional execution? The estimand is TRACE minus Conventional in tokens for the same DAG. Negative values favor TRACE on token cost. The DAG is the independent unit.

Pilot 2 planned 30 main DAGs (15 at 12 stages, 15 at 24 stages) and 120 main assignments across two tasks and two conditions. The 8 smoke assignments covered two separate DAGs and were excluded from inference. The audit found 0 technical failures and 0 contingency attempts. One Conventional Task A timeout had unavailable telemetry and strict success. There were 29 complete Task A token pairs (14 at 12 stages, 15 at 24 stages).

## Structural distances

For an N-vertex DAG with off-diagonal transitive reachability R, pairwise incomparability is 1 − |R|/choose(N,2). Width distance is (w−1)/(N−1), where w is the maximum antichain size. Extension entropy is log(L)/log(N!), where L is the exact number of valid topological orders. Depth deficit is 1 − ℓ/(N−1), where ℓ is the longest directed path in edges. A chain scores zero on all four measures. An antichain scores one on all four.

All 32 selected adjacency matrices matched their frozen candidate entries. Graph recomputation agreed with the feature table. The maximum absolute errors were 4.44e-16 for incomparability, 4.97e-14 for log order count and 4.44e-16 for normalized depth. Width, N and edge counts matched exactly, and all 32 order counts completed. Chain, antichain, fork, merge and transitive-edge checks passed. Smoke results are in `smoke_structural_validation.csv`.

## Frozen primary result

The reconstruction paired Task A records from the grading table using the frozen schedule and reconciliation ledger. It matched the saved DAG order, feature table, raw token differences, missingness and Task B reconstruction-error differences. The prespecified model used a shared incomparability slope and a stage indicator. Incomparability was centered within each stage on all 30 feature rows, then divided by the pooled within-stage SD with 28 degrees of freedom. The QR fit and HC3 calculations reused the frozen helper.

The stage-specific centering means were 0.5121212121 and 0.5099033816. The common scale was 0.249303126886276. Coefficients for the intercept, standardized incomparability and 24-stage indicator were 1369.8135338325, 9822.1758028806 and -9959.0802004992, respectively.
The incomparability slope had HC3 SE 3783.260639, 95% CI [2045.572, 17598.779] and p = 0.0153017061. The two-sided stage-stratified residual permutation p was 0.0159 (9999 draws, seed 202611296).
The paired mean difference was -3785.55 tokens (95% CI [-12595.17, 5024.06], paired t p = 0.3862). The pilot did not establish an overall average reduction.

## Stage-specific regression and exploratory interaction

At the within-stage mean of incomparability, the shared-slope model predicted 1369.81 tokens at 12 stages and -8589.27 at 24 stages. Each 0.10 increase in incomparability corresponded to a fitted increase of 3939.85 tokens in the TRACE-minus-Conventional contrast.

| Interaction contrast | Tokens per within-stage SD | HC3 95% CI | HC3 p |
| --- | ---: | --- | ---: |
| 12-stage | 15091.27 | [5758.02, 24424.52] | 0.0027 |
| 24-stage | 5728.65 | [-6576.48, 18033.77] | 0.3468 |
| 24 minus 12 | -9362.62 | [-24806.90, 6081.65] | 0.2234 |

The difference-of-slopes row gives the exploratory interaction test. The primary model uses the shared slope.

## Crossover uncertainty and stage-specific advantage regions

The stratified pairs bootstrap used 50000 draws with Twister seed 2026120101 and drew 15 DAG rows per stage with replacement. Each draw retained the incomplete DAG when sampled, recomputed the centering and scale on the sampled feature rows, and fit the model on observed responses. The zero crossing is the moderator center minus the fitted mean at the center divided by the raw structural slope. Crossings with near-zero slopes can be far from the data. The percentiles below use finite crossings and retain values outside [0,1].

| Model | Stages | n | Observed support | Fitted crossing | Bootstrap median [95% interval] | Valid fits | Finite crossings | In support | Positive slope |
| --- | ---: | ---: | --- | ---: | --- | ---: | ---: | ---: | ---: |
| primary | 12 | 14 | [0.136, 0.894] | 0.477 (inside) | 0.478 [0.110, 0.926] | 50000 | 100.00% | 94.32% | 99.37% |
| primary | 24 | 15 | [0.163, 0.899] | 0.728 (inside) | 0.729 [0.424, 1.408] | 50000 | 100.00% | 80.28% | 99.37% |
| interaction | 12 | 14 | [0.136, 0.894] | 0.489 (inside) | 0.492 [0.335, 0.761] | 50000 | 100.00% | 98.40% | 99.71% |
| interaction | 24 | 15 | [0.163, 0.899] | 0.884 (inside) | 0.767 [-2.862, 4.362] | 50000 | 100.00% | 54.55% | 84.27% |
| common_support | 12 | 13 | [0.197, 0.894] | 0.433 (inside) | 0.438 [-0.435, 1.160] | 50000 | 100.00% | 82.98% | 97.53% |
| common_support | 24 | 14 | [0.163, 0.891] | 0.823 (inside) | 0.816 [0.282, 2.374] | 50000 | 100.00% | 59.20% | 97.53% |
| joint_success | 12 | 13 | [0.136, 0.894] | 0.455 (inside) | 0.456 [0.046, 0.858] | 50000 | 100.00% | 93.93% | 99.44% |
| joint_success | 24 | 14 | [0.163, 0.899] | 0.681 (inside) | 0.679 [0.374, 1.272] | 50000 | 100.00% | 86.10% | 99.44% |
| joint_common_support | 12 | 12 | [0.197, 0.894] | 0.402 (inside) | 0.410 [-0.563, 1.054] | 50000 | 100.00% | 80.59% | 97.77% |
| joint_common_support | 24 | 13 | [0.163, 0.891] | 0.761 (inside) | 0.751 [0.276, 2.115] | 50000 | 100.00% | 68.27% | 97.77% |
| width_distance | 12 | 14 | [0.091, 0.727] | 0.351 (inside) | 0.355 [-0.538, 1.150] | 50000 | 100.00% | 83.50% | 96.66% |
| width_distance | 24 | 15 | [0.087, 0.652] | 0.569 (inside) | 0.554 [-0.102, 1.924] | 50000 | 100.00% | 62.88% | 96.66% |
| extension_entropy | 12 | 14 | [0.115, 0.846] | 0.455 (inside) | 0.458 [-0.038, 0.991] | 50000 | 100.00% | 91.32% | 98.83% |
| extension_entropy | 24 | 15 | [0.115, 0.793] | 0.710 (inside) | 0.711 [0.366, 1.641] | 50000 | 100.00% | 65.20% | 98.83% |
| depth_deficit | 12 | 14 | [0.091, 0.818] | 0.461 (inside) | 0.471 [-1.669, 2.546] | 50000 | 100.00% | 69.04% | 90.91% |
| depth_deficit | 24 | 15 | [0.087, 0.913] | 1.004 (above) | 0.912 [-3.290, 5.471] | 50000 | 100.00% | 41.97% | 90.91% |
| log_ratio | 12 | 14 | [0.136, 0.894] | 0.483 (inside) | 0.483 [0.071, 0.990] | 50000 | 100.00% | 93.02% | 99.28% |
| log_ratio | 24 | 15 | [0.163, 0.899] | 0.742 (inside) | 0.744 [0.442, 1.522] | 50000 | 100.00% | 77.26% | 99.28% |

The finite and in-support percentages use all bootstrap draws as denominator. The positive-slope percentage uses valid fits. Counts of rank-deficient and other invalid fits, slope percentiles and the percentage in support among finite crossings are in `crossover_estimates.csv`. Coefficient percentiles are in `bootstrap_summary.json`. A practical crossover remains uncertain when its interval extends outside observed support.

The table below summarizes consecutive points on each 101-point grid. When the upper pointwise 95% conditional-mean interval is below zero the grid supports TRACE savings. When the lower bound is above zero it supports Conventional savings. Other grid points are uncertain. The intervals are exploratory and pointwise. They provide neither simultaneous coverage nor prediction intervals for individual DAGs. Inference is limited to each model's observed support.

| Model | Stages | Classification | Incomparability grid points |
| --- | ---: | --- | --- |
| primary | 12 | uncertain | 0.1364–0.8939 (101 points) |
| primary | 24 | TRACE savings | 0.1630–0.4352 (38 points) |
| primary | 24 | uncertain | 0.4425–0.8986 (63 points) |
| common_support | 12 | uncertain | 0.1970–0.8939 (101 points) |
| common_support | 24 | TRACE savings | 0.1630–0.4398 (39 points) |
| common_support | 24 | uncertain | 0.4471–0.8913 (62 points) |
| joint_success | 12 | uncertain | 0.1364–0.8788 (99 points) |
| joint_success | 12 | Conventional savings | 0.8864–0.8939 (2 points) |
| joint_success | 24 | TRACE savings | 0.1630–0.3763 (30 points) |
| joint_success | 24 | uncertain | 0.3837–0.8986 (71 points) |
| joint_common_support | 12 | uncertain | 0.1970–0.8939 (101 points) |
| joint_common_support | 24 | TRACE savings | 0.1630–0.3670 (29 points) |
| joint_common_support | 24 | uncertain | 0.3742–0.8913 (72 points) |

All observed pairs (historical file `figure1_incomparability_vs_paired_tokens.png`) · Stage-specific regions (historical file `figure2_stage_specific_advantage_regions.png`)

## Common-support sensitivity

The overlap of the two planned stage strata was [0.163043, 0.893939]. The original analysis masked responses outside that interval and retained all 30 feature rows for centering and scaling. The reconstruction matched the frozen restricted fit. The jointly successful refit used the same overlap and also masked outcomes without two strict successes.

| Model | n | Standardized slope | HC3 95% CI | HC3 p |
| --- | ---: | ---: | --- | ---: |
| Common support, all observed pairs | 27 | 7875.30 | [-811.36, 16561.96] | 0.0736 |
| Joint success, all observed support | 27 | 10172.09 | [2267.94, 18076.23] | 0.0138 |
| Joint success, common support | 25 | 8245.75 | [-789.09, 17280.59] | 0.0716 |

The joint-success analyses condition on an outcome measured after assignment and are susceptible to selection bias. Common-support results assess sensitivity to excluding extremes unique to a stage stratum.

## Alternative structural moderators

Three prespecified-for-this-stage exploratory alternatives were fit separately using the original model form. Holm adjustment covers the three permutation tests. The HC3 p-values are also shown with their own three-test Holm adjustment.

| Metric | n | Standardized slope | HC3 95% CI | HC3 p | Holm HC3 p | Permutation p | Holm permutation p | r with incomparability |
| --- | ---: | ---: | --- | ---: | ---: | ---: | ---: | ---: |
| width_distance | 29 | 6776.98 | [-1235.40, 14789.35] | 0.0939 | 0.1879 | 0.0820 | 0.1640 | 0.858 |
| extension_entropy | 29 | 8201.61 | [1314.23, 15088.99] | 0.0214 | 0.0643 | 0.0244 | 0.0732 | 0.953 |
| depth_deficit | 29 | 5109.20 | [-2847.78, 13066.18] | 0.1984 | 0.1984 | 0.1811 | 0.1811 | 0.690 |

Across the 30 main DAGs, the structural descriptors were correlated as shown below. The export also gives correlations after stage centering. The fits and correlations describe convergence among related structural measures.

| Pearson r | Incomparability | Width distance | Extension entropy | Depth deficit |
| --- | ---: | ---: | ---: | ---: |
| incomparability | 1.000 | 0.858 | 0.953 | 0.690 |
| width_distance | 0.858 | 1.000 | 0.913 | 0.689 |
| extension_entropy | 0.953 | 0.913 | 1.000 | 0.857 |
| depth_deficit | 0.690 | 0.689 | 0.857 | 1.000 |

Structural distance comparison (historical file `figure4_structural_distance_comparison.png`)

The frozen exploratory results used a separate five-test HC3 Holm family.

| Frozen descriptor | n | Standardized slope | HC3 95% CI | HC3 p | Holm p |
| --- | ---: | ---: | --- | ---: | ---: |
| depth_normalized | 29 | -5109.20 | [-13066.18, 2847.78] | 0.1984 | 0.5952 |
| branch_fraction | 29 | -2000.76 | [-11620.43, 7618.91] | 0.6725 | 0.9813 |
| merge_fraction | 29 | -3807.77 | [-15001.78, 7386.24] | 0.4906 | 0.9813 |
| width_fraction | 29 | 6703.47 | [-1380.28, 14787.21] | 0.1002 | 0.5010 |
| log_topological_order_count | 29 | 5696.20 | [-1728.68, 13121.09] | 0.1269 | 0.5076 |

## Log-ratio sensitivity

Among 29 pairs with finite positive telemetry, the standardized slope for log(TRACE/Conventional raw input tokens) was 0.1399 (HC3 95% CI [0.0265, 0.2534], p = 0.0176, permutation p = 0.0226). The point estimate corresponds to a 15.0% increase in the fitted token ratio per within-stage SD. Its stage-specific zero crossings appear in the crossover table.

## Performance-aware results

| Condition | Strict successes | Strict failures | Strict unscored | Completed turns | Incomplete turns | Execution-order failures | Incorrect answers | Raw input observed |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| TRACE | 28 | 2 | 0 | 30 | 0 | 1 | 1 | 30 |
| Conventional | 29 | 0 | 1 | 29 | 1 | 0 | 0 | 29 |

Exact McNemar inference on 29 paired scorable Task A records found 0 TRACE-only successes and 2 Conventional-only successes (two-sided p = 0.500). No non-inferiority margin was prespecified.

| Classification | DAGs | Locations as DAG (stages, incomparability) |
| --- | ---: | --- |
| Both successful, TRACE fewer tokens | 15 | 1 (N=12, 0.333), 5 (N=12, 0.242), 6 (N=12, 0.197), 10 (N=12, 0.470), 12 (N=12, 0.545), 14 (N=12, 0.773), 15 (N=12, 0.136), 17 (N=24, 0.163), 18 (N=24, 0.529), 19 (N=24, 0.290), 21 (N=24, 0.862), 23 (N=24, 0.518), 24 (N=24, 0.214), 25 (N=24, 0.750), 27 (N=24, 0.163) |
| Both successful, Conventional fewer tokens | 12 | 2 (N=12, 0.318), 3 (N=12, 0.682), 4 (N=12, 0.773), 7 (N=12, 0.894), 9 (N=12, 0.652), 11 (N=12, 0.712), 16 (N=24, 0.891), 22 (N=24, 0.609), 26 (N=24, 0.297), 28 (N=24, 0.899), 29 (N=24, 0.522), 30 (N=24, 0.290) |
| TRACE unsuccessful, Conventional successful | 2 | 13 (N=12, 0.439), 20 (N=24, 0.652) |
| TRACE successful, Conventional unsuccessful | 0 |  |
| Both unsuccessful | 0 |  |
| Unscorable or incomplete pair | 1 | 8 (N=12, 0.515) |
| Both successful, same token count | 0 |  |

DAG 8 (12-stage, incomparability 0.515) had TRACE trial_044 (success, 75885 raw tokens) and Conventional trial_043 (incomplete_turn, NaN raw tokens). The paired token difference was NaN.

DAG 13 (12-stage, incomparability 0.439) had TRACE trial_068 (incorrect_answer, 65067 raw tokens) and Conventional trial_067 (success, 79132 raw tokens). The paired token difference was -14065.

DAG 20 (24-stage, incomparability 0.652) had TRACE trial_013 (execution_order, 54064 raw tokens) and Conventional trial_014 (success, 79259 raw tokens). The paired token difference was -25195.

The incomplete Conventional turn ended with exit status -1 after 120.08 seconds. Its raw tokens and strict success are missing. The apparent savings on DAGs 13 and 20 accompanied unsuccessful TRACE execution. The all-observed primary model retains both token differences.

Performance-aware figure (historical file `figure3_performance_aware_token_cost.png`)

## Influence and robustness

The design condition number was 2.660. Deleting one DAG at a time gave standardized slopes of 8643.68 to 11630.22 with the original centering and scaling and 8557.31 to 11381.83 after re-estimating both. The largest Cook distance occurred at DAG 26 (0.152). The highest leverage belonged to DAG 7 (0.155).

| DAG | Stages | Incomparability | Residual | Leverage | Cook distance | Deleted slope, fixed scale | Deleted slope, re-centered |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 15 | 12 | 0.1364 | -11909.52 | 0.152 | 0.022 | 9066.19 | 8822.15 |
| 28 | 24 | 0.8986 | 15186.13 | 0.153 | 0.037 | 8823.39 | 8557.31 |

Full leverage, residuals, Cook distance and leave-one-DAG-out results are in `influence_diagnostics.csv`. Both extremes remain in the all-observed model. Interpret robustness alongside the common-support fit, which removes both extremes together.

## Limitations and applicability

The p1180 primary moderation result supports increasing relative TRACE cost with increasing incomparability in this pilot. The new crossovers and structural regions are post hoc. The sample is small, support differs across strata, and crossover intervals reflect uncertainty in both slopes and intercepts. The one missing token pair is from a timeout and may be informative. The conditional analysis on strict success can be selection biased. Results refer to Task A in the tested workflow, model and acquisition settings. Token telemetry measures resource use. A universal cutoff or a correctness-preserving performance guarantee would require confirmation.

## Recommended confirmatory follow-up

Sample independent DAGs with balanced 12- and 24-stage strata and deliberately overlapping incomparability ranges. Densely cover the observed low-incomparability region and both proposed crossings. Predeclare the paired estimand, regression form, retrieval and missing-telemetry rules, and the handling of timeouts. Randomize order within DAG and standardize model version, environment, carryover controls and time budget. Use DAG-level simulations to size the study for a joint criterion on token savings and strict success, with a scientifically justified success margin if a non-inferiority claim is intended. Predefine simultaneous interval coverage for any applicability region and validate it on independent DAGs.

## Reproduction and verification

Verification scope is a single new stage. Reconstructed paired numeric data and their missingness matched the saved paired artifact. Reconstructed primary, paired mean and common-support statistics matched the frozen JSON within absolute plus relative tolerances of 1e-10 each. The original grading, design and analysis stages were not rerun. The adjacency-matrix audit and deterministic graph, crossover and bootstrap checks passed. All audited input and source hashes remained unchanged across execution. Code Analyzer returned zero findings for the new stage and its support files. SHA-256 inventories, software version and the complete product inventory are in `analysis_manifest.json` and the two hash files.
