# Run this script once to install all required packages and initialise renv.
# In RStudio: open ai-hedge-fund.Rproj, then source this file.

if (!requireNamespace("renv", quietly = TRUE)) {
  install.packages("renv")
}

renv::init(bare = TRUE)

pkgs <- c(
  # Data wrangling
  "tidyverse",   # dplyr, tidyr, readr, purrr, stringr, forcats
  "lubridate",   # date/time handling
  "jsonlite",    # read JSON output from the Python system
  "glue",        # string interpolation

  # Visualisation
  "ggplot2",     # already in tidyverse, listed for clarity
  "scales",      # axis formatting (percent, dollar)
  "patchwork",   # combine multiple ggplot panels
  "ggrepel",     # non-overlapping labels

  # Finance
  "TTR",         # technical indicators (SMA, RSI, MACD, …)
  "quantmod",    # OHLCV data & charting
  "PerformanceAnalytics", # portfolio metrics (Sharpe, drawdown, …)
  "xts",         # time-series objects used by quantmod

  # Reporting
  "rmarkdown",
  "knitr"
)

renv::install(pkgs)
renv::snapshot()

message("Setup complete. Packages installed and renv.lock created.")
