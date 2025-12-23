#!/usr/bin/env Rscript

# 相関分析を実行するスクリプト
# ターミナルから直接実行可能: Rscript run_analysis.R

# エンコーディング設定
Sys.setlocale("LC_ALL", "ja_JP.UTF-8")
options(encoding = "UTF-8")

# 相関分析スクリプトを読み込む
source("correlation_analysis.R")

# サンプルデータで分析を実行
cat("\n==============================================\n")
cat("相関分析を開始します...\n")
cat("==============================================\n\n")

result <- run_correlation_analysis("sample_data.csv")

cat("\n==============================================\n")
cat("分析が正常に完了しました！\n")
cat("結果は output/ ディレクトリに保存されています。\n")
cat("==============================================\n")
