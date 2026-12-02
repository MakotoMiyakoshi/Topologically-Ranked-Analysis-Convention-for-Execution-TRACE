# TRACE Pilot 2 p1220：NTLDに基づく構造解析（日本語報告書、主解析 n = 30）

## 1. 研究課題・推定対象・解析集合

研究課題は、どのような依存構造でTRACEがConventional実行に比べてLLM入力token消費を減らすのか、そして正規化total linear discrepancy（NTLD）がincomparability fractionを超える構造的・予測的情報を持つかである。本stageは解析のみで、実験的launchは追加していない（launch上限132/132）。

推定対象はp1180/p1200と同じで、DAG dごとに Δ_d = T(d, TRACE) − T(d, Conventional)（Task Aのraw input tokens）とし、負の値はTRACEに有利である。独立単位はDAGである。モデルは Δ_d = β0 + β1 Z_d + β2 I(N_d = 24) + ε_d で、Zは30 DAG全体でstage内centeringし、pooled within-stage SD（分母30 − 2）で割った指標である。HC3共分散と9,999回のstage層別residual permutationを用いた。

**主解析の集合（2026-12-01のPI決定で更新）：main DAG 30個（各stage 15）、完全なTask A pair 30個。** DAG 8はrescueによる置換pairで寄与する（第2節）。DAG 8が欠測していた旧主解析（29 pair）は**旧n = 29解析**としてlegacy_n29に保存し、第10節で比較する。

結果は **主解析**（各指標の30 pairモデル）、**感度分析**（共通サポート、joint success、両者の組合せ）、**探索的解析**（モデル比較、同時投入モデル、bootstrap crossover、advantage regions）、**旧解析**（n = 29）に区別する。NTLDはincomparabilityの結果判明後に導入したため、NTLDの解析は確証的ではない。

## 2. DAG 8の置換pairと検証

DAG 8の元のConventional試行（trial_043）は120秒で完了せずtoken telemetryが欠測していたため、旧主解析は29 pairであった。PIの承認によるrescue実験のうち、launch 130（Conventional）はCMD/MXCのfilesystem access問題でstrict gradingに失敗し除外した。環境修正後のlaunch 132（Conventional）とlaunch 131（TRACE）の有効なpairを、PIの決定によりDAG 8の主解析pairとして採用した。sealされたassignment記録から、TRACEはsession 131（launch 131、52274 tokens、21.2秒）、Conventionalはsession 132（launch 132、51881 tokens、17.6秒）と確認した。Δ_8 = +393 tokensで、両条件ともstrict successである。

Level 1再現：sealされたrescue記録は本再現に含まれない。データ管理者がthe private extraction toolで2つのrescue evidence setをそれぞれのseal（reconciliationとevidence manifestのSHA-256）と照合し、掲載された全ファイルを再ハッシュし（rescue-dag08：108ファイル、rescue-dag08-retest132：78ファイル、すべて不変）、正典p1220と同じ記録検査を適用した。p1220はその承認済み抽出（p1215_dag08_rescue_sealed_extract）を読み、記録値を同じ基準とp1210で再確認する。session記録とconditionの対応は、指示書の暫定表ではなく、sealされたassignment.jsonとsession.jsonから抽出した値で決定した（暫定表は両条件にConventionalのsession IDを記載していた）。

**300秒の外部timeoutがpairを無効にしない理由。** rescueのlauncherは300秒の外部timeoutを用いたが、これはprocessを打ち切るwatchdogとしてのみ使われ、モデルには伝わっていない。両sessionのpromptは凍結promptとbyte単位で同一で、codexの引数にtimeoutは含まれず、モデルに見える文脈全体（base instructions、developer・環境メッセージ、tool定義、user prompt）は120秒制限下の元のsessionと正規化後に一致した。実際の所要時間は21.2秒と17.6秒で、元の120秒の完了基準を満たす。 元のtrial_043/044とlaunch 130は履歴証拠としてのみ保持し、trial_044とlaunch 132を組み合わせることはしていない。

## 3. 入力と検証

p0100、p1180、p1200、p1210と承認済みDAG 8抽出（p1215）から 17 ファイルを読み込み、使用前にSHA-256を記録し、解析後に全ハッシュが不変であることを確認した。30個の隣接行列はdesign.matと一致した。
- 旧n = 29のincomparability主モデルをp1180とp1200に対して保存14項目すべてで再現した（最大絶対差 0）。旧解析の感度モデル、point crossover、p1210の記録も再現した。
- stage内平均とpooled scaleは30個の構造値のみに依存し、n = 29とn = 30で同一である。
- 両解析集合で、推定関数はmoderatorStatsと一致し、LOOCV予測はfitlm/predictと一致した（最大絶対差 2.5e-11 tokens）。bootstrapの全800,000回の再推定はp1200の独立実装と有効性フラグが完全一致した（係数の最大相対差 9e-12）。
- Code Analyzer：主スクリプトと 10 個のhelperで指摘0件。

## 4. NTLDの定義と数理的検証

各DAGのtransitive closureからstrict downset D(x)とstrict upset U(x)を求め、net height |D(x)| − |U(x)| の昇順（同値は頂点番号順）に頂点を並べた。この順序は常にlinear extensionである。incomparable pairの位置距離の総和をTLDとし、NTLD = TLD / C(N+1,3) とした。TLD = C(N+1,3) − Σ（位置 × net height）なので昇順が最適であり（Howard, Shull, Streib, Trenk, 2010）、同値の並びはTLDを変えない。NTLD = incomparability fraction × separation factor（= 3 × incomparable pairの平均距離 / (N+1)）。NTLDは本研究での作業名である。
4頂点の上三角DAG全64個（linear extension 315個を全列挙）と名前付き5例で、net-height順のTLDとbrute-force最小値が一致した（最大絶対誤差 0）。

## 5. 構造指標の記述

| Stage | NTLD平均 | NTLD SD | incomparability平均 | separation factor平均 |
|---:|---:|---:|---:|---:|
| 12 | 0.389744 | 0.223729 | 0.512121 | 0.718072 |
| 24 | 0.390551 | 0.271957 | 0.509903 | 0.704431 |

NTLDとincomparabilityの相関は全体で r = 0.9790、stage内pooledで 0.9790 で、ほぼ単調な関係にある。両者の違いを担うseparation factorとincomparabilityの相関は全体 0.7080、stage内 0.7085 である。

## 6. 主解析の結果（n = 30）

30 pairの平均paired差は -3646.27 tokens（95% CI -12148.73〜4856.20、p = 0.3876）で、平均的なtoken節約は確認されなかった。

**incomparability**：標準化傾き 9821.70 tokens（HC3 95% CI 2071.49〜17571.91、HC3 p = 0.01493、permutation p = 0.0161〔seed 202611296〕、R² = 0.2284）。
**NTLD**：標準化傾き 9887.25 tokens（pooled SD 0.249013 あたり。HC3 95% CI 1032.08〜18742.43、HC3 p = 0.03000、permutation p = 0.0303〔seed 2026120122〕、R² = 0.2308）。HC3検定で5%水準の有意性を示した。

並列性の高いDAG（incomparable pairが多く、NTLDが大きい）ほどpaired差はConventional側へ、並列性の低いDAGほどTRACE側へ移る。NTLDの傾きの有意性だけでは、NTLDが追加情報を持つことは示されない（第8節）。

## 7. 感度分析（n = 30のデータ）

joint successはDAG 13と20（TRACEのstrict failure）のみを除外し、28 DAG（各stage 14）である。DAG 8はstrict successのpairとして含まれる。共通サポートは両stageの30 DAG範囲の共通部分に限定する。

| 指標 | 解析集合 | n | 標準化傾き | HC3 95% CI | HC3 p | permutation p | 調整R² |
|---|---|---:|---:|---:|---:|---:|---:|
| incomparability | 主解析 | 30 | 9821.70 | 2071.49〜17571.91 | 0.01493 | 0.0161 | 0.1712 |
| incomparability | 共通サポート | 28 | 7884.50 | -782.16〜16551.16 | 0.07271 | — | 0.1368 |
| incomparability | joint success | 28 | 10172.74 | 2297.59〜18047.88 | 0.01343 | — | 0.1838 |
| incomparability | joint success ∩ 共通サポート | 26 | 8264.73 | -744.12〜17273.59 | 0.07035 | — | 0.1442 |
| ntld | 主解析 | 30 | 9887.25 | 1032.08〜18742.43 | 0.03000 | 0.0303 | 0.1738 |
| ntld | 共通サポート | 26 | 11063.83 | -828.00〜22955.66 | 0.06673 | — | 0.1516 |
| ntld | joint success | 28 | 9895.81 | 843.76〜18947.85 | 0.03339 | — | 0.1740 |
| ntld | joint success ∩ 共通サポート | 24 | 11656.57 | -1048.99〜24362.13 | 0.07017 | — | 0.1603 |

joint successの解析は割付後の成功条件で層別するため、選択バイアスの可能性がある。

## 8. NTLDはincomparabilityを超える情報を持つか（探索的、n = 30）

4モデルとも同じ30 pairを用いた。AIC = −2 logL + 2k（Gaussian最尤分散 RSS/n、k = 回帰係数 + 1）。LOOCVでは各foldで訓練用29 DAGのみからstage内平均とpooled scaleを再計算した。stage指示変数を含むモデルではこの前処理はパラメータ化を変えるだけなので、held-out DAGの構造情報は予測に漏れない。

| モデル | k | AIC | AICc | 調整R² | LOOCV RMSE | LOOCV MAE |
|---|---:|---:|---:|---:|---:|---:|
| incomparability単独 | 4 | 686.33 | 687.93 | 0.1712 | 21719.9 | 17448.3 |
| NTLD単独 | 4 | 686.24 | 687.84 | 0.1738 | 21876.6 | 17629.0 |
| incomparability + NTLD | 5 | 688.20 | 690.70 | 0.1431 | 22541.8 | 18151.7 |
| incomparability + separation factor | 5 | 687.72 | 690.22 | 0.1568 | 22541.8 | 17843.6 |

NTLD − incomparability：ΔAIC = -0.09、ΔAICc = -0.09、ΔLOOCV RMSE = 156.7 tokens、ΔLOOCV MAE = 180.7 tokens。AIC差は2未満で、どちらの単一モデルも実質的に優位ではない。NTLDはheld-out予測を改善しなかった。

| 同時投入モデル | 項 | 係数 | HC3 SE | HC3 95% CI | HC3 p | VIF |
|---|---|---:|---:|---:|---:|---:|
| incomparability + NTLD | incomparability | 3419.42 | 19037.70 | -35713.14〜42551.98 | 0.8588 | 24.05 |
| incomparability + NTLD | ntld | 6539.67 | 21240.23 | -37120.26〜50199.59 | 0.7606 | 24.05 |
| incomparability + NTLD | stage24 | -9886.00 | 8231.12 | -26805.31〜7033.31 | 0.2406 | 1.00 |
| incomparability + separation factor | incomparability | 6909.06 | 4458.61 | -2255.74〜16073.87 | 0.1333 | 2.01 |
| incomparability + separation factor | separation factor | 4111.28 | 6798.45 | -9863.13〜18085.69 | 0.5506 | 2.01 |
| incomparability + separation factor | stage24 | -9886.00 | 8231.11 | -26805.29〜7033.29 | 0.2406 | 1.00 |

incomparability + NTLDモデルでは構造項のVIFが 24.1 で、偏回帰係数は不安定で個別効果として解釈できない（NTLDの偏回帰係数 6539.67、HC3 p = 0.7606）。incomparability + separation factorモデル（VIF 2.01）ではseparation factorの偏回帰係数は 4111.28（HC3 p = 0.5506）であった。総合すると、NTLDがincomparabilityを超える独立した情報を持つという証拠は得られていない。

## 9. Bootstrapとcrossover（探索的、n = 30）

DAG単位のstage層別bootstrapを 50000 回（seed 2026120102、旧解析と同じseedとindex）行い、各stageから15 DAGを復元抽出し、両指標で同一indexを用いた。各反復でstage内平均とpooled scaleを再計算した。30個の結果がすべて観測されているため、欠測を含む反復はない。

| 指標 | 解析集合 | Stage | n | Observed support | Point crossover（位置） | Bootstrap 95%区間 | 有効 / rank deficient / その他無効 | 正の傾き % | 有限 % | support内 % |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| incomparability | 主解析 | 12 | 15 | 0.136〜0.894 | 0.4792（支持域内） | 0.1509〜0.9000 | 50000 / 0 / 0 | 99.4 | 100.0 | 95.1 |
| incomparability | 主解析 | 24 | 15 | 0.163〜0.899 | 0.7279（支持域内） | 0.4238〜1.3734 | 50000 / 0 / 0 | 99.4 | 100.0 | 80.5 |
| incomparability | 共通サポート | 12 | 14 | 0.197〜0.894 | 0.4378（支持域内） | -0.3074〜1.1013 | 50000 / 0 / 0 | 97.6 | 100.0 | 84.7 |
| incomparability | 共通サポート | 24 | 14 | 0.163〜0.891 | 0.8226（支持域内） | 0.2872〜2.2943 | 50000 / 0 / 0 | 97.6 | 100.0 | 59.9 |
| incomparability | joint success | 12 | 14 | 0.136〜0.894 | 0.4586（支持域内） | 0.1019〜0.8376 | 50000 / 0 / 0 | 99.5 | 100.0 | 95.1 |
| incomparability | joint success | 24 | 14 | 0.163〜0.899 | 0.6812（支持域内） | 0.3764〜1.2574 | 50000 / 0 / 0 | 99.5 | 100.0 | 86.1 |
| incomparability | joint success ∩ 共通サポート | 12 | 13 | 0.197〜0.894 | 0.4100（支持域内） | -0.4167〜0.9884 | 50000 / 0 / 0 | 97.9 | 100.0 | 83.1 |
| incomparability | joint success ∩ 共通サポート | 24 | 13 | 0.163〜0.891 | 0.7604（支持域内） | 0.2865〜2.0622 | 50000 / 0 / 0 | 97.9 | 100.0 | 68.6 |
| ntld | 主解析 | 12 | 15 | 0.087〜0.794 | 0.3571（支持域内） | -0.0155〜0.8036 | 50000 / 0 / 0 | 99.1 | 100.0 | 93.1 |
| ntld | 主解析 | 24 | 15 | 0.083〜0.820 | 0.6069（支持域内） | 0.2944〜1.3280 | 50000 / 0 / 0 | 99.1 | 100.0 | 83.9 |
| ntld | 共通サポート | 12 | 15 | 0.087〜0.794 | 0.3606（支持域内） | 0.0002〜0.8386 | 50000 / 0 / 0 | 98.7 | 100.0 | 93.6 |
| ntld | 共通サポート | 24 | 11 | 0.103〜0.650 | 0.5279（支持域内） | 0.1659〜1.2855 | 50000 / 0 / 0 | 98.7 | 100.0 | 71.6 |
| ntld | joint success | 12 | 14 | 0.087〜0.794 | 0.3361（支持域内） | -0.1054〜0.7651 | 50000 / 0 / 0 | 99.1 | 100.0 | 91.4 |
| ntld | joint success | 24 | 14 | 0.083〜0.820 | 0.5726（支持域内） | 0.2368〜1.2637 | 50000 / 0 / 0 | 99.1 | 100.0 | 86.4 |
| ntld | joint success ∩ 共通サポート | 12 | 14 | 0.087〜0.794 | 0.3452（支持域内） | -0.0386〜0.7590 | 50000 / 0 / 0 | 98.9 | 100.0 | 93.5 |
| ntld | joint success ∩ 共通サポート | 24 | 10 | 0.103〜0.650 | 0.4693（支持域内） | 0.1060〜1.1487 | 50000 / 0 / 0 | 98.9 | 100.0 | 78.8 |

point zero crossingはモデルに基づく点推定であり、判断閾値ではない。

**NTLD主モデルのadvantage regions**（observed support上、stageごとに101点）：

| 方法 | Stage | 領域 | NTLD範囲 |
|---|---:|---|---:|
| HC3 pointwise CI | 12 | 不確定 | 0.0874〜0.7937 |
| HC3 pointwise CI | 24 | TRACE節約 | 0.0826〜0.2596 |
| HC3 pointwise CI | 24 | 不確定 | 0.2670〜0.8200 |
| bootstrap percentile pointwise CI | 12 | 不確定 | 0.0874〜0.7937 |
| bootstrap percentile pointwise CI | 24 | TRACE節約 | 0.0826〜0.3112 |
| bootstrap percentile pointwise CI | 24 | 不確定 | 0.3186〜0.8200 |

どちらの帯も条件付き平均に対するpointwise 95%区間であり、simultaneous bandでもprediction intervalでもない。

## 10. 旧n = 29解析との比較：結果はどう変わったか

旧解析（DAG 8欠測、joint successはDAG 8・13・20を除外）はlegacy_n29にそのまま保存した。そのincomparabilityモデルはp1180/p1200の主結果を厳密に再現している。p1180とp1200は不変の履歴記録であり、n = 30の推定値と一致することは期待されない。

| 指標 | 解析 | n | 標準化傾き | HC3 95% CI | HC3 p | permutation p | R² |
|---|---|---:|---:|---:|---:|---:|---:|
| incomparability | 旧 n = 29 | 29 | 9822.18 | 2045.57〜17598.78 | 0.01530 | 0.0159 | 0.2276 |
| incomparability | 主解析 n = 30 | 30 | 9821.70 | 2071.49〜17571.91 | 0.01493 | 0.0161 | 0.2284 |
| ntld | 旧 n = 29 | 29 | 9887.53 | 1004.07〜18771.00 | 0.03052 | 0.0291 | 0.2300 |
| ntld | 主解析 n = 30 | 30 | 9887.25 | 1032.08〜18742.43 | 0.03000 | 0.0303 | 0.2308 |

| 指標 | Stage | 旧n = 29 crossover（bootstrap 95%） | 主解析n = 30 crossover（bootstrap 95%） |
|---|---:|---:|---:|
| incomparability | 12 | 0.4774（0.1138〜0.9405） | 0.4792（0.1509〜0.9000） |
| incomparability | 24 | 0.7279（0.4232〜1.3850） | 0.7279（0.4238〜1.3734） |
| ntld | 12 | 0.3553（-0.0542〜0.8482） | 0.3571（-0.0155〜0.8036） |
| ntld | 24 | 0.6069（0.2937〜1.3441） | 0.6069（0.2944〜1.3280） |

DAG 8（Δ = +393、NTLD 0.3916、incomparability 0.5152、構造範囲の中ほどにある12-stage DAG）を加えたことで、ΔAIC（NTLD − incomparability）は -0.09 から -0.09 に、ΔLOOCV RMSEは 159.7 から 156.7 tokensに、separation factorの偏回帰係数のHC3 pは 0.5499 から 0.5506 に変わった。

科学的解釈は変わらない。両指標の傾きの符号と5%水準での有意性（HC3およびpermutation）は、旧n = 29解析と同じである。NTLDとincomparabilityの比較に関する結論も変わらない（AICの読み、LOOCVの方向、separation factorの結果がn = 29と同じ）。

## 11. 失敗を考慮した解釈

DAG 8は主解析で両条件成功のpairであり、この1観測ではTRACEが393 tokens多く使った（52274 vs 51881）。rescueによる置換pairであることは、failure_aware_classification.csv（pair_source、original_*列）、dag08_rescue_supplement.csv、analysis_manifest.json、図1と図3に記録した。DAG 13（Δ = -14065）とDAG 20（Δ = -25195）はTRACEがstrict gradingに失敗したが、観測token値を主解析に残した。失敗課題での少ないtoken使用は効率の向上ではないため、joint-success感度分析では除外した。

## 12. 図

- figure1_ntld_regression.png：stage別のNTLD主モデル（n = 30）。全30 pair（DAG 8はrescue置換pairとして丸印）、当てはめ平均、pointwise 95% HC3平均CI（網掛け）、近似95% prediction interval（破線）、observed supportの境界、point crossover、比較用の旧n = 29当てはめ平均（灰色の一点鎖線）。
- figure2_ntld_vs_incomparability.png：30 DAGについて、incomparabilityに対するNTLDとseparation factor（構造のみ）。
- figure3_performance_aware_ntld.png：strict successの分類別の30 pair。DAG 8は両条件成功で、由来を丸印で示す。

3図ともUS Letter横（11 × 8.5インチ、240 dpi）で、文字は最小10 ptである。

## 13. 限界

NTLDとincomparabilityはほぼ共線であり、30 pairでは両者を分離する検出力が小さい。NTLDは結果判明後に提案したため、そのp値は確証的ではない。DAG 8のpairは、同じ凍結promptとモデルに見える文脈で後日実施したrescue sessionであり、環境修正後のものである。モデル比較、LOOCV、同時投入モデル、crossover、advantage regionsは探索的である。本pilotは普遍的閾値もTRACEの正確性保証も確立しない。

## 14. 再現性と来歴

MATLAB 24.2.0.2806996 (R2024b) Update 3。TRACE Rulebook v1.6.1（blob 77992ec6013f1e2a5e0832ecd970fb5ccbd55446）、MATLAB Profile v1.2.4（blob 38dd8b6a255a08f22d01ac3bd8574ddb43acefbf）。seed（旧解析と同じ）はbootstrap 2026120102、incomparability permutation 202611296、NTLD permutation 2026120122。Level 1再現では、sealされたevidenceをp1215_dag08_rescue_sealed_extractの承認済み抽出で代替し、環境変数・sealされたログ・project外のファイルは読まない。ハッシュ目録はinput_hashes.sha256、implementation_hashes.sha256、output_hashes.sha256（自身を除き、legacy_n29を含む）。
**p1200のpackaging不一致（L1 adaptation A6：評価しない）**：Level 1の入力ノードp1200_structural_advantage_analysisは本stageが読む7 productのみを含み（p1200 manifestの掲載は24）、アーカイブも含まないため、正典stageのlive directory・アーカイブ照合は意味をもたない。正典の結果は参照出力に保存している。manifestのverification欄の0は凍結結果との最大絶対差であり、完全一致を意味する。
