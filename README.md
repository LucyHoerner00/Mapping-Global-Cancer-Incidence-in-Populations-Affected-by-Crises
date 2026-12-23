# Mapping global cancer incidence in populations affected by crises

R code for the analysis in *Mapping Global Cancer Incidence in Populations Affected by Crises*
(GLOBOCAN 2022 combined with the INFORM Severity Index 2022).

## What the code does

The code calculates the main results of the paper: the number of new cancer cases among people living in crisis-affected areas, with 95% uncertainty intervals, for all countries together and by region, HDI group, crisis type, severity and cancer type, for all ages and for children aged 0-14. The code for the figures and for the Extended Data and Supplementary tables is not part of this repository.

It runs in two steps. `01_inform_harmonisation.Rmd` reads, checks and classifies the monthly INFORM Severity and indicator files (public data only). `02_main_analysis.Rmd` merges the result with GLOBOCAN 2022 incidence estimates and calculates the results.

- **Exposure weight.** For each country, the mean over the months with a crisis of (people living in the affected area / national population), capped at 1.
- **Crisis-affected cancer cases.** GLOBOCAN cases x exposure weight. This is an exposure-weighted, model-based estimate, not a count of observed cases.
- **Sensitivity analyses.** People affected instead of people in the affected area, the 12-month mean, host-only countries set to zero, and inclusion of India.
- **Uncertainty.** 95% uncertainty intervals follow the GLOBOCAN 2022 rule for groups of countries (Annex D) and reflect GLOBOCAN uncertainty only; the exposure weight is treated as fixed.
- **Outputs.** Tables as csv files in `output/`, and the numbers printed in the knitted document.

India is excluded from the main analysis (no complete INFORM severity index in 2022) and shown as a sensitivity analysis. Tonga is excluded (no GLOBOCAN 2022 estimate).

## Folder structure

Everything is in one folder:

```
01_inform_harmonisation.Rmd   step 1: INFORM data only
02_main_analysis.Rmd          step 2: GLOBOCAN merge, weights, results, uncertainty, Table 2
Severity_*.xlsx, inform_*.xlsx   monthly INFORM input files (included)
demo/                         short demo script with small input files (see "Demo")
output/                       created when the code runs
```

## Input files

**Included in this repository:** the monthly INFORM Severity files for 2022 (`Severity_<month>.xlsx` and `inform_<month>.xlsx`), originally from https://drmkc.jrc.ec.europa.eu/inform-index/INFORM-Severity.

**Not included:** all GLOBOCAN- and IARC-related files. They are based on the public sources below, but were retrieved from tables that were already prepared internally at IARC and are not available in this form. The data themselves can be retrieved from the sources (GLOBOCAN from the Global Cancer Observatory, HDI from UNDP). The GLOBOCAN files read by the code have one row per country, sex, cancer site and age group, with the columns the code expects; downloads from the GCO must first be converted to this structure. The demo in `demo/` shows the structure with simulated cases.

All input files are expected in the project folder (the folder of the Rmd files). The file names are set in the chunk `paths` of the Rmd; rename your files or edit the names there.

| Data | Source |
|---|---|
| All GLOBOCAN- and IARC-related files (not included): cancer incidence, population, country information, annexes, HDI | Based on GLOBOCAN 2022 (Global Cancer Observatory, https://gco.iarc.fr/today) and UNDP; retrieved from internal IARC tables |
| INFORM Severity Index 2022 (included): monthly severity and indicator files | INFORM Severity, https://drmkc.jrc.ec.europa.eu/inform-index/INFORM-Severity/Results-and-data |

## System requirements

- **Software:** R 4.4.1 and RStudio 2024.04.2. Pandoc is needed for knitting (included with RStudio). The package versions of a run are printed at the end of the knitted document.
- **Tested on:** R 4.4.1 on [operating system and version, e.g. Windows 11] (to be completed).
- **Hardware:** no non-standard hardware is needed; a normal desktop or laptop computer is sufficient.

## Installation

1. Install R and RStudio.
2. Download or clone this repository.
3. Install the R packages:

```r
install.packages(c("readxl", "dplyr", "tidyr", "readr", "purrr", "stringr", "scales", "knitr", "rmarkdown"))
```

Typical install time: [minutes, to be completed].

## Demo

The folder `demo/` contains a short script that runs the core step of the method (INFORM crisis data, exposure weight, crisis-affected cases) for one month.

- `Severity_june.xlsx`, `inform_jun.xlsx`: INFORM Severity files for June 2022 (public data, same format as the 2022 inputs of the full analysis).
- `population_demo.csv`: national populations (INFORM country indicator sheet).
- `cases_simulated.csv`: **simulated** cancer case counts for eight cancer types. These are random numbers, not GLOBOCAN estimates, and the results are not meaningful. Only the cases are simulated; the INFORM files are the public originals.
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

Expected run time: under 10 seconds. [Add your own test on R 4.4.1 / Windows.]

The demo uses one month and a simple rule (people living in the affected area divided by national population, capped at 1). The full analysis in `02_main_analysis.Rmd` averages over all active months and adds the data checks, scenarios and uncertainty.

## Instructions for use

1. Put the input files in the project folder (see "Input files").
2. Open the folder as an RStudio project, so that the working directory is the folder of the Rmd files.
3. Knit `01_inform_harmonisation.Rmd`. It needs only the INFORM files and creates `output/inform_harmonised.RData`.
4. Knit `02_main_analysis.Rmd`. The chunks must run in order, because later chunks use objects created earlier.
5. The results are printed in the knitted document and written to `output/`. Expected run time: [minutes, to be completed].

### Reproducing the results of the manuscript

Run both documents, in order, on the complete input files. The numbers in the text of the manuscript (for example the number of crisis-affected cancer cases and the share of all cases, with 95% uncertainty intervals) are produced by the chunks in the sections "Global Overview", "Sensitivity analyses and uncertainty" and "Crisis countries: detail table" (Table 2). The tables, figures and Extended Data and Supplementary tables of the paper were prepared from these results, and their code is not included.

## Contact

Lucy Hörner, International Agency for Research on Cancer (IARC/WHO), hornerl@iarc.who.int

## License and citation

The code is released under the MIT license (see `LICENSE`). DOI of the archived version: *to be added (for example Zenodo)*.
