# Mapping global cancer incidence in populations affected by crises

R code for the analysis in *Mapping Global Cancer Incidence in Populations Affected by Crises*
(GLOBOCAN 2022 combined with the INFORM Severity Index 2022).

## What the code does

The analysis has two steps. `01_inform_harmonisation.Rmd` reads, checks and classifies the monthly INFORM Severity and indicator files
(public data only). `02_main_analysis.Rmd` merges the result with GLOBOCAN 2022 incidence estimates and calculates the number of new
cancer cases among people living in crisis-affected areas.

- **Exposure weight.** For each country, the mean over the months with a crisis of (people living in the affected area / national
  population), capped at 1.
- **Crisis-affected cancer cases.** GLOBOCAN cases x exposure weight. This is an exposure-weighted, model-based estimate, not a
  count of observed cases.
- **Sensitivity analyses.** People affected instead of people in the affected area, the 12-month mean, host-only countries set to
  zero, and inclusion of India.
- **Uncertainty.** 95% uncertainty intervals follow the GLOBOCAN 2022 rule for groups of countries (Annex D) and reflect
  GLOBOCAN uncertainty only; the exposure weight is treated as fixed.
- **Outputs.** Tables (csv, Excel, Word) and figures (pdf, svg), written to `output/`.

India is excluded from the main analysis (no complete INFORM severity index in 2022) and shown as a sensitivity analysis. Tonga is
excluded (no GLOBOCAN 2022 estimate).

## Folder structure

```
01_inform_harmonisation.Rmd   step 1: INFORM data only (runs on the INFORM files in the project folder)
02_main_analysis.Rmd          step 2: GLOBOCAN merge, weights, results, tables, figures
Severity_*.xlsx, inform_*.xlsx   INFORM input files (included); GLOBOCAN, HDI and income files go in the same folder (not included, see "Input files")
shape/              optional: IARC/WHO base map for the maps (not included)
demo/               short demo script with small input files (see "Demo")
output/             created when the code runs
```

## Input files

**Included in this repository (top folder):** the monthly INFORM Severity files for 2022 (`Severity_<month>.xlsx`, `inform_<month>.xlsx`, `impact_<month>.xlsx` and the original monthly workbooks), originally from https://drmkc.jrc.ec.europa.eu/inform-index/INFORM-Severity.

**Not included:** all GLOBOCAN-related files, HDI, income groups and the base map. They are not available in the form used for the analysis, but the data themselves can be retrieved from the sources below (GLOBOCAN from the Global Cancer Observatory, HDI from UNDP, income groups from the World Bank). The GLOBOCAN files read by the code have one row per country, sex, cancer site and age group, with the columns the code expects; downloads from the GCO must first be converted to this structure. The demo in `demo/` shows the structure with simulated cases.

All input files are expected in the project folder (the folder of the Rmd files). The file names are set in the chunk `paths` of the Rmd; rename your files or edit the names there.

| Data | Files expected in the project folder | Source |
|---|---|---|
| GLOBOCAN 2022 cancer incidence, population, annexes | `Globocan.csv`, `Globocan_asr_cases_cumrisk_CRC.csv`, `Globocan_asr_cases_cumrisk_child.csv`, `population.csv`, `GCO_country_info.xlsx`, `dict_country.csv`, `G2022_group_membership.csv`, `G2022_incidence_allcancers_SE.csv`, `G2022_incidence_penalties_by_country.csv` | Global Cancer Observatory, https://gco.iarc.fr/today ; GLOBOCAN 2022 annexes, https://gco.iarc.who.int/media/globocan/material/GLOBOCAN2022_annexes.pdf |
| INFORM Severity Index 2022, monthly files | `Severity_<month>.xlsx`, `inform_<month>.xlsx`, `impact_<month>.xlsx`, and the original monthly workbooks (sheet "Reliability") | INFORM Severity, https://drmkc.jrc.ec.europa.eu/inform-index/INFORM-Severity/Results-and-data |
| Human Development Index | `hdi_2022.xlsx`, `HDI_Globocan_2022_missing.csv` | UNDP Human Development Report 2023/24 |
| World Bank income groups | `Income.xlsx` | World Bank country classifications by income level, FY24 |
| Base map (optional, for the maps only) | `shape/` | IARC/WHO base map, (c) IARC/WHO. Without it, the map chunks are skipped. |

Optional: `host_crisis_override.csv` (manual correction of the host classification, columns `crisis_id` and `host_flag`).

## System requirements

- **Software:** R 4.4.1 and RStudio 2024.04.2 (the packages are listed under "Installation"; the exact versions of a run are printed by the chunk `session` at the end of the document). Pandoc is needed for knitting (included with RStudio).
- **Tested on:** R 4.4.1 on [operating system and version, e.g. Windows 11] (to be completed).
- **Hardware:** no non-standard hardware is needed. A normal desktop or laptop computer is sufficient ([memory, e.g. 16 GB] recommended).

## Installation

1. Install R and RStudio.
2. Download or clone this repository.
3. Install the R packages:

```r
install.packages(c(
  "readxl", "dplyr", "tidyr", "tidyverse", "lubridate", "stringr", "forcats", "scales",
  "ggplot2", "ggrepel", "ggpubr", "ggpattern", "patchwork", "plotly", "svglite",
  "flextable", "officer", "janitor", "skimr", "terra", "sf", "data.table",
  "countrycode", "colorspace", "classInt", "knitr", "rmarkdown",
  "openxlsx", "writexl", "readr", "DT"
))
```

Typical install time on a normal desktop computer: [minutes, to be completed] (mostly the packages `sf`, `terra` and `tidyverse`).

## Demo

The folder `demo/` contains a short script that runs the core step of the method (INFORM crisis data, exposure weight, crisis-affected cases) for one month.

- `Severity_june.xlsx`, `inform_jun.xlsx`: INFORM Severity files for June 2022 (public ACAPS data, same format as the 2022 inputs of the full analysis).
- `population_demo.csv`: national populations (INFORM country indicator sheet).
- `cases_simulated.csv`: **simulated** cancer case counts for eight cancer types. These are random numbers, not GLOBOCAN estimates, and the results are not meaningful.
- `demo_exposure_weight.R`: the script (needs only `readxl`, `dplyr`, `readr`, `stringr`).

How to run: open `demo/demo_exposure_weight.R` in RStudio, set the working directory to the `demo` folder (Session > Set Working Directory > To Source File Location) and run the script, or in a terminal run `Rscript demo_exposure_weight.R` from inside `demo/`.

Expected output (printed, and saved as `demo/demo_output.csv`): 74 countries with a quantified crisis, a mean exposure weight of 0.687, and one row per simulated cancer type with the number of cases in crisis-affected areas and the percentage:

```
Countries with a quantified crisis: 74
Mean exposure weight: 0.687

 cancer_label cases_in_crisis_countries cases_crisis percent
       Breast                     79981        50290   62.88
 Cervix uteri                     90247        55628   61.64
   Colorectum                     69785        40209   57.62
    Leukaemia                     76808        45597   59.36
        Liver                     77683        45882   59.06
         Lung                     71573        46754   65.32
     Prostate                     72593        46155   63.58
      Stomach                     70684        45305   64.10
```

Expected run time on a normal desktop computer: under 10 seconds. (Tested with R 4.3.3 on Linux; [add your own test on R 4.4.1 / Windows].)

The demo uses one month and a simple rule (people living in the affected area divided by national population, capped at 1). The full analysis in `02_main_analysis.Rmd` averages over all active months and adds the data checks, scenarios, uncertainty and figures.

## Instructions for use

1. Put the input files in the project folder (see "Input files").
2. Open the folder as an RStudio project, so that the working directory is the folder of the Rmd files.
3. Knit `01_inform_harmonisation.Rmd`. It needs only the INFORM files and creates `output/inform_harmonised.RData`. Check the file names in its chunk `paths`.
4. Knit `02_main_analysis.Rmd` (needs the GLOBOCAN, HDI and income files; file names in its chunk `paths`). The chunks must run in order, because later chunks use objects created earlier.
5. The results are written to `output/`.

### Reproducing the results of the manuscript

Run both documents, in order, on the complete input files listed above. The numbers in the manuscript (for example the number of crisis-affected cancer cases and the share of all cases, with 95% uncertainty intervals) are produced by the chunks in the sections "Global Overview", "Sensitivity analyses and uncertainty" and the table sections; the Excel file `output/manuscript_numbers.xlsx` collects them. The GLOBOCAN files must be in the format described under "Input files".

## Contact

Lucy Hörner, International Agency for Research on Cancer (IARC/WHO), hornerl@iarc.who.int

## License and citation

*To be added: the license of the code and the DOI of the archived version (for example Zenodo).*
