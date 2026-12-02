# Figure inventory

**Format.** All figures are drawn by MATLAB code in the Level 1 project. Every page is US Letter
landscape (11 × 8.5 in), exported with `print(...,'-dpng','-r240')` at 2640 × 2040 px, in Arial.

**Font rule.** Text is at least 10 pt. The only exception is local annotations, which are at least
8 pt.

- p1221 enforces this rule with assertions over every text object (`findall(...,'-property',
  'FontSize')`) and records the audit in `figure_inventory.json`.
- The reused p1220 figure code sets no font below 10 pt (`FontSize` 10 to 15 throughout).

| # | Topic | File | Stage | Code | Data sources | Min. font | Visual check (2026-12-02) |
|---|---|---|---|---|---|---|---|
| 1 | Paired token differences | `project/p1221_reproduction_figures/figure1_paired_token_differences.png` | p1221 (new) | adapted from the canonical p1220 figure style (`styleAxes`, `exportLetter`) | p1220 `failure_aware_classification.csv`, `model_results.json` | 10 pt | passed: no clipping; DAG 8 rescue pair and TRACE strict failures (DAGs 13, 20) marked; right panel shows stage, overall and historical n = 29 means |
| 2 | Incomparability regression | `project/p1221_reproduction_figures/figure2_incomparability_regression.png` | p1221 (new) | panel design of canonical p1220 figure 1, applied to the incomparability model | p1220 `prediction_grid.csv`, `legacy_n29/prediction_grid.csv`, `crossover_estimates.csv`, `failure_aware_classification.csv` | 10 pt | passed: HC3 band, prediction interval, observed support, zero crossings and bootstrap intervals match p1220 |
| 3 | NTLD regression | `project/p1220_ntld_structural_analysis/figure1_ntld_regression.png` | p1220 (canonical code, unchanged) | canonical | p1220 analysis | 10 pt | pixel-identical to canonical |
| 4 | NTLD vs incomparability | `project/p1220_ntld_structural_analysis/figure2_ntld_vs_incomparability.png` | p1220 (canonical code, unchanged) | canonical | p1220 analysis | 10 pt | pixel-identical to canonical and to the previous n = 29 figure (structural only) |
| 5 | Crossover uncertainty by DAG size | `project/p1221_reproduction_figures/figure5_crossover_uncertainty_by_dag_size.png` | p1221 (new) | new | p1220 `bootstrap_draws.mat` (`bootCrossing`, 50,000 draws), `crossover_estimates.csv` | 10 pt | passed: histograms by stage size; intervals for all four analysis sets; share of draws outside the plotted range stated |
| 6 | Representative actual DAGs after transitive reduction | `project/p1221_reproduction_figures/figure6_representative_dags_transitive_reduction.png` | p1221 (new) | new | p0100 `design.mat`, `selected_features.csv`; p1220 `ntld_values.csv`, `failure_aware_classification.csv` | 10 pt; vertex labels 8 pt (local annotations) | passed: Hasse diagrams readable; the top row of DAG 28 is dense but legible |

**Additional figure.** p1220 also renders `figure3_performance_aware_ntld.png`, which shows token
cost alongside strict success. It is pixel-identical to the canonical figure.

## Representative DAGs (figure 6)

For each stage size, figure 6 shows the DAGs with the lowest, median and highest NTLD among the 15
main DAGs. The values are from `representative_dags.csv`.

| DAG | Stages | NTLD rank | NTLD | Incomparability | Edges (original → reduced) | Paired Δ tokens |
|---|---|---|---|---|---|---|
| 15 | 12 | lowest | 0.0874 | 0.136 | 12 → 11 | −25,344 |
| 8 | 12 | median | 0.3916 | 0.515 | 10 → 8 | +393 |
| 7 | 12 | highest | 0.7937 | 0.894 | 5 → 5 | +25,143 |
| 24 | 24 | lowest | 0.0826 | 0.214 | 52 → 30 | −29,452 |
| 22 | 24 | median | 0.4187 | 0.609 | 61 → 31 | +521 |
| 28 | 24 | highest | 0.8200 | 0.899 | 28 → 24 | +21,909 |

The median 12-stage DAG is DAG 8, the rescue pair. All 30 main DAGs, not only these six, passed the
transitive-reduction checks: reachability equal, equal to MATLAB `transreduction`, minimal, NTLD
and incomparability exactly unchanged. See `transitive_reduction_verification.csv`.
