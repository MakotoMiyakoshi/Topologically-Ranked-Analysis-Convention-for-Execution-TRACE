# Rulebook v1.7.1 → v1.7.2, MATLAB Profile v1.3.1 → v1.3.2 (author-approved clarification of reference benchmarking, adoption baselines, terminology, and canonical pixel QA)

## Adopted

- §0 Terms: defined Non-visualization stage, Declared reference environment, and TRACE adoption record; clarified that stage placement is architectural and based on workload cost, revision frequency, and downstream use rather than mathematical category.
- D6/E6/O9/M7/M9: standardized the general term `non-visualization stage` where the rule concerns every stage outside the terminal `_vis_` subgraph. Retained `Numerical computation stage` only where that specific stage role is intended.
- O10: specified the project-level reference-environment record and full-workload wall-clock benchmark. The 10-minute threshold includes fresh process/session startup, parallel-pool initialization, input loading, computation, output writing, and required validation; excludes scheduler queue time and figure rendering. A workload first measured between 8 and 12 minutes requires three independent fresh-session measurements and is routine only if all three finish within 10 minutes. Unknown environment/workload or borderline runtime defaults to an independent expensive-computation stage. Resampling-based empirical distributions remain independent regardless of runtime.
- O11: standardized TRACE-PIXEL-v1: top-left orientation; 8-bit sRGB; RGB output; alpha compositing on a declared background (default white) in linear-light sRGB; fixed ASCII header; column-major pixel traversal with interleaved RGB channels; SHA-256 over header plus pixel bytes. Vector figures are rasterized at a recorded reference size/resolution. Noncanonical profiles require separate versioning and cannot be compared directly.
- T1/T2: grandfathering now attaches to a recorded project adoption baseline. Each project records Rulebook version, ISO 8601 timestamp with explicit offset, and source snapshot (Git commit SHA or SHA-256 script manifest). Projects without a reliable contemporaneous v1.7.0/v1.7.1 record establish a non-backdated baseline when first adopting v1.7.2.
- MATLAB Profile v1.3.2: aligned terminology; specified MATLAB wall-clock benchmark scope and mandatory canonical pixel-hash implementation.
- README: updated version references and explained reference benchmarking, adoption records, terminal visualization subgraph, and canonical pixel QA.

## Verification and scope

- The current `main` branch was fetched before editing; the update was prepared as a fast-forward commit.
- Rulebook, MATLAB Profile, Changelog, and README were updated together.
- Textual consistency, version references, rule anchors, terminology, benchmark scope, and pixel-hash serialization requirements were checked by rereading the committed files.
- Claude Code reported a p6000-specific test in which two figures were re-exported in two fresh MATLAB sessions: PNG file SHA-256 values differed while decoded pixel content matched between exports and the existing figures. This is an agent-reported, environment-specific test; it is not an independent cross-decoder conformance test of the TRACE-PIXEL-v1 implementation.
- No MATLAB execution, automated dependency-graph conformance test, cross-platform pixel-hash test, or project adoption-record migration was performed.
- The manuscript PDF v2.0.0 was not modified; it remains under peer review and may not yet reflect operational amendments in Rulebook v1.7.2.
- Existing project stages were not renamed, moved, deleted, or rerun as part of this documentation update.

---

# Rulebook v1.7.0 → v1.7.1, MATLAB Profile v1.3.0 → v1.3.1 (author-approved clarification of visualization terminal subgraph, stage placement, and preservation)

## Adopted

- N4: clarified extension naming. A visualization primary uses `p<P>_vis_<D>`; its extensions retain the ordinary N2 form `p<P>zz<X>_<D>` and inherit the stage's visualization identity.
- D6 (new): visualization/reporting stages form a terminal subgraph. Non-visualization stages MUST NOT read from visualization/reporting stages. Visualization/reporting stages MAY read from lower-ranked visualization/reporting stages and from upstream analytical/expensive-computation stages. Numerical/statistical products needed by later analytical computation must remain outside the terminal visualization subgraph.
- D7 (new): supporting code SHOULD be partitioned by responsibility. Visualization-only helpers MUST NOT be dependencies of non-visualization stages. Shared helpers remain shared dependencies under E6. Numerical metadata needed for reporting SHOULD be stored in upstream products and read by visualization stages.
- O9: SHA-256 input preservation checks are now MUST, not SHOULD. A visualization/reporting stage hashes every upstream product it consumes before and after execution and fails if any consumed upstream product changes.
- O10: clarified that statistical placement is determined by full workload, rerun cost, revision frequency, and downstream use—not by the mathematical category of the operation. Routine final-reporting statistics with a complete workload of no more than 10 minutes on the declared reference environment SHOULD reside in a `_vis_` stage. Statistical results needed by later non-visualization analysis remain in ordinary ranked stages regardless of runtime. Permutation, bootstrap, surrogate, Monte Carlo, and comparable iterative empirical-distribution procedures MUST use independent expensive-computation stages regardless of runtime. Other statistical workloads exceeding 10 minutes MUST be independent; unknown or borderline workloads SHOULD be separated.
- O11 (new): visual QA is product-specific. Record file SHA-256, decoded pixel-data hash, relevant source hashes, and rendering/decoding environment. Reuse prior inspection only when decoded pixels and relevant source inputs are unchanged; metadata-only byte changes do not require reinspection.
- E6: terminology and invalidation boundaries now refer to independent expensive-computation stages. Visualization-only changes invalidate only the affected `_vis_` stage and its downstream `_vis_` descendants, not unchanged upstream analytical or expensive-computation stages.
- G4/G6: stage boundaries are based on recomputation cost, revision frequency, and downstream use, not whether the operation is signal processing, matrix/tensor computation, or statistics. Low-cost t-tests and similar final-reporting statistics may remain with figures in a `_vis_` stage.
- T1 (new): existing stages, names, ownership arrangements, and dependency edges at adoption of v1.7.0 are grandfathered. No retroactive renaming, restructuring, deletion, or rerun is required. New stages, new visualization functionality, and new dependency edges must follow v1.7.1. Migration remains subject to user authorization and O5.
- MATLAB Profile v1.3.1: added D6 direction checks, helper separation, mandatory upstream hash verification, and per-image visual-QA fingerprints.

## Verification and scope

- The current `main` branch was fetched before editing; the update was prepared as one fast-forward commit.
- Rulebook, MATLAB Profile, Changelog, and README were updated together.
- The four updated files were fetched again from the committed `main` branch. Version headers, required rule anchors, README cross-references, and the new D6/O9/O10/O11/T1 provisions were checked. This was a targeted textual verification, not a full automated conformance audit.
- No MATLAB execution, automated dependency-graph conformance test, image pixel-hash implementation test, or project migration was performed.
- The manuscript PDF v2.0.0 was not modified; it remains under peer review and may not yet reflect operational amendments in Rulebook v1.7.1.
- Existing projects and stages are grandfathered under T1. No existing stage was renamed, moved, deleted, or rerun as part of this documentation update.

---

# TRACE changelog

# Rulebook v1.6.1 → v1.7.0, MATLAB Profile v1.2.4 → v1.3.0 (author-approved separation of numerical computation, intensive statistics, and visualization/reporting)

## Adopted

- §0 Terms: added Numerical computation stage, Computationally intensive statistical stage, Visualization/reporting stage, Routine inferential statistics, Visualization-only revision, and Validated numerical product.
- N4: reserved `_vis_` as the mandatory descriptor prefix immediately after the p-number for every visualization/reporting stage. The output directory follows the normal stage basename rule.
- O2: clarified that stale-product removal is confined to the owning stage's output directory. A downstream output-set change cannot make upstream products stale.
- O6 (new): numerical computation and visualization/reporting MUST have separate stage ownership. Numerical stages primarily produce machine-readable numerical products, preferably MATLAB `.mat` products where appropriate. Final/presentation figures belong in `_vis_` stages; diagnostic images remain permitted when required for validation, QC, or computational diagnostics.
- O7 (new): defined the scope and permitted products of `_vis_` stages. In addition to figures, these stages may contain routine inferential results, contrasts, confidence intervals, adjusted p-values, statistical summaries, final reports, logs, inventories, and visual-QA records.
- O8 (new): validated numerical products are immutable to downstream stages. Corrections remain the responsibility of the owning stage under O3/E6 or a new higher-ranked corrective stage under O3(c).
- O9 (new): visualization-only revisions MUST NOT trigger numerical recomputation or invalidate unchanged upstream numerical or computationally intensive statistical stages. Only the affected `_vis_` stage and its descendants may be rerun. Input hashes SHOULD be checked.
- O10 (new): routine inferential statistics with modest computational cost SHOULD be performed in `_vis_` stages. Iterative empirical-distribution procedures (permutation, bootstrap, surrogate, Monte Carlo, and similar resampling procedures), plus other statistically intensive procedures, MUST be placed in independent ranked stages. Downstream `_vis_` stages consume saved results rather than repeating the computation.
- E6: clarified invalidation boundaries. A revision confined to a `_vis_` stage affects that stage and descendants, not unchanged upstream numerical or intensive-statistical stages. A revision confined to an intensive-statistical stage affects it and descendants, not unchanged upstream numerical stages. Shared supporting-code changes continue to follow the general E6 rule.
- E7: retained the existing limitation on extension-only reruns and added a recommendation to use stage separation rather than relying on extension-only reruns to avoid expensive recomputation.
- G4: strengthened stage-boundary placement. Expensive numerical computation, iterative intensive statistics, and frequently revised visualization/reporting MUST be separated.
- G6: updated the default construct table for numerical analysis, routine inference, intensive resampling, and final visualization/reporting.
- MATLAB Profile v1.3.0: added M7–M10 for read-only upstream consumption by `_vis_` scripts, separation of intensive iterative statistics, numerical-stage image restrictions, and upstream input-hash checks.
- README: documented the three stage roles, the `_vis_` naming convention, statistical placement, and the no-recomputation guarantee for visualization-only revisions.

## Verification and scope

- Repository files were read from the then-current `main` branch before editing.
- The Rulebook, MATLAB Profile, README, and Changelog were updated together in one commit.
- Textual consistency, rule references, version references, and the proposed stage examples were reviewed.
- No MATLAB execution or automated TRACE conformance test was performed for this documentation-only revision.
- The manuscript PDF v2.0.0 was not modified. It remains under peer review and may not yet reflect the operational amendments in Rulebook v1.7.0.
- Existing projects are not automatically migrated or renumbered. New and redesigned stages MUST follow v1.7.0; migration of existing stages follows normal authorization and dependency rules.

---

# Rulebook v1.6.0 → v1.6.1, MATLAB Profile v1.2.3 → v1.2.4 (Opus 5.5 review; author decision)

v1.6.0 was not approved. Its publication layout could not be produced from a single working tree, and an unrestored clone executed silently outside the project.

- U9 → L2, L8 (author decision: `code/` is the Git working tree).
  - v1.6.0 combined L1 (`.git` only at the project root), L2 (only scripts directly in `code/`), and the L8 ban on publication-only files in `code/`. A compliant workflow therefore had to keep a published copy of the code synchronized by hand with local `code/`. This is a double representation of the code itself, which D5 rejects for order and edges.
  - L2: if `code/` is a Git working tree, it MAY directly contain `.git`, `.gitignore`, `.gitattributes`, `.gitmodules`, `README.md`, and `LICENSE` (with or without an extension). No script reads them. These names do not match the N grammar, so E3 parsing excludes them.
  - L8 rewritten: a code-only publication repository MUST have local `code/` as its working tree. Placement is cloning into `<project>/code/`. The export/restore step and the undefined term "publication-only files" are removed.
- L8 scope: v1.6.0 also bound a repository publishing the whole project, including output directories, which would forbid complete publication in the local layout. Such repositories are now governed by L1, not L8.
- L8 completeness: every primary and extension script MUST be included. Non-redistributable supporting code MAY be omitted; `README.md` states how to obtain it at its pinned version.
- L8 README: MAY name input directories (needed for placement instructions), MUST NOT list stages or their order by hand (D5). D4 binds code, not `README.md`.
- L1: `.gitmodules` added. Submodules are a natural way to pin external code by commit, and the file was missing from the v1.5.0 list.
- Header: a repository distributing TRACE itself is not bound by these rules. The v1.4.0 changelog recorded this exemption, but it was absent from the v1.6.0 header.
- Profile M4 and the example: assert that the script's containing directory is named `code` before using the derived root. Under v1.2.3, a script run in a default clone (`git clone <url>` creates `<repo>/`) resolved the root to the clone's parent and created output directories there without error.
- All other rules and rule IDs are unchanged. Rule count: 41 (40 + L8).
- Verification (A4): GNU Octave 8.4.0 and Git, not MATLAB. Scope: single stage, single script, stub `runOne`. Default clone: v1.2.3 created `p1200_run_ica/` in the clone's parent; v1.2.4 halted at the M4 assertion and created nothing. Clone into `<project>/code/`: v1.2.4 completed; output was written to `<project>/p1200_run_ica/`; `git status` in `code/` was clean. Windows paths, MATLAB itself, submodules, and agent compliance have not been tested.

---

# Rulebook v1.5.2 → v1.6.0, MATLAB Profile v1.2.2 → v1.2.3 (proposed publication-layout amendment)

- L8 (new): a standalone Git repository publishing a TRACE project's analysis code exposes the local `code/` contents at its repository root. Primary and extension scripts appear directly at the root; supporting-code paths relative to `code/` are preserved. A root-level `README.md` must comply with D5 and describe restoration of the local layout, required inputs, and dependencies.
- Scope: distinguish the code-publication layout from the executable local analysis-project layout. L1 and L2 remain unchanged. Restore the local layout before execution; publication-only files must not be placed directly in local `code/`. No particular export or Git workflow is mandated.
- MATLAB Profile: update only the document version and Rulebook compatibility reference. M1–M6 and the code example are unchanged, including the M4 root-path convention.
- All existing Rulebook IDs and unrelated rules are unchanged. Textual consistency and diff checked; Git export/restoration and agent compliance have not been empirically tested. Pending Opus 5.5 review.

---

# Rulebook v1.5.1 → v1.5.2, MATLAB Profile v1.2.1 → v1.2.2 (Opus 5.5 release review)

- E8, M5: per-item scope is defined by code region, not by exception type. It covers reading and computing one item; writing products, removing stale products, and managing markers lie outside it.
  - v1.2.1 loaded inputs outside the try. A corrupt input file therefore halted the whole batch, which defeats the author's stated purpose for try/catch (overnight runs must survive outlier datasets).
  - v1.2.1 also made `isItemFailure` classification normative. This is not in the Rulebook and departs from the author's practice. Classification is now MAY. The zero-success check stops systematic programming errors without it.
- E1: completion MUST NOT be achieved by suppressing failures that E8 requires to propagate. This closes an agent misreading of E1 as a license for blanket try/catch.
- G6: a multi-script stage places its E8 check in a final extension with the highest X (e.g., `zz99`). Correction extensions inserted later then still run before the check.
- Verification (A4): the M5 examples of v1.2.1 and v1.2.2 were executed under GNU Octave 8.4.0, not MATLAB. Scope: single stage, single script, with stub helpers. Scenarios: one item fails; failed item recovers (stale marker removed); successful item fails (stale product removed); empty item set (halts); corrupt input (v1.2.1 halts, v1.2.2 isolates); every item fails from a programming error (v1.2.2 halts via the zero-success check). Multi-script stages and MATLAB itself were not tested.

---

# Rulebook v1.5.0 → v1.5.1, MATLAB Profile v1.2.0 → v1.2.1

Final consistency corrections proposed by GPT-6.2; reviewed by Opus 5.5 (see v1.5.2).

- E6 and §0 (Current): changes to supporting code, external libraries, primary inputs outside the ranked graph, or the computational environment invalidate affected stages and their descendants. If the affected set cannot be established, require full reconstruction.
- E8 (scope): the zero-success criterion applies to final item outcomes of the whole stage in the current reconstruction, including an empty item set. Check within the stage after all item-processing scripts complete, before downstream reads. A worker with no successes does not by itself fail a multi-script stage.
- E8 (integrity): isolated failures leave neither partial nor stale item products. Product-write, cleanup, and marker-management failures propagate rather than being isolated.
- M5 and example: reflect E8; narrow the protected computation, rethrow non-item failures, move product writes outside the try/catch, check cleanup and marker I/O, and distinguish the single-script assertion from multi-script finalization. `runOne` and `isItemFailure` are analysis-specific placeholders; O2 reconciliation of removed items is not shown. This is not a complete executable example.

All other rules and rule IDs are unchanged. Textual review only; MATLAB execution and agent compliance have not been tested.

---

# Rulebook v1.4.0 → v1.5.0, MATLAB Profile v1.1.0 → v1.2.0 (author decisions)

- Status: the Rulebook is the normative specification of TRACE. The manuscript will be synchronized to it.
- U5 → N grammar: `D ::= [A-Za-z0-9_]+`, nonempty.
- U6 → L1, L7:
  - Root-level `.git`, `.gitignore`, and `.gitattributes` are permitted.
  - OS-generated files (`desktop.ini`, `Thumbs.db`, `.DS_Store`) are ignored: not violations, never read.
- U7 → E8, E9:
  - E8: if no item succeeds, the stage MUST fail. This includes an empty item set.
  - E9 (new): aggregating stages, or annotative validation stages, SHOULD list upstream `ERROR_` markers in their products. No MUST on downstream scripts.
- U8 → L6: output directories and products MUST NOT be links. Input directories MAY link to external storage.
- §7 is now empty; new items continue from U9. A1 is reworded to cover any undetermined case.
- Profile M5 and the example: count successes and assert that nOK > 0.

---

# Rulebook v1.3.0 → v1.4.0, MATLAB Profile v1.0.1 → v1.1.0

Response to GPT-6.2's v1.4.0 proposal. Proposal sections are cited as §1–§10.

## Adopted
- §1 Ontology. Ranked node, stage, and input node are now defined in §0. Edges run from any ranked node to a stage; input nodes have no incoming edges. D1, D2, D4, and E6 apply to all ranked nodes. L5's "counts as a stage" clause was removed. "Current" is defined in §0.
- §2 D4. The rule is now language-independent. The full directory name must appear as a literal in the numbered script that initiates the access, and that literal must determine the path; literals in comments and unrelated strings do not count. A glob example was added under Invalid. Non-numbered code must not contain ranked directory names. Text search is stated to be candidate-finding only.
- §3 E8 (partly). A failed item leaves no partial product. A successful recomputation removes the item's marker. A failure to write a marker propagates.
- §4 E6. A revision now includes adding, removing, or modifying an extension, and any change to an input node. Re-execution covers the union of affected stages, in E2 order. The preconditions are stated as current outputs.
- §5 O5. Retirement or renumbering requires user authorization. Consumers are identified before the change. Moving or renaming products in place of regeneration is prohibited.
- §8 M2. Your wording was adopted.
- §9 A4. Four verification states and three scopes. TRACE compliance alone does not establish reproducibility.
- §7 M6. Script basenames are valid identifiers, no longer than `namelengthmax` (not hard-coded) and within filesystem limits.
- Profile M5 and the example were rewritten: write only on success, delete partial products, clear stale markers, assert that the marker was created.

## Deferred to the author (now in §7)
- §6 → U6. Version-control metadata in the root. Extended to OS-generated files (`desktop.ini`, `Thumbs.db`, `.DS_Store`), which violate L1 and O1 literally.
- §7 → U5. Descriptor syntax `[A-Za-z0-9_]+` is proposed and kept pending.
- §3 → U7. "Downstream MUST explicitly handle failed items" changes the author's stated practice, so it is pending. It is merged with a new question from the audit: must a stage in which every item fails itself fail?

## Not adopted
- §3 "Isolation MUST NOT conceal programming errors or silently exclude observations." This cannot be tested as worded. It is replaced by the concrete U7 questions.

## Added from the adversarial audit
- D3. Scratch files outside the root may be used within one script run and must not be read by another script. The literal D3 forbade legitimate toolbox temp files, and nothing forbade a side channel through them.
- D5. A generic runner must not contain p-numbers or ranked directory names. Without this, a runner holding a hardcoded skip list or subset is a second source of truth.
- U8 (new). Symbolic links and junctions. An output directory that is a link satisfies D3 lexically while writing into another node. Raw data linked from external storage is plausible in practice, so this is left to the author.
- Header: scope is limited to analysis projects. The repository that distributes TRACE is not bound by these rules.
