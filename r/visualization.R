# Visualisation helpers for price data and agent signals.
# Source analysis.R first (it loads prices + libraries).

library(ggplot2)
library(patchwork)
library(scales)

# ── Price + moving averages chart ─────────────────────────────────────────────

plot_price <- function(prices, ticker = "Stock") {
  ggplot(prices, aes(x = time)) +
    geom_line(aes(y = close), colour = "#2c3e50", linewidth = 0.6) +
    geom_line(aes(y = sma_20), colour = "#e74c3c", linewidth = 0.5, na.rm = TRUE) +
    geom_line(aes(y = sma_50), colour = "#3498db", linewidth = 0.5, na.rm = TRUE) +
    scale_y_continuous(labels = dollar_format()) +
    labs(
      title    = paste(ticker, "– Price with SMA 20 (red) & SMA 50 (blue)"),
      x        = NULL,
      y        = "Price (USD)"
    ) +
    theme_minimal(base_size = 13)
}

# ── RSI panel ─────────────────────────────────────────────────────────────────

plot_rsi <- function(prices) {
  ggplot(prices, aes(x = time, y = rsi_14)) +
    geom_line(colour = "#8e44ad", linewidth = 0.6, na.rm = TRUE) +
    geom_hline(yintercept = c(30, 70), linetype = "dashed", colour = "grey50") +
    scale_y_continuous(limits = c(0, 100)) +
    labs(title = "RSI (14)", x = NULL, y = "RSI") +
    theme_minimal(base_size = 13)
}

# ── Volume bar chart ──────────────────────────────────────────────────────────

plot_volume <- function(prices, ticker = "Stock") {
  ggplot(prices, aes(x = time, y = volume)) +
    geom_col(fill = "#95a5a6", width = 1) +
    scale_y_continuous(labels = label_number(scale_cut = cut_short_scale())) +
    labs(title = paste(ticker, "– Volume"), x = NULL, y = "Volume") +
    theme_minimal(base_size = 13)
}

# ── Agent signal heatmap ──────────────────────────────────────────────────────

plot_signals <- function(signals) {
  signal_levels <- c("bullish", "neutral", "bearish")
  signal_colours <- c(bullish = "#27ae60", neutral = "#f39c12", bearish = "#e74c3c")

  signals |>
    mutate(signal = factor(tolower(signal), levels = signal_levels)) |>
    ggplot(aes(x = agent, y = ticker, fill = signal)) +
    geom_tile(colour = "white", linewidth = 0.4) +
    geom_text(aes(label = scales::percent(confidence, accuracy = 1)),
              size = 3, na.rm = TRUE) +
    scale_fill_manual(values = signal_colours, na.value = "grey80", drop = FALSE) +
    labs(title = "Agent signals", x = NULL, y = NULL, fill = "Signal") +
    theme_minimal(base_size = 13) +
    theme(axis.text.x = element_text(angle = 35, hjust = 1))
}

# ── Compose full dashboard ────────────────────────────────────────────────────

# Usage (after sourcing analysis.R):
#   p <- plot_price(prices, TICKER) /
#        plot_rsi(prices) /
#        plot_volume(prices, TICKER)
#   print(p)
#
#   # If signals are loaded:
#   print(plot_signals(signals))
