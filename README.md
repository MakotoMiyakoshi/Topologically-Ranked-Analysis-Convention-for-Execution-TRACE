<p align="center">
  <img src="TRACE_banner_vector.svg" alt="TRACE: Ariadne's thread" width="760">
</p>

# Topologically Ranked Analysis Convention for Execution (TRACE)

*The Art of Coding That Spins Ariadne's Thread*

**Version 1.0.0 | Manuscript under peer review**

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC_BY_4.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)

**[Read the full manuscript (PDF)](TRACE_v1.0.0.pdf)**

TRACE is a low-burden convention for making computational research **surveyable** and reproducible. It encodes a chosen topological order directly in filenames and directory names, without requiring a workflow engine or a separate workflow specification. Developed through years of EEG research practice, TRACE is also proposed as a transferable rulebook for disciplining the behavior of AI coding agents in computational research.

## Surveyability: make the analysis visible

<p align="center">
  <img src="Figure1.png" alt="Surveyability as externalized order" width="720">
</p>

Reproducibility alone does not ensure that a researcher can quickly understand and rerun an analysis. TRACE externalizes the order of computation in the ordinary file system, reducing the need to reconstruct that order from memory or separate documentation.

## One stage, one output directory

<p align="center">
  <img src="Figure2.png" alt="Comparison of script-level and single-stage ownership" width="760">
</p>

Each logical analysis stage owns exactly one output directory. A primary script and its optional `zz` extension scripts share the same stage and rank. Writes are restricted to that stage's directory; reads from other stages are permitted only from strictly lower-ranked stages. Extension scripts are not independent stages.

## The art of p-numbering

<p align="center">
  <img src="Figure3.png" alt="The anatomy of a p-number and the Decimal Chunking Principle" width="760">
</p>

Primary p-numbers encode stage identity and topological rank. Chunking digits support meaningful groups; annotative digits reserve space for semantically affiliated stages; intranodal digits following `zz` order scripts within a stage without adding independent rank or output ownership. Generous numbering and carefully placed stage boundaries accommodate later changes and reduce avoidable recomputation.

## Using TRACE with AI coding agents

Use the [full manuscript](TRACE_v1.0.0.pdf) as the authoritative rulebook. Section 2 defines the mandatory conventions; Section 3 describes the design principles. The examples on this page introduce TRACE but do not replace its formal specification.

Suggested instruction for an AI coding agent:

> Read the TRACE manuscript before organizing or modifying this computational research project. Follow Section 2 as mandatory conventions and Section 3 as design principles. Do not silently introduce exceptions.

## Evidence and scope

The manuscript reports 22,200 filename-sorting tests, including 21,828 tests of uniform-width listings. All uniform-width tests preserved global stage order; some sorting configurations did not preserve parent-first order. Automated reconstruction therefore requires parsing the p-numbers or a verified sorting procedure. These tests address sorting compatibility, not the cognitive benefits or AI compliance of TRACE.

## Citation

Miyakoshi, M. (2026). *Topologically Ranked Analysis Convention for Execution (TRACE): The Art of Coding That Spins Ariadne's Thread*. Version 1.0.0. Manuscript under peer review. [Repository](https://github.com/MakotoMiyakoshi/Topologically-Ranked-Analysis-Convention-for-Execution-TRACE).

Author ORCID: [0000-0002-4062-6679](https://orcid.org/0000-0002-4062-6679).

## License

Copyright © 2026 Makoto Miyakoshi.

Except where otherwise noted, the contents of this repository are licensed under the [Creative Commons Attribution 4.0 International License (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). See [LICENSE](LICENSE) for the full license text. Third-party material remains subject to its respective rights.
