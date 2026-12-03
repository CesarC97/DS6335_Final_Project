# DS6335 Final Project

## Project Title

Understanding Missed Clinic Appointments Using SQL, Statistical Modeling, Git/GitHub, and Generative AI.

## Project Description

This project examines missed clinic appointments using SQL, DuckDB, R, and statistical model formulation.

The objective is to identify operational patterns associated with missed appointments and communicate findings to clinic management.

## Repository Contents

- analysis.R: Executes SQL queries and table-editing commands.
- Final_project_generate_data.R: Generates the project database.
- Cesar_Corral_DS6335_Final.Rmd: R Markdown report source.
- Cesar_Corral_DS6335_Final.pdf: Final project report.
- .gitignore: Excludes generated databases and temporary files.

## Requirements

- R and RStudio
- DBI
- duckdb
- knitr
- rmarkdown
- ggplot2

Install the required packages:

```r
install.packages(c(
  "DBI",
  "duckdb",
  "knitr",
  "rmarkdown",
  "ggplot2"
))
```

## Reproducing the Analysis

1. Clone or download this repository.
2. Open the project folder in RStudio.
3. Generate the database:

```r
source("Final_project_generate_data.R")
```

4. Execute the SQL Analysis

```r
source("analysis.R")
```

5. Generate the PDF report:

```r
rmarkdown::render("Cesar_Corral_DS6335_Final.Rmd")
```

The database is generated locally and is intentionally excluded from the GitHub repository.

## Methodology

The analysis excludes Cancelled appointments when calculating missed-appointment rates.

Missed appointments are coded as 1 and Completed appointments as 0.

SQL queries examine appointment outcomes, clinic-level differences, patients without appointments, clinics without appointments, and join cardinalities.

## Reproducibility

The project uses Git and GitHub for version control, with a main branch and a separate development branch.

The database can be regenerated locally using the supplied data-generation script, and the SQL analysis can be executed independently using analysis.R.

The generated database is intentionally excluded from GitHub.
<<<<<<< HEAD

=======
>>>>>>> 2faca5900b73245f6f1531c0bbc26761916d3082
