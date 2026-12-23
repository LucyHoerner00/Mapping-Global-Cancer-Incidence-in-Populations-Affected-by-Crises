# Demo: exposure weight and crisis-affected cancer cases for one month (INFORM Severity, June 2022)
# Inputs (all in this folder):
#   Severity_june.xlsx, inform_jun.xlsx  INFORM Severity files, June 2022 (public ACAPS data, reformatted)
#   population_demo.csv                  national population (INFORM country indicator sheet)
#   cases_simulated.csv                  SIMULATED cancer cases (not GLOBOCAN data)
# Output: demo_output.csv (and printed summary)
# Run from this folder: Rscript demo_exposure_weight.R

suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(readr)
  library(stringr)
})

# read the INFORM severity file; "x" means no value
sev <- read_excel("Severity_june.xlsx", col_types = "text") %>%
  filter(!is.na(crisis_id)) %>%
  mutate(across(c(severity, conditions, complexity), ~ suppressWarnings(as.numeric(.x))))

# read the INFORM indicator file; the first data row is a units row and is dropped by the crisis-ID pattern
inf <- read_excel("inform_jun.xlsx", col_types = "text")
names(inf) <- str_to_lower(names(inf))
inf <- inf %>%
  transmute(
    crisis_id = `crisis id`,
    iso3      = iso3,
    crisis    = crisis,
    pop_area  = suppressWarnings(as.numeric(`people living in the affected area`)),
    affected  = suppressWarnings(as.numeric(`total # of people affected by the crisis`))
  ) %>%
  filter(str_detect(crisis_id, "^[A-Z]{3}[0-9]{3}$"), !str_detect(crisis_id, "^REG"))

# keep crises with a complete severity index
inf <- inf %>%
  semi_join(sev %>% filter(!is.na(severity), !is.na(conditions), !is.na(complexity)), by = "crisis_id")

pop   <- read_csv("population_demo.csv", show_col_types = FALSE)
cases <- read_csv("cases_simulated.csv", show_col_types = FALSE)

# exposure weight: people living in the affected area / national population, capped at 1 (main definition of the analysis)
# (one month only; the full analysis averages over all active months)
# country-level rows ("Complex", "Multiple", "Country level") take priority, otherwise the highest number
w <- inf %>%
  filter(!is.na(pop_area)) %>%
  mutate(country_row = str_detect(str_to_lower(crisis), "^(complex|multiple|mutliple|country level)")) %>%
  group_by(iso3) %>%
  summarise(pop_area = if (any(country_row)) max(pop_area[country_row]) else max(pop_area), .groups = "drop") %>%
  inner_join(pop, by = "iso3") %>%
  mutate(w = pmin(pop_area / population, 1))

# crisis-affected cases = cases x weight
res <- cases %>%
  inner_join(w %>% select(iso3, w), by = "iso3") %>%
  mutate(cases_crisis = cases * w) %>%
  group_by(cancer_label) %>%
  summarise(cases_in_crisis_countries = sum(cases), cases_crisis = round(sum(cases_crisis)),
            percent = round(100 * sum(cases_crisis) / sum(cases), 2), .groups = "drop")

cat("Countries with a quantified crisis:", nrow(w), "\n")
cat("Mean exposure weight:", round(mean(w$w), 3), "\n\n")
print(as.data.frame(res), row.names = FALSE)
write_csv(res, "demo_output.csv")
