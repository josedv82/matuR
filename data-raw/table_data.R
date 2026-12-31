
#load tables data with intercept parameters from the Khamis-Roche method.
#weight coefficients are the corrected values (Pediatrics 1995;95(3):457)

require(readxl)

table <- read_excel("data-raw/maturation.xlsx", sheet = "table")

usethis::use_data(table, overwrite = TRUE)
