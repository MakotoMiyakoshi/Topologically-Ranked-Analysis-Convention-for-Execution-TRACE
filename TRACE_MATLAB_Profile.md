# TRACE MATLAB Profile v1.3.2

Applies with TRACE Rulebook v1.7.2 to MATLAB code. Keywords per BCP 14.

- M1 Nested functions (a function defined inside another function's body, sharing its workspace) MUST NOT be used.
- M2 Local functions MAY contain only boilerplate: path construction, figure cosmetics, logging. Result-affecting logic and parameters MUST reside in numbered scripts or separate function files, never in local functions.
- M3 Anonymous functions MAY be used only for one-line mappings and MUST NOT capture large variables.
- M4 The project root is derived from the script location; ranked directory paths are built from it. No absolute paths to ranked directories. Before using the derived root, a numbered script MUST assert that its containing directory is named `code`, so that a script run outside `<project>/code/` (e.g., in a default Git clone, L8) halts instead of writing outside the project.
- M5 try/catch MAY enclose only the reading and computation of one item inside a loop (Rulebook E8). It MAY rethrow exceptions identified as programming errors. Write products after the try/catch; on failure, remove the item's products and write its marker. Check product removal and marker creation. In a single-script stage, assert at least one success after the loop. In a multi-script stage, workers do not assert; a final extension with the highest X performs the E8 check on products and markers generated in the current reconstruction.
- M6 Script basenames MUST be valid MATLAB identifiers no longer than `namelengthmax` and within filesystem limits.
- M7 Scripts in a `_vis_` stage MUST read upstream non-visualization products and lower-ranked `_vis_` products as inputs and MUST write only within their own visualization/reporting output directory. They MUST NOT invoke or reproduce upstream signal-processing, feature-extraction, decomposition, or other numerical pipelines merely to obtain data for figures or reports. Routine inferential statistics on saved, validated products MAY be performed in the `_vis_` stage when their results are intended for final reporting and are not inputs to subsequent non-visualization analysis.
- M8 Computationally intensive iterative statistical procedures, including permutation, bootstrap, surrogate-distribution, Monte Carlo, and comparable resampling procedures, MUST be implemented in independent ranked stages rather than in `_vis_` scripts, regardless of runtime. Other statistical workloads exceeding the 10-minute full-workload guideline in O10 MUST also be independent ranked stages. Their saved results MUST be consumed downstream without repeating the computation.
- M9 Numerical/analytical stages MUST primarily save machine-readable numerical products, using `.mat` as the canonical format for MATLAB-native arrays and structures where appropriate. They MUST NOT generate publication-ready figures. Diagnostic images MAY be generated only when needed for numerical validation, QC, or computational diagnostics; final figures belong in `_vis_` stages.
- M10 A `_vis_` stage MUST record SHA-256 hashes of every upstream product it consumes before execution and verify after execution that those products remain unchanged. A mismatch MUST fail the stage. The pre/post hash manifest MUST be saved in the `_vis_` stage's output directory.
- M11 Visualization-only supporting code MUST be separated from supporting code imported by non-visualization stages. Changes to genuinely shared result-affecting helpers continue to invalidate all directly affected stages under E6. Numerical metadata needed for figures (e.g., frequency grids, bin definitions, channel order, units, and model parameters) SHOULD be read from saved upstream products rather than independently reconstructed in visualization code.
- M12 Visual QA MUST be recorded per image product. Record the file SHA-256, TRACE-PIXEL-v1 decoded pixel-data hash, relevant upstream numerical-input hashes, and rendering/decoding environment. The canonicalization and byte serialization MUST follow Rulebook O11 exactly. Prior visual inspection MAY be reused only when decoded pixels and relevant source hashes are unchanged. A metadata-only file-hash change does not require reinspection when pixel and source hashes are unchanged. If canonical decoding cannot be reproduced, the previous QA MUST NOT be reused.
- M13 In accordance with Rulebook D6, non-visualization scripts MUST NOT read from `_vis_` output directories. `_vis_` scripts MAY read from lower-ranked `_vis_` stages.
- M14 MATLAB reference-environment benchmarks under O10 MUST measure wall-clock elapsed time for the complete intended workload in a fresh MATLAB process. The benchmark MUST include MATLAB startup, parallel-pool initialization, input loading, computation, output writing, and required validation; it MUST exclude external scheduler queue time and figure rendering. Record the MATLAB release, toolbox versions, hardware, operating system, worker/thread settings, and workload definition. When startup time is measured externally, retain the exact launch command and timing method in the project protocol record.

Single-script numerical stage, one product per item. `runOne` is an analysis-specific helper. O2 reconciliation of removed items is not shown.

```matlab
codeDir   = fileparts(mfilename('fullpath'));
[root, d] = fileparts(codeDir);                            % M4
assert(strcmp(d, 'code'), 'Not in <project>/code/: %s', codeDir);
inDir  = fullfile(root, 'p1100_preprocess');               % D4
outDir = fullfile(root, 'p1200_run_ica');
[ok, msg] = mkdir(outDir);  assert(ok, '%s', msg);
files = dir(fullfile(inDir, '*.mat'));
files = files(~[files.isdir]);
nOK = 0;
for k = 1:numel(files)
    [~, id] = fileparts(files(k).name);
    outFile = fullfile(outDir, [id '.mat']);
    errFile = fullfile(outDir, ['ERROR_' id '.txt']);
    try
        data   = load(fullfile(inDir, files(k).name));     % per-item scope:
        result = runOne(data);                             % read and compute
    catch
        if isfile(outFile), delete(outFile); end           % no stale product
        assert(~isfile(outFile), 'Cannot remove %s', outFile);
        fid = fopen(errFile, 'w');
        assert(fid > 0, 'Cannot write %s', errFile);
        assert(fclose(fid) == 0, 'Cannot close %s', errFile);
        continue
    end
    save(outFile, 'result');                               % outside scope: propagates
    if isfile(errFile), delete(errFile); end
    assert(~isfile(errFile), 'Cannot remove %s', errFile);
    nOK = nOK + 1;
end
assert(nOK > 0, 'No item succeeded in p1200_run_ica');    % E8, incl. empty item set
```
