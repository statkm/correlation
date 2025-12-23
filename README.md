# 相関指標分析プログラム

このプログラムは、データセット内の変数間の相関関係を包括的に分析し、可視化するRプログラムです。

## 機能

- **データ読み込み**: CSV、TXT、Excel形式のファイルに対応
- **相関係数計算**: Pearson、Spearman、Kendallの相関係数に対応
- **統計的検定**: p値の計算による有意性検定
- **多様な可視化**:
  - 円形プロット
  - ヒートマップ
  - ggplot2による詳細な可視化
  - 統計的に有意な相関のみの表示
- **結果出力**: CSV形式での相関行列・p値の出力、詳細レポート生成

## 必要なパッケージ

プログラムは以下のパッケージを使用します（未インストールの場合は自動でインストールされます）：

- `corrplot`: 相関行列の可視化
- `ggplot2`: データ可視化
- `reshape2`: データ整形
- `psych`: 心理統計
- `Hmisc`: 統計計算

## インストール

必要なパッケージを手動でインストールする場合：

```r
install.packages(c("corrplot", "ggplot2", "reshape2", "psych", "Hmisc"))
```

## 使用方法

### 基本的な使い方

```r
# Rスクリプトを読み込む
source("correlation_analysis.R")

# サンプルデータで分析を実行
result <- run_correlation_analysis("sample_data.csv")
```

### カスタマイズした分析

```r
# 詳細な設定で実行
result <- run_correlation_analysis(
  file_path = "sample_data.csv",
  method = "pearson",      # 相関係数の種類: "pearson", "spearman", "kendall"
  threshold = 0.7,         # 強い相関とみなす閾値
  output_dir = "output"    # 結果の出力先ディレクトリ
)
```

### パラメータ説明

- `file_path`: 分析するデータファイルのパス
- `method`: 相関係数の計算方法
  - `"pearson"`: ピアソンの積率相関係数（デフォルト、線形関係）
  - `"spearman"`: スピアマンの順位相関係数（単調関係）
  - `"kendall"`: ケンドールの順位相関係数
- `threshold`: 強い相関とみなす閾値（0〜1の範囲）
- `output_dir`: 結果ファイルの出力先ディレクトリ

## サンプルデータについて

`sample_data.csv`には以下の変数が含まれています：

- `age`: 年齢
- `income`: 収入
- `education_years`: 教育年数
- `job_satisfaction`: 仕事満足度
- `work_hours`: 労働時間
- `stress_level`: ストレスレベル
- `health_score`: 健康スコア
- `sleep_hours`: 睡眠時間
- `exercise_hours`: 運動時間
- `happiness_score`: 幸福度スコア

## 出力ファイル

分析を実行すると、指定した出力ディレクトリ（デフォルト: `output/`）に以下のファイルが生成されます：

### 可視化ファイル（PNG形式）
- `correlation_circle.png`: 相関行列の円形表示
- `correlation_heatmap.png`: ヒートマップ表示
- `correlation_ggplot.png`: ggplot2による詳細な可視化
- `correlation_significant.png`: 統計的に有意な相関のみを表示

### データファイル（CSV形式）
- `correlation_matrix.csv`: 相関係数の行列
- `p_values.csv`: 統計的有意性のp値

### レポート（TXT形式）
- `analysis_report.txt`: 詳細な分析レポート（記述統計量、相関行列、p値を含む）

## 個別関数の使用

プログラム内の個別関数を使用することもできます：

```r
# データ読み込み
data <- load_data("sample_data.csv")

# 前処理
clean_data <- preprocess_data(data)

# 相関計算
cor_result <- calculate_correlation(clean_data, method = "pearson")

# 可視化
visualize_correlation(cor_result, output_dir = "output")

# サマリー表示
summarize_correlation(cor_result, threshold = 0.7)

# 結果エクスポート
export_results(cor_result, clean_data, output_dir = "output")
```

## 実行例

### RStudioでの実行

1. RStudioを開く
2. `correlation_analysis.R`を開く
3. コンソールで以下を実行：

```r
source("correlation_analysis.R")
result <- run_correlation_analysis("sample_data.csv")
```

### ターミナルでの実行（推奨）

最も簡単な方法：
```bash
Rscript run_analysis.R
```

または、Rを対話的に起動してから実行：
```bash
R
```

Rコンソールで：
```r
source("correlation_analysis.R")
result <- run_correlation_analysis("sample_data.csv")
```

### Jupyter Notebookでの実行

1. Jupyter NotebookまたはJupyterLabを起動
2. `correlation_analysis_vignette.ipynb`を開く
3. IRカーネル（Rカーネル）を選択
4. セルを順番に実行

IRカーネルのインストール方法：
```r
# Rコンソールで実行
install.packages('IRkernel')
IRkernel::installspec()
```

## 解釈のヒント

### 相関係数の強さ
- 0.9 ≤ |r| ≤ 1.0: 非常に強い相関
- 0.7 ≤ |r| < 0.9: 強い相関
- 0.4 ≤ |r| < 0.7: 中程度の相関
- 0.2 ≤ |r| < 0.4: 弱い相関
- 0.0 ≤ |r| < 0.2: ほとんど相関なし

### 統計的有意性（p値）
- p < 0.001: 非常に高度に有意 (***)
- p < 0.01: 高度に有意 (**)
- p < 0.05: 有意 (*)
- p ≥ 0.05: 有意でない (ns)

## トラブルシューティング

### パッケージのインストールエラー

パッケージのインストールに失敗する場合、CRANミラーを指定してください：

```r
options(repos = c(CRAN = "https://cran.rstudio.com/"))
install.packages(c("corrplot", "ggplot2", "reshape2", "psych", "Hmisc"))
```

### メモリエラー

大規模なデータセットでメモリエラーが発生する場合、メモリ制限を増やしてください：

```r
memory.limit(size = 8000)  # Windowsの場合
```

### データ読み込みエラー

- ファイルパスが正しいか確認してください
- ファイルがUTF-8エンコーディングであることを確認してください
- CSVファイルの区切り文字が正しいか確認してください

## ライセンス

このプログラムは教育・研究目的で自由に使用できます。

## 作成日

2025年12月24日
