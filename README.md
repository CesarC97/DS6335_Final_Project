# DS6335 Final Project

## Project Title

Understanding Missed Clinic Appointments Using SQL, Statistical Modeling, Git/GitHub, and Generative AI.

## Project Description

This project examines missed clinic appointments using a DuckDB relational database and SQL queries executed through R. The analysis explores appointment outcomes, clinic-level missed appointment rates, patient records without appointments, and differences across visit types.

The project also demonstrates SQL data manipulation, logistic regression model formulation, reproducible analysis, and critical use of generative AI.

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

## Reproducibility

The SQL analysis uses DuckDB and DBI. The original source tables are preserved, while a separate action_log table is created and removed to demonstrate SQL editing operations.
