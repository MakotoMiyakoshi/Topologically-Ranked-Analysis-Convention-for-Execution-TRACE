# TRACE changelog: Rulebook v1.3.0 → v1.4.0, MATLAB Profile v1.0.1 → v1.1.0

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
- Header: scope is limited to analysis projects. The repository that distributes TRACE is not bound by the analysis layout.

## Audit candidates already closed by v1.3.0 or v1.4.0 wording
- Glob or `sprintf` stage addressing: D4.
- Renaming an expensive output directory instead of rerunning: O1 and O5.
- An extension reading a sibling stage written later: D2.
- Adding an extension and running only that extension: E6 and E7.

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

# Rulebook v1.5.0 → v1.5.1, MATLAB Profile v1.2.0 → v1.2.1

Final consistency corrections proposed by GPT-6.2; reviewed by Opus 5.5 (see v1.5.2).

- E6 and §0 (Current): changes to supporting code, external libraries, primary inputs outside the ranked graph, or the computational environment invalidate affected stages and their descendants. If the affected set cannot be established, require full reconstruction.
- E8 (scope): the zero-success criterion applies to final item outcomes of the whole stage in the current reconstruction, including an empty item set. Check within the stage after all item-processing scripts complete, before downstream reads. A worker with no successes does not by itself fail a multi-script stage.
- E8 (integrity): isolated failures leave neither partial nor stale item products. Product-write, cleanup, and marker-management failures propagate rather than being isolated.
- M5 and example: reflect E8; narrow the protected computation, rethrow non-item failures, move product writes outside the try/catch, check cleanup and marker I/O, and distinguish the single-script assertion from multi-script finalization. `runOne` and `isItemFailure` are analysis-specific placeholders; O2 reconciliation of removed items is not shown. This is not a complete executable example.

All other rules and rule IDs are unchanged. Textual review only; MATLAB execution and agent compliance have not been tested.

---

# Rulebook v1.5.1 → v1.5.2, MATLAB Profile v1.2.1 → v1.2.2 (Opus 5.5 release review)

- E8, M5: per-item scope is defined by code region, not by exception type. It covers reading and computing one item; writing products, removing stale products, and managing markers lie outside it.
  - v1.2.1 loaded inputs outside the try. A corrupt input file therefore halted the whole batch, which defeats the author's stated purpose for try/catch (overnight runs must survive outlier datasets).
  - v1.2.1 also made `isItemFailure` classification normative. This is not in the Rulebook and departs from the author's practice. Classification is now MAY. The zero-success check stops systematic programming errors without it.
- E1: completion MUST NOT be achieved by suppressing failures that E8 requires to propagate. This closes an agent misreading of E1 as a license for blanket try/catch.
- G6: a multi-script stage places its E8 check in a final extension with the highest X (e.g., `zz99`). Correction extensions inserted later then still run before the check.
- Verification (A4): the M5 examples of v1.2.1 and v1.2.2 were executed under GNU Octave 8.4.0, not MATLAB. Scope: single stage, single script, with stub helpers. Scenarios: one item fails; failed item recovers (stale marker removed); successful item fails (stale product removed); empty item set (halts); corrupt input (v1.2.1 halts, v1.2.2 isolates); every item fails from a programming error (v1.2.2 halts via the zero-success check). Multi-script stages and MATLAB itself were not tested.
