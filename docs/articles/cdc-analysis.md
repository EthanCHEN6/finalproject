# Comparison of Foodborne and Waterborne Outbreak Sizes

## 1. Introduction

For the second part of my final project, I wanted to compare the number
of reported illnesses per outbreak between foodborne and waterborne
outbreaks.

I focused on single-state outbreaks in the United States from 2009 to
2019 and considered year and region in my analysis.

## 2. Data Source

I used the waterborne dataset provided in the course template. The
original data come from the CDC National Outbreak Reporting System
(NORS).

I used the bundled data from template commit
`0f4c7076c5b572aaacef22ba49f18dbfee7883da`, accessed on November 20,
2026. I chose 2009–2019 because data were available for both
transmission modes during this period, before the COVID-19 pandemic.

Although the dataset is called waterborne, it includes several
transmission modes. Each record represents a reported outbreak.

[CDC NORS data and
documentation](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data)

``` r

library(dplyr)
library(ggplot2)
library(finalproject)

data("waterborne", package = "finalproject")

length(waterborne)
```

    [1] 66713

## 3. Data Preparation

### Converting the List into a Data Frame

The original data are stored as a list. I converted the list into a data
frame to make it easier to filter and summarize the records.

``` r

outbreaks <- bind_rows(waterborne)

dim(outbreaks)
```

    [1] 66713    23

``` r

names(outbreaks)
```

     [1] ":id"                          ":version"
     [3] ":created_at"                  ":updated_at"
     [5] "year"                         "month"
     [7] "state"                        "primary_mode"
     [9] "etiology"                     "etiology_status"
    [11] "setting"                      "illnesses"
    [13] "deaths"                       "water_exposure"
    [15] "water_type"                   "serotype_or_genotype"
    [17] "hospitalizations"             "info_on_hospitalizations"
    [19] "info_on_deaths"               "food_vehicle"
    [21] "ifsac_category"               "food_contaminated_ingredient"
    [23] "animal_type"                 

``` r

outbreaks <- outbreaks |>
  select(year, month, state, primary_mode, illnesses)

head(outbreaks)
```

    # A tibble: 6 × 5
      year  month state      primary_mode illnesses
      <chr> <chr> <chr>      <chr>        <chr>
    1 1971  2     California Water        2
    2 1971  6     Alabama    Water        3
    3 1971  6     Arkansas   Water        98
    4 1971  6     Missouri   Water        2
    5 1971  6     Oregon     Water        200
    6 1971  6     Vermont    Water        3        

``` r

str(outbreaks)
```

    tibble [66,713 × 5] (S3: tbl_df/tbl/data.frame)
     $ year        : chr [1:66713] "1971" "1971" "1971" "1971" ...
     $ month       : chr [1:66713] "2" "6" "6" "6" ...
     $ state       : chr [1:66713] "California" "Alabama" "Arkansas" "Missouri" ...
     $ primary_mode: chr [1:66713] "Water" "Water" "Water" "Water" ...
     $ illnesses   : chr [1:66713] "2" "3" "98" "2" ...

### Converting Variable Types

Year, month, and illnesses were stored as character variables. I
converted them to numeric values.

``` r

outbreaks <- outbreaks |>
  mutate(
    year = as.numeric(year),
    month = as.numeric(month),
    illnesses = as.numeric(illnesses),
    state = na_if(trimws(state), ""),
    primary_mode = na_if(trimws(primary_mode), "")
  )

summary(outbreaks$year)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.
       1971    2009    2014    2013    2018    2023 

``` r

summary(outbreaks$month)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.
      1.000   2.000   5.000   5.692   9.000  12.000 

``` r

summary(outbreaks$illnesses)
```

         Min.   1st Qu.    Median      Mean   3rd Qu.      Max.
         2.00      5.00     14.00     33.25     30.00 403000.00 

``` r

table(outbreaks$primary_mode, useNA = "ifany")
```


                                       Animal contact
                                                  655
    Environmental contamination other than food/water
                                                  132
                                                 Food
                                                24729
                                Indeterminate/unknown
                                                 5677
                                     Person-to-person
                                                32414
                                                Water
                                                 3106 

### Selecting the Study Period and Transmission Modes

I selected outbreaks from 2009 to 2019 and retained only Food and Water
as the primary transmission modes.

``` r

outbreak_period <- outbreaks |>
  filter(year >= 2009, year <= 2019)

nrow(outbreak_period)
```

    [1] 41247

``` r

table(outbreak_period$primary_mode, useNA = "ifany")
```


                                       Animal contact
                                                  464
    Environmental contamination other than food/water
                                                  110
                                                 Food
                                                 9434
                                Indeterminate/unknown
                                                 4476
                                     Person-to-person
                                                25674
                                                Water
                                                 1089 

``` r

outbreak_subset <- outbreak_period |>
  filter(primary_mode %in% c("Food", "Water"))

nrow(outbreak_subset)
```

    [1] 10523

``` r

table(outbreak_subset$primary_mode)
```


     Food Water
     9434  1089 

After filtering by year and transmission mode, I obtained 10,523
outbreaks, including 9,434 foodborne and 1,089 waterborne outbreaks.

### Checking Geographic Locations

I checked the recorded locations before restricting my analysis to the
50 states and Washington, DC.

``` r

location_counts <- outbreak_subset |>
  count(state, sort = TRUE)

print(location_counts, n = Inf)
```

    # A tibble: 53 × 2
       state                    n
       <chr>                <int>
     1 California            1038
     2 Ohio                   797
     3 Florida                755
     4 Illinois               602
     5 Minnesota              576
     6 New York               550
     7 Washington             410
     8 Multistate             405
     9 Michigan               372
    10 Texas                  353
    11 Colorado               347
    12 Wisconsin              312
    13 Maryland               254
    14 Kansas                 246
    15 Arizona                240
    16 Oregon                 225
    17 Pennsylvania           225
    18 Virginia               213
    19 Georgia                210
    20 Tennessee              206
    21 Connecticut            189
    22 Massachusetts          171
    23 Utah                   157
    24 South Carolina         143
    25 Iowa                   106
    26 New Jersey             101
    27 Puerto Rico            100
    28 North Carolina          99
    29 Hawaii                  98
    30 Indiana                 83
    31 Missouri                83
    32 Rhode Island            79
    33 Idaho                   63
    34 Kentucky                61
    35 Louisiana               59
    36 New Mexico              58
    37 Alabama                 57
    38 Alaska                  55
    39 North Dakota            49
    40 Nevada                  46
    41 Oklahoma                38
    42 New Hampshire           37
    43 Nebraska                35
    44 Arkansas                33
    45 West Virginia           31
    46 Wyoming                 28
    47 Montana                 27
    48 Maine                   25
    49 Vermont                 23
    50 Mississippi             16
    51 South Dakota            14
    52 District of Columbia    13
    53 Delaware                10

``` r

other_locations <- outbreak_subset |>
  filter(is.na(state) | !state %in% state.name) |>
  count(state, sort = TRUE)

other_locations
```

    # A tibble: 3 × 2
      state                    n
      <chr>                <int>
    1 Multistate             405
    2 Puerto Rico            100
    3 District of Columbia    13

### Geographic Classification

I excluded multistate outbreaks and outbreaks outside the 50 states and
Washington, DC.

``` r

outbreak_subset <- outbreak_subset |>
  mutate(location_group = case_when(
    is.na(state) ~ "Missing location",
    state == "Multistate" ~ "Multistate",
    state == "Puerto Rico" ~ "Territory",
    state %in% c(state.name, "District of Columbia") ~ "Included",
    TRUE ~ "Other location"
  ))

table(outbreak_subset$location_group)
```


      Included Multistate  Territory
         10018        405        100 

``` r

table(outbreak_subset$location_group,
      outbreak_subset$primary_mode)
```


                 Food Water
      Included   8933  1085
      Multistate  404     1
      Territory    97     3

``` r

outbreak_single <- outbreak_subset |>
  filter(location_group == "Included")

nrow(outbreak_single)
```

    [1] 10018

``` r

table(outbreak_single$primary_mode)
```


     Food Water
     8933  1085 

I used the four regions in R’s state.region dataset and assigned the
District of Columbia to the South.

``` r

region_map <- setNames(as.character(state.region),
                       state.name)

region_map["District of Columbia"] <- "South"

outbreak_single$region <- region_map[outbreak_single$state]

outbreak_single$region <- factor(outbreak_single$region)

outbreak_single$primary_mode <- factor(
  outbreak_single$primary_mode,
  levels = c("Food", "Water")
)

table(outbreak_single$region, useNA = "ifany")
```


    North Central     Northeast         South          West
             3275          1400          2551          2792 

``` r

table(outbreak_single$region,
      outbreak_single$primary_mode)
```


                    Food Water
      North Central 2885   390
      Northeast     1227   173
      South         2202   349
      West          2619   173

I excluded 405 multistate outbreaks and 100 outbreaks in Puerto Rico. No
records had missing locations, leaving 10,018 eligible outbreaks.

## 4. Missing Data

I checked for missing values and nonpositive illness counts before
creating the analysis dataset.

``` r

missing_counts <- outbreak_single |>
  summarise(across(
    c(year, month, state, primary_mode, illnesses, region),
    ~ sum(is.na(.x))
  ))

missing_counts
```

    # A tibble: 1 × 6
       year month state primary_mode illnesses region
      <int> <int> <int>        <int>     <int>  <int>
    1     0     0     0            0         0      0

``` r

sum(outbreak_single$illnesses <= 0, na.rm = TRUE)
```

    [1] 0

``` r

sum(!outbreak_single$month %in% 1:12)
```

    [1] 0

``` r

summary(outbreak_single$illnesses)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.
       2.00    3.00    7.00   16.03   16.00 1341.00 

### Creating the Analysis Dataset

I retained records with positive illness counts and complete values for
the variables used in my regression model.

``` r

outbreak_clean <- outbreak_single |>
  filter(!is.na(illnesses),
         illnesses > 0,
         is.finite(illnesses),
         !is.na(primary_mode),
         !is.na(year),
         !is.na(region))

nrow(outbreak_clean)
```

    [1] 10018

``` r

nrow(outbreak_single) - nrow(outbreak_clean)
```

    [1] 0

``` r

table(outbreak_clean$primary_mode)
```


     Food Water
     8933  1085 

I found no missing values or nonpositive illness counts in the eligible
records. Therefore, all 10,018 outbreaks were retained for my analysis.

## 5. Descriptive Statistics

### Outbreak Size by Transmission Mode

I used the numeric_summary() function from my R package to compare
outbreak sizes between the two groups.

``` r

food_size <- outbreak_clean$illnesses[
  outbreak_clean$primary_mode == "Food"
]

water_size <- outbreak_clean$illnesses[
  outbreak_clean$primary_mode == "Water"
]

food_summary <- numeric_summary(food_size)

water_summary <- numeric_summary(water_size)

size_summary <- bind_rows(
  Food = food_summary,
  Water = water_summary,
  .id = "Mode"
)

knitr::kable(size_summary, digits = 2)
```

| Mode  |    n | missing |  mean |    sd | median | IQR | min |  max |
|:------|-----:|--------:|------:|------:|-------:|----:|----:|-----:|
| Food  | 8933 |       0 | 15.83 | 31.34 |      7 |  14 |   2 |  800 |
| Water | 1085 |       0 | 17.72 | 64.18 |      4 |   9 |   2 | 1341 |

Waterborne outbreaks had a higher mean illness count than foodborne
outbreaks (17.72 vs. 15.83), but a lower median (4 vs. 7). I also
noticed much greater variability in the waterborne group, suggesting
that a few large outbreaks may have increased its mean.

### Outbreak Counts by Year

I summarized the number of reported outbreaks by year, region, and
month.

``` r

year_counts <- table(outbreak_single$year,
                     outbreak_single$primary_mode)

year_counts
```


           Food Water
      2009  645    51
      2010  823    79
      2011  767    72
      2012  789    75
      2013  785    74
      2014  841   103
      2015  885    87
      2016  802   147
      2017  819   125
      2018  975   163
      2019  802   109

### Outbreak Counts by Region

``` r

region_counts <- table(outbreak_single$region,
                       outbreak_single$primary_mode)

region_counts
```


                    Food Water
      North Central 2885   390
      Northeast     1227   173
      South         2202   349
      West          2619   173

### Outbreak Counts by Month

``` r

month_counts <- table(outbreak_single$month,
                      outbreak_single$primary_mode,
                      useNA = "ifany")

month_counts
```


         Food Water
      1   731    50
      2   692    46
      3   862    78
      4   791    66
      5   892    80
      6   841   148
      7   725   227
      8   724   162
      9   625    82
      10  569    56
      11  634    53
      12  847    37

## 6. Data Visualization

### Distribution of Outbreak Sizes

I used a boxplot with a log scale to compare outbreak sizes because the
illness counts cover a wide range.

``` r

ggplot(outbreak_clean,
       aes(x = primary_mode, y = illnesses,
           fill = primary_mode)) +
  geom_boxplot(alpha = 0.7) +
  scale_y_log10() +
  labs(title = "Outbreak Size by Transmission Mode",
       x = "Transmission mode",
       y = "Number of illnesses (log scale)") +
  theme_minimal() +
  theme(legend.position = "none")
```

![](cdc-analysis_files/figure-html/unnamed-chunk-19-1.png)

The boxplot shows that foodborne outbreaks generally had higher illness
counts around the center of the distribution. Both groups had large
outliers, with the largest outbreak appearing in the waterborne group.

### Yearly Outbreak Counts

I plotted the annual number of reported outbreaks to examine changes
over time.

``` r

yearly_data <- outbreak_single |>
  count(year, primary_mode)

ggplot(yearly_data,
       aes(x = year, y = n, color = primary_mode)) +
  geom_line(linewidth = 0.8) +
  geom_point() +
  scale_x_continuous(breaks = 2009:2019) +
  labs(title = "Reported Outbreaks by Year",
       x = "Year",
       y = "Number of outbreaks",
       color = "Transmission mode") +
  theme_minimal()
```

![](cdc-analysis_files/figure-html/unnamed-chunk-20-1.png)

Foodborne outbreaks were reported more frequently throughout the study
period. Both groups reached their highest annual counts in 2018 and
declined in 2019.

### Monthly Outbreak Counts

Since the data contain year and month but not an exact date, I used the
first day of each month as a time index.

``` r

monthly_data <- outbreak_single |>
  filter(month %in% 1:12) |>
  mutate(month_date = as.Date(
    paste(year, month, "01", sep = "-"),
    format = "%Y-%m-%d"
  )) |>
  count(month_date, primary_mode)

monthly_data <- monthly_data |>
  tidyr::complete(
    primary_mode,
    month_date = seq(as.Date("2009-01-01"),
                     as.Date("2019-12-01"),
                     by = "month"),
    fill = list(n = 0)
  )

ggplot(monthly_data,
       aes(x = month_date, y = n, color = primary_mode)) +
  geom_line(linewidth = 0.7) +
  facet_wrap(~ primary_mode,
             ncol = 1,
             scales = "free_y") +
  labs(title = "Monthly Reported Outbreaks",
       x = "Year",
       y = "Number of outbreaks") +
  theme_minimal() +
  theme(legend.position = "none")
```

![](cdc-analysis_files/figure-html/unnamed-chunk-21-1.png)

I observed a clear seasonal pattern in waterborne outbreaks, with more
reports during the summer months, especially July. Foodborne outbreaks
fluctuated throughout the year but showed a less consistent seasonal
pattern.

## 7. Statistical Analysis

### Log Transformation

Since outbreak sizes were right-skewed, I used the natural log of
illness counts as the outcome in my regression model.

``` r

outbreak_clean$log_illnesses <- log(
  outbreak_clean$illnesses
)

summary(outbreak_clean$log_illnesses)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.
     0.6931  1.0986  1.9459  2.0585  2.7726  7.2012 

### Adjusted Linear Regression

I adjusted for year and region because reporting practices and outbreak
characteristics may differ across time and geographic locations. I used
Food as the reference group.

``` r

model_cdc <- lm(log_illnesses ~ primary_mode +
                  factor(year) + region,
                data = outbreak_clean)

summary(model_cdc)
```


    Call:
    lm(formula = log_illnesses ~ primary_mode + factor(year) + region,
        data = outbreak_clean)

    Residuals:
        Min      1Q  Median      3Q     Max
    -1.6227 -0.8449 -0.1517  0.7000  5.3184

    Coefficients:
                      Estimate Std. Error t value Pr(>|t|)
    (Intercept)        2.29549    0.04278  53.664  < 2e-16 ***
    primary_modeWater -0.28435    0.03430  -8.291  < 2e-16 ***
    factor(year)2010  -0.07176    0.05339  -1.344  0.17901
    factor(year)2011  -0.07090    0.05427  -1.306  0.19142
    factor(year)2012  -0.10791    0.05391  -2.002  0.04533 *
    factor(year)2013  -0.12837    0.05399  -2.378  0.01744 *
    factor(year)2014  -0.23880    0.05292  -4.513 6.48e-06 ***
    factor(year)2015  -0.22511    0.05258  -4.281 1.87e-05 ***
    factor(year)2016  -0.13963    0.05293  -2.638  0.00835 **
    factor(year)2017  -0.25677    0.05293  -4.851 1.25e-06 ***
    factor(year)2018  -0.37233    0.05104  -7.294 3.23e-13 ***
    factor(year)2019  -0.35025    0.05338  -6.561 5.61e-11 ***
    regionNortheast    0.01591    0.03382   0.470  0.63812
    regionSouth        0.02035    0.02802   0.726  0.46774
    regionWest        -0.08956    0.02734  -3.276  0.00106 **
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 1.058 on 10003 degrees of freedom
    Multiple R-squared:  0.02012,   Adjusted R-squared:  0.01875
    F-statistic: 14.67 on 14 and 10003 DF,  p-value: < 2.2e-16

``` r

confint(model_cdc)
```

                            2.5 %       97.5 %
    (Intercept)        2.21164389  2.379339422
    primary_modeWater -0.35158001 -0.217129170
    factor(year)2010  -0.17641876  0.032907168
    factor(year)2011  -0.17728546  0.035478266
    factor(year)2012  -0.21358304 -0.002243822
    factor(year)2013  -0.23420048 -0.022540967
    factor(year)2014  -0.34253526 -0.135068859
    factor(year)2015  -0.32817123 -0.122044558
    factor(year)2016  -0.24337065 -0.035882066
    factor(year)2017  -0.36052690 -0.153020249
    factor(year)2018  -0.47238990 -0.272279130
    factor(year)2019  -0.45489091 -0.245607167
    regionNortheast   -0.05038509  0.082198246
    regionSouth       -0.03457759  0.075273804
    regionWest        -0.14314729 -0.035977265

### Geometric Mean Ratio

I exponentiated the Water coefficient and its confidence interval to
obtain the adjusted geometric mean ratio.

``` r

water_coef <- coef(model_cdc)["primary_modeWater"]

water_ci <- confint(model_cdc)["primary_modeWater", ]

ratio <- exp(water_coef)

ratio_ci <- exp(water_ci)

main_results <- data.frame(
  Ratio = unname(ratio),
  Lower_CI = ratio_ci[1],
  Upper_CI = ratio_ci[2]
)

knitr::kable(main_results, digits = 3,
             row.names = FALSE)
```

| Ratio | Lower_CI | Upper_CI |
|------:|---------:|---------:|
| 0.752 |    0.704 |    0.805 |

After adjusting for year and region, I obtained a geometric mean ratio
of 0.752 (95% CI: 0.704–0.805). This suggests that waterborne outbreaks
had an estimated geometric mean illness count about 24.8% lower than
foodborne outbreaks.

The confidence interval excluded 1 under the usual linear regression
assumptions.

## 8. Model Diagnostics

I used diagnostic plots to check the assumptions of my log-transformed
linear regression model.

``` r

old_par <- par(mfrow = c(2, 2))

plot(model_cdc, which = c(1, 2, 3, 5))
```

![](cdc-analysis_files/figure-html/unnamed-chunk-25-1.png)

``` r

par(old_par)
```

The residuals were mostly centered around zero, and the Scale-Location
plot showed no strong overall trend. However, the Q-Q plot showed clear
departures from normality, especially in the tails. The residuals
remained right-skewed even after log transformation.

### Influential Observations

I used Cook’s distance with a threshold of 4/n to identify potentially
influential outbreaks.

``` r

cook <- cooks.distance(model_cdc)

cutoff <- 4 / nobs(model_cdc)

cutoff
```

    [1] 0.0003992813

``` r

sum(cook > cutoff)
```

    [1] 367

``` r

max(cook)
```

    [1] 0.003773428

``` r

top_rows <- order(cook, decreasing = TRUE)[1:5]

influential_outbreaks <- outbreak_clean[top_rows,
  c("year", "state", "primary_mode", "illnesses", "region")]

influential_outbreaks$Cooks_distance <- cook[top_rows]

influential_outbreaks
```

    # A tibble: 5 × 6
       year state     primary_mode illnesses region        Cooks_distance
      <dbl> <chr>     <fct>            <dbl> <fct>                  <dbl>
    1  2013 Illinois  Water             1341 North Central        0.00377
    2  2010 Utah      Water              628 West                 0.00293
    3  2013 Michigan  Water              597 North Central        0.00271
    4  2018 Tennessee Water              693 South                0.00266
    5  2016 Ohio      Water              638 North Central        0.00251

I identified 367 potentially influential records using the 4/n
threshold. The five records with the largest Cook’s distances were all
waterborne outbreaks. I retained them in my main analysis because large
illness counts are not necessarily errors.

## 9. Sensitivity Analysis

I repeated the adjusted analysis after excluding outbreaks above the
pooled 99th percentile of illness counts.

``` r

cutoff_99 <- quantile(outbreak_clean$illnesses,
                      probs = 0.99)

cutoff_99
```

       99%
    143.83 

``` r

outbreak_sensitivity <- outbreak_clean |>
  filter(illnesses <= cutoff_99)

nrow(outbreak_sensitivity)
```

    [1] 9917

``` r

nrow(outbreak_clean) - nrow(outbreak_sensitivity)
```

    [1] 101

``` r

table(outbreak_sensitivity$primary_mode)
```


     Food Water
     8846  1071 

I fitted the same regression model using the restricted dataset.

``` r

model_sensitivity <- lm(log_illnesses ~ primary_mode +
                          factor(year) + region,
                        data = outbreak_sensitivity)

summary(model_sensitivity)
```


    Call:
    lm(formula = log_illnesses ~ primary_mode + factor(year) + region,
        data = outbreak_sensitivity)

    Residuals:
        Min      1Q  Median      3Q     Max
    -1.5827 -0.8180 -0.1312  0.6985  3.4405

    Coefficients:
                       Estimate Std. Error t value Pr(>|t|)
    (Intercept)        2.251404   0.040853  55.109  < 2e-16 ***
    primary_modeWater -0.303000   0.032746  -9.253  < 2e-16 ***
    factor(year)2010  -0.047109   0.050930  -0.925  0.35500
    factor(year)2011  -0.056781   0.051811  -1.096  0.27314
    factor(year)2012  -0.097572   0.051477  -1.895  0.05806 .
    factor(year)2013  -0.102976   0.051488  -2.000  0.04553 *
    factor(year)2014  -0.232187   0.050545  -4.594 4.41e-06 ***
    factor(year)2015  -0.216790   0.050215  -4.317 1.60e-05 ***
    factor(year)2016  -0.133210   0.050548  -2.635  0.00842 **
    factor(year)2017  -0.237299   0.050509  -4.698 2.66e-06 ***
    factor(year)2018  -0.362854   0.048739  -7.445 1.05e-13 ***
    factor(year)2019  -0.317166   0.050910  -6.230 4.86e-10 ***
    regionNortheast    0.024423   0.032204   0.758  0.44824
    regionSouth       -0.002715   0.026758  -0.101  0.91917
    regionWest        -0.084388   0.026037  -3.241  0.00119 **
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 1.004 on 9902 degrees of freedom
    Multiple R-squared:  0.02286,   Adjusted R-squared:  0.02148
    F-statistic: 16.55 on 14 and 9902 DF,  p-value: < 2.2e-16

``` r

confint(model_sensitivity)
```

                            2.5 %       97.5 %
    (Intercept)        2.17132288  2.331485174
    primary_modeWater -0.36718948 -0.238811019
    factor(year)2010  -0.14694147  0.052724060
    factor(year)2011  -0.15834110  0.044779864
    factor(year)2012  -0.19847637  0.003333236
    factor(year)2013  -0.20390393 -0.002048989
    factor(year)2014  -0.33126593 -0.133108088
    factor(year)2015  -0.31522249 -0.118358006
    factor(year)2016  -0.23229372 -0.034126848
    factor(year)2017  -0.33630742 -0.138291484
    factor(year)2018  -0.45839191 -0.267315999
    factor(year)2019  -0.41695995 -0.217372692
    regionNortheast   -0.03870354  0.087549284
    regionSouth       -0.05516575  0.049734884
    regionWest        -0.13542681 -0.033349329

### Comparison of Results

``` r

sensitivity_coef <- coef(model_sensitivity)[
  "primary_modeWater"
]

sensitivity_ci <- confint(model_sensitivity)[
  "primary_modeWater", ]

sensitivity_ratio <- exp(sensitivity_coef)

sensitivity_ratio_ci <- exp(sensitivity_ci)

comparison <- data.frame(
  Model = c("Main analysis", "Sensitivity analysis"),
  N = c(nobs(model_cdc), nobs(model_sensitivity)),
  Ratio = c(ratio, sensitivity_ratio),
  Lower_CI = c(ratio_ci[1], sensitivity_ratio_ci[1]),
  Upper_CI = c(ratio_ci[2], sensitivity_ratio_ci[2])
)

knitr::kable(comparison, digits = 3)
```

| Model                |     N | Ratio | Lower_CI | Upper_CI |
|:---------------------|------:|------:|---------:|---------:|
| Main analysis        | 10018 | 0.752 |    0.704 |    0.805 |
| Sensitivity analysis |  9917 | 0.739 |    0.693 |    0.788 |

The pooled 99th percentile was 143.83. After excluding 101 outbreaks
above this value, the geometric mean ratio changed from 0.752 to 0.739
(95% CI: 0.693–0.788).

The estimates were similar, suggesting that my main finding was not
strongly affected by the largest outbreaks.

## 10. Discussion

One interesting finding was that waterborne outbreaks had a higher
arithmetic mean but a lower median illness count. A few large outbreaks
may explain this difference, which is why I found it useful to compare
outbreak sizes using both descriptive statistics and log-transformed
regression.

The adjusted analysis suggested that waterborne outbreaks had smaller
geometric mean illness counts than foodborne outbreaks. This finding
remained similar after excluding the largest outbreaks.

However, my model explained only about 2% of the variation in log
illness counts. Other factors, such as pathogens and outbreak settings,
may help explain differences in outbreak size.

## 11. Limitations

First, NORS only includes outbreaks that were detected and reported.
Some outbreaks may not have been reported, and illness counts may be
incomplete.

Second, I adjusted for year and region but did not account for other
factors, such as pathogens, season, or outbreak settings.

Third, the residuals were not normally distributed even after log
transformation. Outbreaks reported within the same state may also not be
independent. Therefore, the conventional confidence intervals and
p-values should be interpreted cautiously.

Finally, I excluded multistate outbreaks and outbreaks outside the 50
states and Washington, DC. My findings apply to the selected reported
outbreaks and do not measure individual infection risk.

For future work, I would consider including pathogen and outbreak
setting in the analysis.

## 12. Conclusion

In my analysis of reported single-state outbreaks from 2009 to 2019,
waterborne outbreaks had a lower geometric mean illness count than
foodborne outbreaks after adjusting for year and region.

The sensitivity analysis supported this finding. However, the results
describe associations in reported outbreaks rather than causal effects
of transmission mode.

## AI Assistance

ChatGPT helped me to point out anything in the research questions or
analysis plans that needs correcting. Also help me tidy up the R code
and improve the grammar after I revise the content.
