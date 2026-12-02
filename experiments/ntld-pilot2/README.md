# TRACE Pilot 2 · NTLD reproducibility package

TRACE Pilot 2 asks whether the structure of a computational workflow is associated with how many input tokens an AI coding agent consumes under TRACE. This package reproduces the Task A analysis, including the structural metrics, regressions, sensitivity analyses, and figures, from fixed synthetic-workflow data.

## Experimental design

The primary analysis uses 30 paired synthetic DAGs, with 15 DAGs of 12 stages and 15 of 24 stages. Two additional DAGs served as smoke tests. The design selected workflows across a range of structural incomparability. Each main DAG was tested under TRACE and Conventional conditions. Both conditions used the same underlying computational task. The TRACE condition encoded permissible execution order in ranked names. The Conventional condition used descriptive names. Task A grading assessed the expected result and protocol conformance.

The outcome is TRACE minus Conventional raw input tokens for each DAG. Negative differences favor TRACE. The primary analysis includes observed pairs with strict failures. The joint-success sensitivity analysis retains 28 pairs. DAG 8 lacked a complete Conventional observation in the original run. The primary analysis replaces the full original pair with launches 131 (TRACE) and 132 (Conventional), both strict successes. The original 29-pair analysis is preserved under `legacy_n29/`.

## Graph-structural metrics

**Incomparability fraction** is the proportion of unordered vertex pairs for which neither vertex reaches the other in the strict transitive closure. **Normalized total linear discrepancy (NTLD)** weights each incomparable pair by its distance in an optimal linear extension and divides the resulting sum by `binom(N+1, 3)`. The implementation orders vertices by ascending net height, the number of strict predecessors minus strict successors, breaking ties by vertex index. The independent identity subtracts the sum of position times net height from `binom(N+1, 3)`. A chain gives 0 and an antichain gives 1. The test output includes chain, antichain, fork, merge, transitive-edge invariance, and all 64 upper-triangular four-vertex DAGs. [Howard, Shull, Streib, and Trenk (2010)](https://doi.org/10.1016/j.disc.2009.10.015)

## Statistical analysis

The paired t-test estimates the overall mean difference. Each main regression uses a stage-size indicator and a common slope for its moderator. The moderator is centered by DAG size and scaled by the pooled within-size standard deviation computed from the 30 structural observations. Reported regression intervals and p-values use HC3 covariance and the residual t reference. Separate permutation tests use 9,999 stage-stratified residual permutations with seeds `202611296` (incomparability) and `2026120122` (NTLD). Sensitivity analyses restrict the sample to common support, joint success, and their intersection.

The crossover is the moderator value at which the fitted mean difference is zero. Percentile intervals use 50,000 DAG-level bootstrap draws with replacement within DAG size and seed `2026120102` (Mersenne Twister). Finite crossings outside observed support or the theoretical range contribute to the intervals. The exploratory model comparison includes AIC, leave-one-DAG-out prediction, and a model with incomparability and the NTLD separation factor.

## Results

The paired mean difference was **−3,646.27 input tokens** (95% CI −12,148.73 to +4,856.20, p = 0.3876). The pilot did not establish average token savings.

| Moderator | Slope per pooled within-size SD | HC3 p | Permutation p | R² |
| --- | ---: | ---: | ---: | ---: |
| Incomparability fraction | +9,821.70 | 0.0149 | 0.0161 | 0.2284 |
| NTLD | +9,887.25 | 0.0300 | 0.0303 | 0.2308 |

The NTLD slope had an HC3 95% CI of +1,032.08 to +18,742.43 tokens. The two metrics were strongly correlated (Pearson r = 0.9790). For NTLD minus incomparability, ΔAIC was −0.09 and Δ leave-one-DAG-out RMSE was +156.7 tokens. The separation factor had partial HC3 p = 0.5506. These comparisons did not establish an improvement in prediction from NTLD.

| DAG size | NTLD crossover | Bootstrap 95% interval |
| --- | ---: | ---: |
| 12 stages | 0.3571 | −0.0155 to 0.8036 |
| 24 stages | 0.6069 | 0.2944 to 1.3280 |

The crossovers are exploratory model estimates with substantial uncertainty.

## Figures

### Paired token differences

![Paired token differences by DAG](project/p1221_reproduction_figures/figure1_paired_token_differences.png)

### Incomparability regression

![Stage-specific fits for incomparability fraction](project/p1221_reproduction_figures/figure2_incomparability_regression.png)

### NTLD regression

![Stage-specific fits for NTLD](project/p1220_ntld_structural_analysis/figure1_ntld_regression.png)

### NTLD and incomparability

![NTLD and the separation factor against incomparability fraction](project/p1220_ntld_structural_analysis/figure2_ntld_vs_incomparability.png)

### Crossover uncertainty

![Crossover estimates and intervals for 12- and 24-stage DAGs](project/p1221_reproduction_figures/figure5_crossover_uncertainty_by_dag_size.png)

### Representative experimental DAGs

![Representative DAGs from the experiment after transitive reduction](project/p1221_reproduction_figures/figure6_representative_dags_transitive_reduction.png)

The MATLAB figures are US Letter landscape at 240 dpi. Text is at least 10 pt except for 8 pt vertex labels. The analysis also provides a [failure-aware token-difference figure](project/p1220_ntld_structural_analysis/figure3_performance_aware_ntld.png).

## Reproduce Level 1

Use MATLAB R2024b Update 3 (24.2.0.2806996) and Statistics and Machine Learning Toolbox 24.2. The verified operating system is Windows 11. MATLAB must be callable from the command line or supplied via the runner's `Matlab` option. All inputs are bundled. The run uses no AI service, credentials, external research libraries, or environment variables. Allow about two minutes.

From the extracted package root, run:

```powershell
Set-Location project/code
matlab -wait -batch "addpath('tools'); runTraceProject(pwd)"
Set-Location ../..
```

The runner parses the ranked filenames and starts each script in a fresh MATLAB session. The stages regenerate their own output directories. Run on a copy to preserve the delivered output files. See [verification instructions](docs/VERIFICATION_REPORT.md), [input provenance](docs/INPUT_PROVENANCE.md), [changes from the research implementation](docs/ADAPTATIONS.md), [TRACE specification](docs/TRACE_SPEC.md), and [release scope](docs/RELEASE_SCOPE.md).

## Scope and limitations

| Level | Scope | Availability |
| --- | --- | --- |
| 1 | Statistics, mathematical checks, and figures from fixed data | Runnable from the bundled inputs |
| 2 | Synthetic DAG design and stimulus reconstruction | The original design and stimuli were checked locally. The methodology is [documented](docs/LEVEL2_RECONSTRUCTION.md). |
| 3 | A new agent experiment, telemetry collection, and grading | [Methodology](docs/LEVEL3_METHODOLOGY.md) is provided. A new run could differ because of model, service, or environment changes. |

With the published derived inputs, readers can reproduce the analyses and check internal consistency. Verifying the raw telemetry, the two rescue seals, and the original model-visible context comparison requires access to the privately retained records. NTLD was proposed after the incomparability analysis. Crossovers and predictive comparisons are exploratory. The sample comprises synthetic DAGs and one experimental environment. The results do not establish agent compliance in general.

## Citation and license

See [CITATION.cff](CITATION.cff) for the package citation. For the manuscript, cite the permanent GitHub commit URL assigned after publication. The package is licensed under [Creative Commons Attribution 4.0 International](LICENSE), covering the code and data for which the author holds publication rights.
