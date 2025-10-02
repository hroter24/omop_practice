source("R/connect.R")   # creates con to duckdb
source("R/utils/tables.R")    # creates OMOP tables
source("R/utils/mapping.R")     # defines load_all_mappings()
load_all_mappings(con)          # creates map_<csv> tables and <csv>_tbl globals

# Gender distribution
gender_counts <- person_tbl %>%
  left_join(gender_tbl, by = "gender_concept_id") %>%
  group_by(concept_name) %>%
  summarise(n = n(), .groups = "drop") %>%
  arrange(desc(n)) %>%
  collect()

print(gender_counts)