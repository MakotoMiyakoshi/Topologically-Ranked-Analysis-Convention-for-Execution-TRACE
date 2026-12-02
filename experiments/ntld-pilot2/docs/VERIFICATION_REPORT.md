# Level 1 verification

The public candidate was regenerated from the bundled inputs on Windows 11 with MATLAB R2024b Update 3 (24.2.0.2806996) and Statistics and Machine Learning Toolbox 24.2. Both stages completed through the shipped filename-ordered runner. The original research implementation and the earlier package remained read-only during the comparison.

| Check | Result |
| --- | --- |
| Primary analysis | 30 complete pairs (15 per DAG size), including DAG 8 launches 131 and 132. Both rescue conditions were strict successes, with a difference of +393 input tokens. |
| Joint-success and historical sets | 28 joint successes in the primary sample. Historical N = 29 retained and reproduced. |
| Statistical point estimates, uncertainty, and model comparison | Every numeric field in `model_results.json` exactly equal to the canonical values. The four differing leaves are public launch labels and a provenance statement about the private audit. |
| Canonical folder inventory | The same 38 p1220 output paths. Of these, 23 had identical SHA-256 hashes. Differences reflect public provenance, input and output hashes, and binary encoding metadata. |
| MAT files | Exact `isequaln` agreement for every variable in all three p1220 MAT products, including both primary and historical bootstrap draws. |
| Figures | Three regenerated p1220 figures match their canonical decoded pixels. All four p1221 figures match their decoded pixels in the prior verified package. Color maps and alpha arrays agree exactly. All seven are 2640 × 2040. |
| Mathematical validation | Chain, antichain, fork, merge, transitive-edge invariance, four-vertex brute-force checks, and all 30 experimental-DAG transitive reductions passed. |
| Code Analyzer | p1220 reported zero findings in its eleven implementation files. |

Verification state per TRACE A4 is **bitwise identical** for the selected tables and **exact content agreement** for the checked MAT variables and decoded figures. The scope is a full build of the packaged Level 1 project from frozen inputs. The public build rechecks the derived DAG 8 records. The original seals and model-visible context audit require private access. See [Level 2](LEVEL2_RECONSTRUCTION.md) for the separate design and stimulus checks and [Level 3](LEVEL3_METHODOLOGY.md) for acquisition methodology.

## Check the archive and a rerun

To verify the delivered files, from the package root on a system with GNU coreutils run `sha256sum -c SHA256SUMS.txt`. In PowerShell, use the following:

```powershell
Get-Content SHA256SUMS.txt | ForEach-Object {
    $hash, $file = $_ -split '  ', 2
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $file).Hash -ne $hash) {
        throw "SHA-256 mismatch in $file"
    }
}
```

After [regenerating](../README.md#reproduce-level-1) a copy on the verified platform, compare the selected analytical tables from the package root:

```powershell
$stage = 'project/p1220_ntld_structural_analysis'
Get-Content reference_results/comparison-tables.sha256 | ForEach-Object {
    $hash, $file = $_ -split '  ', 2
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $stage $file)).Hash -ne $hash) {
        throw "Reference table mismatch in $file"
    }
}
```

The selected tables live under `reference_results/tables/`. The full canonical p1220 hash inventory is provided in `reference_results/canonical-p1220.sha256` for provenance. Compare MAT variables or decoded image pixels when regenerating binaries. MATLAB may embed generation timestamps. Other MATLAB versions and platforms were outside the verification scope.
