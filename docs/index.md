# finalproject

Yitian(Ethan) Chen · BST260 · Fall 2026

I used NHANES data to study the relationship between BMI and systolic
blood pressure among adults aged 40–79. I found a small positive
association. After adjusting for age, sex, and race/ethnicity, a
five-unit increase in BMI was associated with a 0.96 mmHg higher mean
systolic blood pressure.

I also used CDC data to compare 10,018 foodborne and waterborne
outbreaks reported between 2009 and 2019. The median number of illnesses
was 7 for foodborne outbreaks and 4 for waterborne outbreaks. However,
waterborne outbreaks had a higher average number of illnesses, which may
be explained by a few large outbreaks. I also noticed a clear seasonal
pattern in waterborne outbreaks, especially during the summer.

## Project articles

- [Proposal](https://EthanCHEN6.github.io/finalproject/articles/proposal.html)
- [NHANES
  Analysis](https://EthanCHEN6.github.io/finalproject/articles/nhanes-analysis.html)
- [CDC Outbreak
  Analysis](https://EthanCHEN6.github.io/finalproject/articles/cdc-analysis.html)
- [Project website](https://EthanCHEN6.github.io/finalproject/)

## Install

With R 4.5.0 or later:

``` r

devtools::install_github("EthanCHEN6/finalproject")
data("waterborne", package = "finalproject")
```

## Build the website

Install Quarto and the R packages `pkgdown`, `quarto`, `knitr`, and
`rmarkdown`. Open `finalproject.Rproj` and run:

``` r

pkgdown::build_site()
```

GitHub Pages publishes the `docs/` folder on `main`.

## Course template

This repository is forked from [Vincent Carey’s BST260
template](https://github.com/vjcitn/bst260project-template).
