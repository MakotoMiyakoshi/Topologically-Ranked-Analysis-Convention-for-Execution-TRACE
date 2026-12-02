# TRACE Pilot 2 p1220：NTLD構造解析 エグゼクティブサマリー（主解析 n = 30）

## 目的

どのような依存構造でTRACEがConventional実行に比べてLLM入力tokenを減らすのか、また正規化total linear discrepancy（NTLD）がincomparability fractionを超える構造的・予測的情報を持つかを検討した。追加の実験的launchは行っていない（launch上限132/132）。

## 主解析の更新（n = 29 → n = 30）

- DAG 8の元のConventional試行（trial_043）は120秒で完了せずtoken telemetryが欠測していたため、旧主解析は29 pairであった。PIの承認によるrescue実験のうち、launch 130（Conventional）はCMD/MXCのfilesystem access問題でstrict gradingに失敗し除外した。環境修正後のlaunch 132（Conventional）とlaunch 131（TRACE）の有効なpairを、PIの決定によりDAG 8の主解析pairとして採用した。sealされたassignment記録から、TRACEはsession 131（launch 131、52274 tokens、21.2秒）、Conventionalはsession 132（launch 132、51881 tokens、17.6秒）と確認した。Δ_8 = +393 tokensで、両条件ともstrict successである。
- rescueのlauncherは300秒の外部timeoutを用いたが、これはprocessを打ち切るwatchdogとしてのみ使われ、モデルには伝わっていない。両sessionのpromptは凍結promptとbyte単位で同一で、codexの引数にtimeoutは含まれず、モデルに見える文脈全体（base instructions、developer・環境メッセージ、tool定義、user prompt）は120秒制限下の元のsessionと正規化後に一致した。実際の所要時間は21.2秒と17.6秒で、元の120秒の完了基準を満たす。
- 主解析は30 DAG（各stage 15）、30個の完全pairとなった。joint successはDAG 13と20のみを除外し28 DAG（各stage 14）である。旧n = 29解析はlegacy_n29に保存した。

## 主な結果（n = 30）

- 平均paired差（TRACE − Conventional）は -3646.3 tokens（95% CI -12148.7〜4856.2、p = 0.388）で、平均的なtoken節約は確認されなかった。
- **incomparability**：標準化傾き 9821.7 tokens（HC3 95% CI 2071.5〜17571.9、p = 0.0149、permutation p = 0.0161）。旧n = 29では 9822.2（p = 0.0153）。
- **NTLD**：標準化傾き 9887.3 tokens（HC3 95% CI 1032.1〜18742.4、p = 0.0300、permutation p = 0.0303）。HC3検定で5%水準の有意性を示した。旧n = 29では 9887.5（p = 0.0305）。
- 並列性の高いDAG（incomparable pairが多く、NTLDが大きい）ほどpaired差はConventional側へ、並列性の低いDAGほどTRACE側へ移る。
- **探索的比較**：ΔAIC（NTLD − incomparability）= -0.09、ΔLOOCV RMSE = 156.7 tokens。AIC差は2未満で、どちらの単一モデルも実質的に優位ではない。NTLDはheld-out予測を改善しなかった。separation factorの偏回帰係数のHC3 p = 0.551。NTLDがincomparabilityを超える独立した情報を持つという証拠は得られていない。
- NTLD主モデルのpoint zero crossingは12-stageで 0.357（bootstrap 95%区間 -0.016〜0.804）、24-stageで 0.607（0.294〜1.328）。確定的な判断閾値ではない。

## 解釈の変化

- 科学的解釈は変わらない。両指標の傾きの符号と5%水準での有意性（HC3およびpermutation）は、旧n = 29解析と同じである。
- NTLDとincomparabilityの比較に関する結論も変わらない（AICの読み、LOOCVの方向、separation factorの結果がn = 29と同じ）。
- DAG 8（Δ = +393）はTRACEがこの1観測で393 tokens多く使った両条件成功pairであり、主解析に含まれる。rescueによる置換pairであることは報告書とmanifestに明記した。
- DAG 13と20はTRACEのstrict failureのため、観測token差は主解析に残し、joint-success感度分析では除外した。失敗課題での少ないtoken使用は効率とはみなさない。

## 結論の位置付け

主解析（30 pair）は事前に規定したモデルによる。感度分析・モデル比較・crossover・advantage regionsは探索的である。NTLDは結果確認後に導入した指標であり、本pilotからNTLDの確証的優位性や普遍的閾値は主張できない。詳細は report_ja.md と report.md を参照。
