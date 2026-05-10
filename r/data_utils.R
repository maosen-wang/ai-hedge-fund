# Helper functions for loading data exported by the Python hedge fund system.
# The Python system should export CSV/JSON files to data/exports/ (see README).

library(jsonlite)
library(dplyr)
library(readr)
library(lubridate)

EXPORTS_DIR <- here::here("data", "exports")

# Read a CSV price file written by the Python cache layer.
# Expected columns: time, open, high, low, close, volume
load_prices <- function(ticker, exports_dir = EXPORTS_DIR) {
  path <- file.path(exports_dir, paste0(ticker, "_prices.csv"))
  if (!file.exists(path)) {
    stop("Price file not found: ", path, "\nRun the Python system first to generate exports.")
  }

  read_csv(path, show_col_types = FALSE) |>
    mutate(
      time   = as_date(time),
      ticker = ticker
    ) |>
    arrange(time)
}

# Read financial metrics exported as CSV.
load_financial_metrics <- function(ticker, exports_dir = EXPORTS_DIR) {
  path <- file.path(exports_dir, paste0(ticker, "_metrics.csv"))
  if (!file.exists(path)) {
    stop("Metrics file not found: ", path)
  }

  read_csv(path, show_col_types = FALSE) |>
    mutate(report_period = as_date(report_period))
}

# Read agent signals exported as JSON (one file per run).
load_agent_signals <- function(run_id, exports_dir = EXPORTS_DIR) {
  path <- file.path(exports_dir, paste0(run_id, "_signals.json"))
  if (!file.exists(path)) {
    stop("Signals file not found: ", path)
  }

  raw <- read_json(path, simplifyVector = TRUE)

  # Flatten nested ticker -> agent -> signal structure into a tidy data frame
  purrr::map_dfr(names(raw$ticker_analyses), function(ticker) {
    signals <- raw$ticker_analyses[[ticker]]$analyst_signals
    purrr::map_dfr(names(signals), function(agent) {
      s <- signals[[agent]]
      tibble(
        ticker     = ticker,
        agent      = agent,
        signal     = s$signal %||% NA_character_,
        confidence = s$confidence %||% NA_real_
      )
    })
  })
}

# Null-coalescing operator (base R doesn't have one before 4.4).
`%||%` <- function(x, y) if (!is.null(x)) x else y
