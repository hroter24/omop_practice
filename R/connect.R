# Connects to duckcb 

# ---- Packages ----
if (!requireNamespace("duckdb", quietly = TRUE)) install.packages("duckdb")
if (!requireNamespace("DBI", quietly = TRUE)) install.packages("DBI")
if (!requireNamespace("dplyr", quietly = TRUE)) install.packages("dplyr")
if (!requireNamespace("dbplyr", quietly = TRUE)) install.packages("dbplyr")
if (!requireNamespace("here", quietly = TRUE)) install.packages("here")

suppressPackageStartupMessages({library(DBI)
library(duckdb)
library(dplyr)
library(dbplyr)
library(here)
})

# ---- Paths ----
# Set your project root directory
project_root <- here::here()

# Path to DuckDB file
db_path <- file.path(project_root, "db", "omop.duckdb")

# ---- Connect ----
con <- dbConnect(
  duckdb::duckdb(),
  dbdir = db_path,
  read_only = FALSE
)

# ---- Message ----
message("✅ Connected to OMOP DuckDB ")
