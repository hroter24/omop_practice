# Reloads the OMOP tables from the CSV's in the RAW folder

library(DBI)
library(glue)
library(tools)   # for file_path_sans_ext

data_dir <- "data/raw/mimic-iv-demo-data-in-the-omop-common-data-model-0.9/1_omop_data_csv"

# discover all csvs
csv_files <- list.files(data_dir, pattern = "\\.csv$", full.names = FALSE)

# table name = file name without .csv (lowercase)
tbl_names <- tolower(file_path_sans_ext(csv_files))

load_csv <- function(con, table_name, csv_file, data_dir = "data/raw") {
  path <- file.path(data_dir, csv_file)
  sql <- glue("
    CREATE OR REPLACE TABLE {`table_name`} AS
    SELECT * FROM read_csv_auto('{path}', header=TRUE, sample_size=-1);
  ")
  dbExecute(con, sql)
}

# Track success/failure for each file
status <- lapply(seq_along(csv_files), function(i) {
  tbl <- tbl_names[i]
  file <- csv_files[i]
  tryCatch(
    {
      load_csv(con, tbl, file, data_dir)
      data.frame(table = tbl, file = file, status = "✅ Success")
    },
    error = function(e) {
      data.frame(table = tbl, file = file, status = paste("❌ Failed:", e$message))
    }
  )
})

# Combine into a single data frame
status_df <- do.call(rbind, status)
print(status_df)