# 相関指標分析プログラム
# Author: 作成日 2025年12月24日

# 必要なパッケージの読み込み
library(corrplot)  # 相関行列の可視化
library(ggplot2)   # データ可視化
library(reshape2)  # データ整形
library(psych)     # 心理統計
library(Hmisc)     # 統計計算

# パッケージがインストールされていない場合は自動インストール
required_packages <- c("corrplot", "ggplot2", "reshape2", "psych", "Hmisc")
new_packages <- required_packages[!(required_packages %in% installed.packages()[,"Package"])]
if(length(new_packages)) install.packages(new_packages)

# ====================================
# 1. データ読み込み関数
# ====================================
load_data <- function(file_path) {
  cat("データを読み込んでいます:", file_path, "\n")
  
  # ファイル形式に応じて読み込み
  if (grepl("\\.csv$", file_path)) {
    data <- read.csv(file_path, header = TRUE)
  } else if (grepl("\\.txt$", file_path)) {
    data <- read.table(file_path, header = TRUE, sep = "\t")
  } else if (grepl("\\.xlsx?$", file_path)) {
    library(readxl)
    data <- read_excel(file_path)
  } else {
    stop("サポートされていないファイル形式です")
  }
  
  cat("データ読み込み完了:", nrow(data), "行,", ncol(data), "列\n")
  return(data)
}

# ====================================
# 2. データの前処理
# ====================================
preprocess_data <- function(data, remove_na = TRUE) {
  cat("\nデータの前処理を実行中...\n")
  
  # 数値列のみを抽出
  numeric_data <- data[, sapply(data, is.numeric)]
  
  if(ncol(numeric_data) == 0) {
    stop("数値データが見つかりません")
  }
  
  # 欠損値の処理
  if(remove_na) {
    cat("欠損値を含む行を削除します\n")
    numeric_data <- na.omit(numeric_data)
  }
  
  cat("前処理完了:", nrow(numeric_data), "行,", ncol(numeric_data), "列\n")
  return(numeric_data)
}

# ====================================
# 3. 相関係数の計算
# ====================================
calculate_correlation <- function(data, method = "pearson") {
  cat("\n相関係数を計算中 (方法:", method, ")\n")
  
  # 相関係数の計算
  cor_matrix <- cor(data, method = method, use = "complete.obs")
  
  # 統計的有意性の検定（p値の計算）
  # rcorrはpearsonとspearmanのみサポート
  if(method == "kendall") {
    # Kendallの場合は個別に検定を実施
    n_vars <- ncol(data)
    p_matrix <- matrix(1, n_vars, n_vars)
    rownames(p_matrix) <- colnames(data)
    colnames(p_matrix) <- colnames(data)
    
    for(i in 1:(n_vars-1)) {
      for(j in (i+1):n_vars) {
        test_result <- cor.test(data[,i], data[,j], method = "kendall")
        p_matrix[i,j] <- test_result$p.value
        p_matrix[j,i] <- test_result$p.value
      }
    }
    
    result <- list(
      correlation = cor_matrix,
      p_values = p_matrix,
      n = nrow(data)
    )
  } else {
    # PearsonとSpearmanの場合はrcorrを使用
    cor_test <- rcorr(as.matrix(data), type = method)
    
    result <- list(
      correlation = cor_matrix,
      p_values = cor_test$P,
      n = cor_test$n
    )
  }
  
  return(result)
}

# ====================================
# 4. 相関行列の可視化
# ====================================
visualize_correlation <- function(cor_result, output_dir = "output") {
  cat("\n相関行列を可視化中...\n")
  
  # 出力ディレクトリの作成
  if(!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  cor_matrix <- cor_result$correlation
  p_values <- cor_result$p_values
  
  # 1. corrplotを使用した円形表示
  png(file.path(output_dir, "correlation_circle.png"), 
      width = 800, height = 800)
  corrplot(cor_matrix, 
           method = "circle",
           type = "upper",
           tl.col = "black",
           tl.srt = 45,
           addCoef.col = "black",
           number.cex = 0.7,
           title = "相関行列（円形表示）",
           mar = c(0,0,2,0))
  dev.off()
  
  # 2. ヒートマップ表示
  png(file.path(output_dir, "correlation_heatmap.png"), 
      width = 1000, height = 800)
  corrplot(cor_matrix,
           method = "color",
           type = "upper",
           tl.col = "black",
           tl.srt = 45,
           addCoef.col = "white",
           number.cex = 0.8,
           title = "相関行列（ヒートマップ）",
           mar = c(0,0,2,0),
           col = colorRampPalette(c("#BB4444", "#EE9988", "#FFFFFF", 
                                    "#77AADD", "#4477AA"))(200))
  dev.off()
  
  # 3. ggplot2を使用した詳細なヒートマップ
  melted_cor <- melt(cor_matrix)
  melted_p <- melt(p_values)
  melted_data <- cbind(melted_cor, p_value = melted_p$value)
  
  p <- ggplot(melted_data, aes(Var1, Var2, fill = value)) +
    geom_tile(color = "white") +
    geom_text(aes(label = sprintf("%.2f", value)), 
              size = 3, 
              color = ifelse(abs(melted_data$value) > 0.5, "white", "black")) +
    scale_fill_gradient2(low = "#BB4444", high = "#4477AA", 
                         mid = "white", midpoint = 0,
                         limit = c(-1, 1), space = "Lab",
                         name = "相関係数") +
    theme_minimal() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
    labs(title = "相関行列 (ggplot2)",
         x = "", y = "") +
    coord_fixed()
  
  ggsave(file.path(output_dir, "correlation_ggplot.png"), 
         plot = p, width = 10, height = 8)
  
  # 4. 有意な相関のみを強調表示
  png(file.path(output_dir, "correlation_significant.png"), 
      width = 800, height = 800)
  # p値が0.05以下の相関のみを表示
  cor_significant <- cor_matrix
  cor_significant[p_values > 0.05] <- 0
  corrplot(cor_significant,
           method = "color",
           type = "upper",
           tl.col = "black",
           tl.srt = 45,
           addCoef.col = "black",
           number.cex = 0.8,
           title = "統計的に有意な相関 (p < 0.05)",
           mar = c(0,0,2,0),
           col = colorRampPalette(c("#BB4444", "#EE9988", "#FFFFFF", 
                                    "#77AADD", "#4477AA"))(200))
  dev.off()
  
  cat("可視化完了:", output_dir, "ディレクトリに保存されました\n")
}

# ====================================
# 5. 相関分析結果のサマリー
# ====================================
summarize_correlation <- function(cor_result, threshold = 0.7) {
  cat("\n=== 相関分析サマリー ===\n")
  
  cor_matrix <- cor_result$correlation
  p_values <- cor_result$p_values
  
  # 強い相関（閾値以上）を抽出
  high_cor <- which(abs(cor_matrix) >= threshold & 
                    cor_matrix != 1, arr.ind = TRUE)
  
  if(nrow(high_cor) > 0) {
    cat("\n強い相関 (|r| >=", threshold, ") :\n")
    for(i in 1:nrow(high_cor)) {
      row_idx <- high_cor[i, 1]
      col_idx <- high_cor[i, 2]
      
      # 重複を避けるため、上三角のみ表示
      if(row_idx < col_idx) {
        var1 <- rownames(cor_matrix)[row_idx]
        var2 <- colnames(cor_matrix)[col_idx]
        cor_val <- cor_matrix[row_idx, col_idx]
        p_val <- p_values[row_idx, col_idx]
        
        significance <- ifelse(p_val < 0.001, "***",
                              ifelse(p_val < 0.01, "**",
                                    ifelse(p_val < 0.05, "*", "ns")))
        
        cat(sprintf("%s - %s: r = %.3f (p = %.4f) %s\n", 
                   var1, var2, cor_val, p_val, significance))
      }
    }
  } else {
    cat("閾値", threshold, "以上の強い相関は見つかりませんでした\n")
  }
  
  # 基本統計量
  cat("\n相関係数の基本統計量:\n")
  cor_values <- cor_matrix[upper.tri(cor_matrix)]
  cat(sprintf("  平均: %.3f\n", mean(cor_values)))
  cat(sprintf("  中央値: %.3f\n", median(cor_values)))
  cat(sprintf("  標準偏差: %.3f\n", sd(cor_values)))
  cat(sprintf("  最小値: %.3f\n", min(cor_values)))
  cat(sprintf("  最大値: %.3f\n", max(cor_values)))
}

# ====================================
# 6. 結果のエクスポート
# ====================================
export_results <- function(cor_result, data, output_dir = "output") {
  cat("\n結果をエクスポート中...\n")
  
  # 出力ディレクトリの作成
  if(!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  # 相関行列をCSVで保存
  write.csv(cor_result$correlation, 
            file.path(output_dir, "correlation_matrix.csv"))
  
  # p値をCSVで保存
  write.csv(cor_result$p_values, 
            file.path(output_dir, "p_values.csv"))
  
  # 詳細なレポート作成
  sink(file.path(output_dir, "analysis_report.txt"))
  cat("==============================================\n")
  cat("相関分析レポート\n")
  cat("作成日時:", format(Sys.time(), "%Y年%m月%d日 %H:%M:%S"), "\n")
  cat("==============================================\n\n")
  
  cat("データ概要:\n")
  cat("  サンプル数:", nrow(data), "\n")
  cat("  変数数:", ncol(data), "\n")
  cat("  変数名:", paste(colnames(data), collapse = ", "), "\n\n")
  
  cat("記述統計量:\n")
  print(summary(data))
  cat("\n")
  
  cat("相関行列:\n")
  print(round(cor_result$correlation, 3))
  cat("\n")
  
  cat("p値:\n")
  print(round(cor_result$p_values, 4))
  cat("\n")
  
  sink()
  
  cat("エクスポート完了:", output_dir, "ディレクトリに保存されました\n")
}

# ====================================
# 7. メイン実行関数
# ====================================
run_correlation_analysis <- function(file_path, 
                                     method = "pearson",
                                     threshold = 0.7,
                                     output_dir = "output") {
  cat("\n")
  cat("==============================================\n")
  cat("相関指標分析プログラム\n")
  cat("==============================================\n")
  
  # データ読み込み
  raw_data <- load_data(file_path)
  
  # 前処理
  clean_data <- preprocess_data(raw_data)
  
  # 相関計算
  cor_result <- calculate_correlation(clean_data, method = method)
  
  # 可視化
  visualize_correlation(cor_result, output_dir = output_dir)
  
  # サマリー表示
  summarize_correlation(cor_result, threshold = threshold)
  
  # 結果エクスポート
  export_results(cor_result, clean_data, output_dir = output_dir)
  
  cat("\n")
  cat("==============================================\n")
  cat("分析完了！\n")
  cat("==============================================\n")
  
  return(list(
    data = clean_data,
    correlation = cor_result
  ))
}

# ====================================
# 使用例
# ====================================
# # 基本的な使い方
# result <- run_correlation_analysis("sample_data.csv")
#
# # カスタマイズした使い方
# result <- run_correlation_analysis(
#   file_path = "data.csv",
#   method = "spearman",  # pearson, spearman, kendall
#   threshold = 0.6,      # 強い相関の閾値
#   output_dir = "results"
# )
