# Creates a dbplyr Data object for each table in tbl_names


suppressPackageStartupMessages({
  library(DBI)
  library(dplyr)
  library(dbplyr)
})

.require_table <- function(con, name){
  if (!(name %in% dbListTables(con))) {
    stop(
      sprintf("Expected table %s not found. Did you run source('R/load_data.R')", name),
              call. = FALSE
    )
  }
  assign(paste0(name, "_tbl"), tbl(con, name), envir = .GlobalEnv)
  invisible(TRUE)
}

# Define all required OMOP tables
.required <- c(
  "attribute_definition", "care_site", "cdm_source", "cohort", "cohort_attribute",
  "cohort_definition", "concept", "concept_relationship", "condition_era", "condition_occurrence",
  "cost", "death", "device_exposure", "dose_era", "drug_era", "drug_exposure",
  "fact_relationship", "location", "measurement", "metadata", "note", "note_nlp",
  "observation", "observation_period", "payer_plan_period", "person",
  "procedure_occurrence", "provider", "specimen", "visit_detail", "visit_occurrence",
  "vocabulary"
)

# Loop through all and require each table
invisible(lapply(.required, function(nm) .require_table(con, nm)))
