# Starter analysis script.
# Assumes you have run setup.R once and the Python system has exported data.

library(tidyverse)
library(lubridate)
library(TTR)
library(PerformanceAnalytics)
library(scales)

source(here::here("r", "data_utils.R"))

# ── 1. Load price data ────────────────────────────────────────────────────────

# Replace with your ticker(s) of interest.
TICKER <- "AAPL"

prices <- load_prices(TICKER)
glimpse(prices)

# ── 2. Technical indicators ───────────────────────────────────────────────────

prices <- prices |>
  mutate(
    sma_20  = SMA(close, n = 20),
    sma_50  = SMA(close, n = 50),
    rsi_14  = RSI(close, n = 14),
    daily_return = (close / lag(close)) - 1
  )

# ── 3. Summary statistics ─────────────────────────────────────────────────────

cat("\n── Price summary ──\n")
summary(prices[c("open", "high", "low", "close", "volume")])

cat("\n── Return statistics ──\n")
returns <- na.omit(prices$daily_return)
cat(sprintf(
  "Ann. return : %s\nAnn. vol    : %s\nSharpe      : %.2f\nMax drawdown: %s\n",
  percent(prod(1 + returns)^(252 / length(returns)) - 1, accuracy = 0.1),
  percent(sd(returns) * sqrt(252), accuracy = 0.1),
  mean(returns) / sd(returns) * sqrt(252),
  percent(min(cummax(cumsum(returns)) - cumsum(returns)), accuracy = 0.1)
))

# ── 4. Agent signal summary ───────────────────────────────────────────────────
# Uncomment when signals have been exported by the Python system:
#
# signals <- load_agent_signals("latest")
#
# signals |>
#   count(ticker, signal) |>
#   pivot_wider(names_from = signal, values_from = n, values_fill = 0) |>
#   print()
