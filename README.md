<p align="center">
  <img src="TRACE_banner_vector.svg" alt="TRACE: Ariadne's thread" width="760">
</p>

# Topologically Ranked Analysis Convention for Execution (TRACE)

*The Art of Coding That Spins Ariadne's Thread*

**Manuscript v2.0.0 (under peer review) | Rulebook v1.7.2**

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC_BY_4.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)

**[Read the full manuscript (PDF)](TRACE_v2.0.0.pdf)** · **[Read the TRACE Rulebook (Markdown)](TRACE_Rulebook.md)**

TRACE is a low-burden convention for making computational research **surveyable** and reproducible. It encodes a chosen topological order directly in filenames and directory names, without requiring a workflow engine or a separate workflow specification. Developed through years of EEG research practice, TRACE provides an independently versioned Rulebook for direct use by AI coding agents.

## Surveyability: make the analysis visible

<p align="center">
  <img src="Figure1.png" alt="Surveyability as externalized order" width="720">
</p>

Reproducibility alone does not ensure that a researcher can quickly understand and rerun an analysis. TRACE externalizes the order of computation in the ordinary file system, reducing the need to reconstruct that order from memory or separate documentation.

## One stage, one output directory

<p align="center">
  <img src="Figure2.png" alt="Comparison of script-level and single-stage ownership" width="760">
</p>

Each logical analysis stage owns exactly one output directory. A primary script and its optional `zz` extension scripts share the same stage and rank. Writes are restricted to that stage's directory; reads from other ranked nodes (input nodes or stages) are permitted only from strictly lower-ranked nodes. Extension scripts are not independent stages.

For code-only publication, the local `code/` directory serves as the Git working tree, exposing all numbered scripts at the repository root and keeping computational products outside it. Clone such a repository into `<project>/code/`. The repository distributing TRACE itself is exempt from the analysis-project layout.

## Separate numerical computation, intensive statistics, and visualization/reporting

TRACE v1.7.2 defines stage boundaries by recomputation cost, revision frequency, and downstream use. It separates analytical computation, expensive iterative procedures, and terminal visualization/reporting without classifying stages solely by mathematical operation.

**Numerical computation stages** primarily generate machine-readable numerical products. For MATLAB-native arrays and structures, `.mat` is the preferred canonical format where appropriate. These stages MUST avoid publication-ready figures; diagnostic images remain permitted when needed for numerical validation, QC, or computational diagnostics.

**Independent expensive-computation stages** are ordinary ranked stages for operations whose full workload is costly to rerun or requires substantial iteration. This classification is based on computational cost and downstream use, not whether the operation is signal processing, matrix/tensor computation, or statistics. Permutation, bootstrap, surrogate-distribution, Monte Carlo, and comparable iterative procedures always belong in independent stages, regardless of runtime. Other statistical workloads exceeding 10 minutes on the declared reference environment also belong in independent stages. The reference environment and complete workload must be recorded in project protocol metadata. Timing is full-workload wall-clock time in a fresh process, including startup, pool initialization, input loading, computation, output writing, and validation; queue waiting and figure rendering are excluded. Borderline 8–12-minute measurements require three fresh-session runs and are routine only if all three finish within 10 minutes.

**Visualization/reporting stages** use the reserved `_vis_` prefix immediately after the p-number:

```
p6010_vis_ppcStatistics.m
p6020_vis_ppcFigures.m
```

Their output directories use the same basenames. Extensions retain the standard `p<P>zz<X>_<D>` naming form and inherit the `_vis_` stage identity. A `_vis_` stage may contain final figures, routine inferential statistics intended for final reporting (including simple t-tests, model fitting, contrasts, confidence intervals, p-values, and FDR), statistical tables, reports, execution/reporting logs, figure inventories, and visual-QA records. Routine statistics with a complete planned workload of no more than 10 minutes on the declared reference environment SHOULD reside here. Statistical results needed by subsequent non-visualization analysis must instead be generated upstream.

Visualization/reporting stages form a **terminal subgraph**: they may read from analytical stages, independent expensive-computation stages, and lower-ranked `_vis_` stages; non-visualization stages MUST NOT read from `_vis_` stages. Multiple `_vis_` stages may feed later `_vis_` stages for integrated reporting.

A visualization-only revision MUST NOT trigger upstream numerical recomputation or rerun unchanged expensive-computation stages. Only the affected `_vis_` stage and its downstream `_vis_` descendants are rerun. Each `_vis_` stage records and verifies SHA-256 hashes of consumed upstream products. Visual QA is product-specific and uses the canonical TRACE-PIXEL-v1 hash: normalized 8-bit sRGB RGB pixels, fixed header, column-major pixel traversal, and SHA-256 over header plus pixel bytes. Alpha is composited onto the declared background (default white). Pixel-identical figures with unchanged source hashes may retain prior QA.

## The art of p-numbering

<p align="center">
  <img src="Figure3.png" alt="The anatomy of a p-number and the Decimal Chunking Principle" width="760">
</p>

Primary p-numbers encode ranked-node identity and topological rank. Chunking digits support meaningful groups; annotative digits reserve space for semantically affiliated stages; intranodal digits following `zz` order scripts within a stage without adding independent rank or output ownership. Generous numbering and carefully placed stage boundaries accommodate later changes and reduce avoidable recomputation.

## TRACE Rulebook: the normative specification

The [TRACE Rulebook](TRACE_Rulebook.md) is the compact, language-independent normative specification of TRACE, written for AI coding agents. It contains operational rules, naming conventions, dependency and ownership constraints, reconstruction requirements, design guidelines, and an agent protocol. Stable rule IDs and BCP 14 keywords distinguish mandatory requirements from recommendations and permissions.

| Document | Current version | Role |
|---|---|---|
| [TRACE Rulebook](TRACE_Rulebook.md) | 1.7.1 | Normative, language-independent specification |
| [TRACE MATLAB Profile](TRACE_MATLAB_Profile.md) | 1.3.1 | Additional MATLAB-specific rules |
| [Changelog](TRACE_CHANGELOG.md) | Through Rulebook 1.7.1 | Revision history and verification status |

The Rulebook takes precedence over the manuscript and README for operational compliance. The paper explains and justifies the convention. The Rulebook operationalizes it. Each project records its Rulebook adoption version, timestamp, and source snapshot in protocol metadata; this establishes the grandfathered stage baseline. Manuscript v2.0.0 remains under peer review and has not yet been synchronized with the operational amendments introduced in Rulebook v1.7.2; the Rulebook and Changelog are authoritative for these amendments.

## Using TRACE with AI coding agents

Provide the Rulebook to your coding agent before it creates, organizes, modifies, or reviews a computational analysis project. For MATLAB projects, also provide the MATLAB Profile. Reading the full manuscript is not required for applying the rules.

Suggested instruction for an AI coding agent:

> Read and follow the TRACE Rulebook: https://raw.githubusercontent.com/MakotoMiyakoshi/Topologically-Ranked-Analysis-Convention-for-Execution-TRACE/main/TRACE_Rulebook.md
>
> For MATLAB projects, also read and follow the TRACE MATLAB Profile: https://raw.githubusercontent.com/MakotoMiyakoshi/Topologically-Ranked-Analysis-Convention-for-Execution-TRACE/main/TRACE_MATLAB_Profile.md
>
> Treat MUST and MUST NOT as mandatory requirements, SHOULD as recommendations, and MAY as permissions, as defined by BCP 14. Report violations by rule ID. Do not silently introduce exceptions; ask before making structural decisions not determined by the rules.

For reproducible use of the specification itself, pin the documents to a specific Git commit rather than relying on the evolving `main` branch. Agent compliance and MATLAB execution have not yet been empirically validated; see the changelog for the scope of the GNU Octave and Git example tests.

## Evidence and scope

The manuscript reports 22,200 filename-sorting tests, including 21,828 tests of uniform-width listings. All uniform-width tests preserved global stage order; some sorting configurations did not preserve parent-first order. Automated reconstruction therefore requires parsing the p-numbers or a verified sorting procedure. These tests address sorting compatibility, not the cognitive benefits or AI compliance of TRACE.

## Empirical Evaluation: TRACE Pilot 2

TRACE Pilot 2 tested how dependency structure relates to input-token consumption in a paired TRACE versus Conventional comparison across 30 synthetic DAGs. The paired mean difference was −3,646 input tokens (TRACE minus Conventional, 95% CI −12,149 to +4,856, p = 0.388). The pilot did not establish average token savings.

The stage-adjusted slopes were +9,822 tokens per pooled within-stage standard deviation of incomparability fraction (HC3 p = 0.0149) and +9,887 for normalized total linear discrepancy (NTLD, HC3 p = 0.0300). Exploratory model comparisons did not establish better prediction from NTLD. These results concern input-token usage in this experiment. The filename-sorting results and the scope of the agent-compliance statement above are separate evidence.

<p align="center">
  <img src="experiments/ntld-pilot2/project/p1220_ntld_structural_analysis/figure1_ntld_regression.png" alt="Token differences and NTLD regression by DAG size" width="760">
</p>

See the [Pilot 2 reproducibility package](experiments/ntld-pilot2/README.md) for the [graph metric definitions](experiments/ntld-pilot2/README.md#graph-structural-metrics), experimental design, fixed inputs, verification results, and MATLAB reproduction instructions.

## Citation

Miyakoshi, M. (2026). *Topologically Ranked Analysis Convention for Execution (TRACE): The Art of Coding That Spins Ariadne's Thread*. Version 2.0.0. Manuscript under peer review. [Repository](https://github.com/MakotoMiyakoshi/Topologically-Ranked-Analysis-Convention-for-Execution-TRACE).

Author ORCID: [0000-0002-4062-6679](https://orcid.org/0000-0002-4062-6679).

## License

Copyright © 2026 Makoto Miyakoshi.

Except where otherwise noted, the contents of this repository are licensed under the [Creative Commons Attribution 4.0 International License (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). See [LICENSE](LICENSE) for the full license text. Third-party material remains subject to its respective rights.
