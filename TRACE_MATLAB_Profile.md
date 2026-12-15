# TRACE MATLAB Profile v1.3.0

Applies with TRACE Rulebook v1.7.0 to MATLAB code. Keywords per BCP 14.

- M1 Nested functions (a function defined inside another function's body, sharing its workspace) MUST NOT be used.
- M2 Local functions MAY contain only boilerplate: path construction, figure cosmetics, logging. Result-affecting logic and parameters MUST reside in numbered scripts or separate function files, never in local functions.
- M3 Anonymous functions MAY be used only for one-line mappings and MUST NOT capture large variables.
- M4 The project root is derived from the script location; ranked directory paths are built from it. No absolute paths to ranked directories. Before using the derived root, a numbered script MUST assert that its containing directory is named \`code\`, so that a script run outside \`<project>/code/\` (e.g., in a default Git clone, L8) halts instead of writing outside the project.
- M5 try/catch MAY enclose only the reading and computation of one item inside a loop (Rulebook E8). It MAY rethrow exceptions identified as programming errors. Write products after the try/catch; on failure, remove the item's products and write its marker. Check product removal and marker creation. In a single-script stage, assert at least one success after the loop. In a multi-script stage, workers do not assert; a final extension with the highest X performs the E8 check on products and markers generated in the current reconstruction.
- M6 Script basenames MUST be valid MATLAB identifiers no longer than \`namelengthmax\` and within filesystem limits.
- M7 Scripts in a \`_vis_\` stage MUST read upstream numerical and computational-statistical products as inputs and MUST write only within their own visualization/reporting output directory. They MUST NOT invoke or reproduce upstream signal-processing, feature-extraction, decomposition, or other numerical pipelines merely to obtain data for figures or reports. Routine inferential statistics on saved, validated products MAY be performed in the \`_vis_\` stage.
- M8 Computationally intensive iterative statistical procedures, including permutation, bootstrap, surrogate-distribution, Monte Carlo, and other substantial resampling procedures, MUST be implemented in independent ranked stages rather than in \`_vis_\` scripts. Their saved results MUST be consumed downstream without repeating the iterative computation.
- M9 Numerical computation stages MUST primarily save machine-readable numerical products, using \`.mat\` as the canonical format for MATLAB-native arrays and structures where appropriate. They MUST NOT generate publication-ready figures. Diagnostic images MAY be generated only when needed for numerical validation, QC, or computational diagnostics; final figures belong in \`_vis_\` stages.
- M10 When practical, a \`_vis_\` stage SHOULD record hashes of its upstream numerical inputs and verify that those inputs remain unchanged during visualization/reporting execution.

Single-script stage, one product per item. \`runOne\` is an analysis-specific helper. O2 reconciliation of removed items is not shown.

\`\`\`matlab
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
\`\`\`
