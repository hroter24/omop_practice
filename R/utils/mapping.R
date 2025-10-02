# R/utils/mapping.R
suppressPackageStartupMessages({
  library(DBI)
  library(duckdb)
  library(dplyr)
  library(dbplyr)
  library(glue)
  library(tools)   # file_path_sans_ext
})

# Load all CSVs in data/mappings/ into DuckDB + create <name>_tbl globals
load_all_mappings <- function(con, dir = "data/mappings",
                              prefix = "map_", suffix = "_tbl") {
  if (!dir.exists(dir)) stop("Folder not found: ", dir, call. = FALSE)
  
  files <- list.files(dir, pattern = "\\.csv$", full.names = FALSE)
  if (!length(files)) return(invisible(character()))
  
  bases <- tolower(file_path_sans_ext(files))
  
  for (i in seq_along(files)) {
    path <- file.path(dir, files[i])
    tbl_name <- paste0(prefix, bases[i])
    
    # Create/replace DuckDB table from CSV
    sql <- glue("
      CREATE OR REPLACE TABLE {`tbl_name`} AS
      SELECT * FROM read_csv_auto('{path}', header=TRUE, sample_size=-1);
    ")
    DBI::dbExecute(con, sql)
    
    # Create global dbplyr tbl reference: <base>_tbl
    assign(paste0(bases[i], suffix), dplyr::tbl(con, tbl_name), envir = .GlobalEnv)
  }
  
  invisible(bases)
}
