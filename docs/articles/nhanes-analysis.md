# Association Between BMI and Systolic Blood Pressure

## Abstract

I wanted to see whether adults with higher BMI also had higher systolic
blood pressure. I used 2,031 complete records from the 2011–2012 NHANES
teaching dataset for adults aged 40–79.

After adjusting for age, sex, and race/ethnicity, a five-unit increase
in BMI was associated with a 0.96 mmHg higher mean systolic blood
pressure (95% CI: 0.40–1.53). When I accounted for repeated participant
IDs, the confidence interval became wider (-0.06 to 1.98 mmHg) and
included zero.

## 1. Introduction

An earlier study using NHANES data found that people with higher BMI
tended to have higher systolic blood pressure ([Wu et al.
2017](#ref-Wu2017)).

I was interested in how much the relationship between BMI and systolic
blood pressure would change after accounting for age, sex, and
race/ethnicity.

I also wanted to see whether this relationship was similar for men and
women.

## 2. Data Source

I used the NHANES teaching dataset from the NHANES R package (version
2.1.4), originally based on survey data from the National Center for
Health Statistics.

I focused on adults aged 40–79 in the 2011–2012 survey cycle. Records
coded as age 80 were excluded because ages of 80 and above are grouped
together. I retained repeated participant IDs because they are part of
the resampled teaching dataset.

Data documentation: https://cran.r-project.org/package=NHANES

Code

``` r

library(NHANES)
library(dplyr)
library(ggplot2)
library(finalproject)

nhanes <- NHANES::NHANES

packageVersion("NHANES")
```

    [1] '2.1.4'

Code

``` r

dim(nhanes)
```

    [1] 10000    77

## 3. Data Preparation

I selected adults aged 40–79 from the 2011–2012 survey cycle and kept
the variables needed for my analysis.

Code

``` r

if (!"Sex" %in% names(nhanes)) {
  nhanes$Sex <- nhanes$Gender
}

nhanes_subset <- nhanes |>
  filter(SurveyYr == "2011_12",
         Age >= 40,
         Age <= 79)

nhanes_subset <- nhanes_subset |>
  select(ID, Age, Sex, Race1, BMI, BPSysAve)

nrow(nhanes_subset)
```

    [1] 2107

Code

``` r

head(nhanes_subset)
```

         ID Age    Sex   Race1  BMI BPSysAve
    1 62172  43 female   Black 33.3      103
    2 62199  57   male   White 28.0      110
    3 62199  57   male   White 28.0      110
    4 62199  57   male   White 28.0      110
    5 62199  57   male   White 28.0      110
    6 62209  62 female Mexican 26.0      108

After applying these conditions, I obtained 2,107 records for further
analysis.

## 4. Missing Data

I checked the missing values in each analysis variable and used
complete-case analysis so that both regression models would use the same
records.

Code

``` r

variables <- c("Age", "Sex", "Race1", "BMI", "BPSysAve")

missing_count <- colSums(
  is.na(nhanes_subset[, variables])
)

missing_percent <- missing_count / nrow(nhanes_subset) * 100

missing_table <- data.frame(
  variable = variables,
  missing = missing_count,
  percent = round(missing_percent, 2)
)

missing_table
```

             variable missing percent
    Age           Age       0    0.00
    Sex           Sex       0    0.00
    Race1       Race1       0    0.00
    BMI           BMI      19    0.90
    BPSysAve BPSysAve      60    2.85

Code

``` r

complete_rows <- complete.cases(
  nhanes_subset[, variables]
)

nhanes_clean <- nhanes_subset[complete_rows, ]

nhanes_excluded <- nhanes_subset[!complete_rows, ]

nrow(nhanes_subset)
```

    [1] 2107

Code

``` r

nrow(nhanes_clean)
```

    [1] 2031

Code

``` r

nrow(nhanes_excluded)
```

    [1] 76

Code

``` r

nhanes_clean$Sex <- relevel(
  factor(nhanes_clean$Sex), ref = "female"
)

nhanes_clean$Race1 <- relevel(
  factor(nhanes_clean$Race1), ref = "White"
)
```

I found that BMI and systolic blood pressure were the only two analysis
variables with missing values. Of the 2,107 eligible records, 76 had at
least one missing value and were excluded. This left 2,031 complete
records for my analysis.

### Comparison of Included and Excluded Records

Code

``` r

nhanes_subset$included <- ifelse(
  complete_rows, "Included", "Excluded"
)

comparison <- nhanes_subset |>
  group_by(included) |>
  summarise(
    n = n(),
    mean_age = mean(Age, na.rm = TRUE),
    mean_BMI = mean(BMI, na.rm = TRUE),
    mean_BP = mean(BPSysAve, na.rm = TRUE)
  )

comparison
```

    # A tibble: 2 × 5
      included     n mean_age mean_BMI mean_BP
      <chr>    <int>    <dbl>    <dbl>   <dbl>
    1 Excluded    76     55       28.8    123.
    2 Included  2031     56.0     29.3    125.

Code

``` r

sex_comparison <- table(nhanes_subset$included,
                        nhanes_subset$Sex)

round(prop.table(sex_comparison, margin = 1) * 100, 2)
```


               female  male
      Excluded  60.53 39.47
      Included  49.63 50.37

Code

``` r

race_comparison <- table(nhanes_subset$included,
                         nhanes_subset$Race1)

round(prop.table(race_comparison, margin = 1) * 100, 2)
```


               Black Hispanic Mexican White Other
      Excluded 18.42     5.26    7.89 56.58 11.84
      Included 10.68     5.71    5.56 71.00  7.04

The included and excluded groups had similar mean ages and available BMI
values. However, I noticed that the excluded group had higher
proportions of female and Black records. This suggests that the missing
data may not be completely random.

## 5. Descriptive Statistics

I used the
[`numeric_summary()`](https://EthanCHEN6.github.io/finalproject/reference/numeric_summary.md)
function in my R package to summarize the continuous variables. For
categorical variables, I calculated counts and percentages.

Code

``` r

age_summary <- numeric_summary(nhanes_clean$Age)
bmi_summary <- numeric_summary(nhanes_clean$BMI)
bp_summary <- numeric_summary(nhanes_clean$BPSysAve)

summary_table <- rbind(
  Age = age_summary,
  BMI = bmi_summary,
  BPSysAve = bp_summary
)

round(summary_table, 2)
```

                n missing   mean    sd median   IQR  min   max
    Age      2031       0  55.97 10.33   55.0 17.00 40.0  79.0
    BMI      2031       0  29.31  6.35   28.3  7.75 16.6  62.8
    BPSysAve 2031       0 124.63 17.15  123.0 20.00 81.0 221.0

Code

``` r

table(nhanes_clean$Sex)
```


    female   male
      1008   1023 

Code

``` r

round(prop.table(table(nhanes_clean$Sex)) * 100, 2)
```


    female   male
     49.63  50.37 

Code

``` r

table(nhanes_clean$Race1)
```


       White    Black Hispanic  Mexican    Other
        1442      217      116      113      143 

Code

``` r

round(prop.table(table(nhanes_clean$Race1)) * 100, 2)
```


       White    Black Hispanic  Mexican    Other
       71.00    10.68     5.71     5.56     7.04 

In my final analysis sample, the mean age was 55.97 years, the mean BMI
was 29.31 kg/m², and the mean systolic blood pressure was 124.63 mmHg.

The numbers of female and male records were quite similar. About 71% of
the records were classified as White in the Race1 variable.

## 6. Data Visualization

I used histograms to examine the distributions of BMI and systolic blood
pressure.

Code

``` r

ggplot(nhanes_clean, aes(x = BMI)) +
  geom_histogram(binwidth = 2,
                 fill = "steelblue",
                 color = "white") +
  labs(title = "Distribution of BMI",
       x = "BMI (kg/m²)",
       y = "Number of records") +
  theme_minimal()
```

![](nhanes-analysis_files/figure-html/unnamed-chunk-10-1.png)

Code

``` r

ggplot(nhanes_clean, aes(x = BPSysAve)) +
  geom_histogram(binwidth = 5,
                 fill = "steelblue",
                 color = "white") +
  labs(title = "Distribution of Systolic Blood Pressure",
       x = "Systolic blood pressure (mmHg)",
       y = "Number of records") +
  theme_minimal()
```

![](nhanes-analysis_files/figure-html/unnamed-chunk-11-1.png)

Both distributions are right-skewed. Most BMI values are between 20 and
35 kg/m², while most systolic blood pressure values are between 100 and
140 mmHg.

I added a linear regression line and a LOESS curve to explore the
relationship between BMI and systolic blood pressure.

Code

``` r

ggplot(nhanes_clean, aes(x = BMI, y = BPSysAve)) +
  geom_point(alpha = 0.2) +
  geom_smooth(method = "lm",
              formula = y ~ x,
              color = "blue",
              se = FALSE) +
  geom_smooth(method = "loess",
              formula = y ~ x,
              color = "red",
              linetype = "dashed",
              se = FALSE) +
  labs(title = "BMI and Systolic Blood Pressure",
       subtitle = "Blue: linear fit; Red: LOESS smooth",
       x = "BMI (kg/m²)",
       y = "Systolic blood pressure (mmHg)") +
  theme_minimal()
```

![](nhanes-analysis_files/figure-html/unnamed-chunk-12-1.png)

I observed a weak positive association between BMI and systolic blood
pressure. The LOESS curve becomes steeper at higher BMI values, but
there are fewer records in this range.

## 7. Statistical Analysis

### Unadjusted Linear Regression

I started with a simple linear regression model. I divided BMI by 5 to
estimate the difference in mean systolic blood pressure associated with
a five-unit increase in BMI.

Code

``` r

nhanes_clean$BMI5 <- nhanes_clean$BMI / 5

model1 <- lm(BPSysAve ~ BMI5,
             data = nhanes_clean)

summary(model1)
```


    Call:
    lm(formula = BPSysAve ~ BMI5, data = nhanes_clean)

    Residuals:
        Min      1Q  Median      3Q     Max
    -41.725 -10.791  -1.777   8.697  98.582

    Coefficients:
                Estimate Std. Error t value Pr(>|t|)
    (Intercept)  118.210      1.793  65.925  < 2e-16 ***
    BMI5           1.096      0.299   3.665 0.000253 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 17.1 on 2029 degrees of freedom
    Multiple R-squared:  0.006578,  Adjusted R-squared:  0.006089
    F-statistic: 13.44 on 1 and 2029 DF,  p-value: 0.0002533

### Adjusted Linear Regression

I then adjusted for age, sex, and race/ethnicity using the same
complete-case sample.

Code

``` r

model2 <- lm(BPSysAve ~ BMI5 + Age + Sex + Race1,
             data = nhanes_clean)

summary(model2)
```


    Call:
    lm(formula = BPSysAve ~ BMI5 + Age + Sex + Race1, data = nhanes_clean)

    Residuals:
        Min      1Q  Median      3Q     Max
    -45.543  -9.566  -0.969   8.377  95.220

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)   90.45749    2.68095  33.741  < 2e-16 ***
    BMI5           0.96149    0.28884   3.329 0.000888 ***
    Age            0.47635    0.03532  13.487  < 2e-16 ***
    Sexmale        2.11343    0.72610   2.911 0.003646 **
    Race1Black     5.69898    1.19528   4.768 1.99e-06 ***
    Race1Hispanic  3.04473    1.57779   1.930 0.053779 .
    Race1Mexican  -0.39567    1.60182  -0.247 0.804923
    Race1Other     0.78899    1.43374   0.550 0.582175
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 16.3 on 2023 degrees of freedom
    Multiple R-squared:  0.09926,   Adjusted R-squared:  0.09614
    F-statistic: 31.85 on 7 and 2023 DF,  p-value: < 2.2e-16

### Comparison of the Two Models

Code

``` r

estimate1 <- coef(model1)["BMI5"]
estimate2 <- coef(model2)["BMI5"]

ci1 <- confint(model1)["BMI5", ]
ci2 <- confint(model2)["BMI5", ]

results <- data.frame(
  Model = c("Unadjusted", "Adjusted"),
  Estimate = c(estimate1, estimate2),
  Lower_CI = c(ci1[1], ci2[1]),
  Upper_CI = c(ci1[2], ci2[2])
)

results[, 2:4] <- round(results[, 2:4], 3)

results
```

           Model Estimate Lower_CI Upper_CI
    1 Unadjusted    1.096    0.510    1.682
    2   Adjusted    0.961    0.395    1.528

In the unadjusted model, a five-unit increase in BMI was associated with
1.10 mmHg higher mean systolic blood pressure (95% CI: 0.51–1.68).

After adjustment, the estimate decreased to 0.96 mmHg (95% CI:
0.40–1.53). The association remained positive but was relatively small.
The adjusted model explained about 9.9% of the variation in systolic
blood pressure. These are conventional linear regression confidence
intervals.

### Sensitivity Analysis for Repeated IDs

Since some participants appeared more than once in the teaching dataset,
I also calculated cluster-robust standard errors by participant ID.

Code

``` r

n_id <- length(unique(nhanes_clean$ID))

n_id
```

    [1] 1156

Code

``` r

vcov_id <- sandwich::vcovCL(
  model2,
  cluster = nhanes_clean$ID,
  type = "HC1"
)

se_id <- sqrt(vcov_id["BMI5", "BMI5"])

critical_value <- qt(0.975, df = n_id - 1)

ci_id <- estimate2 + c(-1, 1) * critical_value * se_id

round(ci_id, 2)
```

    [1] -0.06  1.98

The 2,031 records represented 1,156 unique participants. The estimated
association remained the same, but the 95% confidence interval became
wider (-0.06 to 1.98 mmHg) and included zero. This suggests that the
evidence for a positive association was weaker after accounting for
repeated IDs.

## 8. Model Diagnostics

I used diagnostic plots to check the assumptions of my adjusted linear
regression model.

Code

``` r

old_par <- par(mfrow = c(2, 2))

plot(model2, which = c(1, 2, 3, 5))
```

![](nhanes-analysis_files/figure-html/unnamed-chunk-17-1.png)

Code

``` r

par(old_par)
```

The residuals are mostly centered around zero. However, the upper tail
of the Q-Q plot deviates from the reference line, and the Scale-Location
plot suggests increasing residual variance. This indicates that the
normality and constant variance assumptions are not fully satisfied.

### Influential Observations

I used Cook’s distance with a threshold of 4/n to identify potentially
influential records.

Code

``` r

cook <- cooks.distance(model2)

cutoff <- 4 / nrow(nhanes_clean)

sum(cook > cutoff)
```

    [1] 117

Code

``` r

max(cook)
```

    [1] 0.03078103

Code

``` r

top_rows <- order(cook, decreasing = TRUE)[1:5]

influential_records <- nhanes_clean[top_rows, ]

influential_records$Cooks_distance <- cook[top_rows]

influential_records
```

            ID Age    Sex Race1  BMI BPSysAve  BMI5 Cooks_distance
    1228 67957  50   male Black 19.2      221  3.84     0.03078103
    1229 67957  50   male Black 19.2      221  3.84     0.03078103
    996  66873  54 female White 59.2      197 11.84     0.02981015
    997  66873  54 female White 59.2      197 11.84     0.02981015
    704  65475  44 female Black 47.0      209  9.40     0.02929418

There were 117 records above the screening threshold, with a maximum
Cook’s distance of 0.031. Some had unusually high BMI or blood pressure
values. I kept these records because I had no evidence that they were
incorrect.

## 9. Interaction Analysis

I also wanted to see whether the association differed by sex, so I added
a BMI-by-sex interaction term to the adjusted model.

Code

``` r

model3 <- lm(BPSysAve ~ BMI5 * Sex + Age + Race1,
             data = nhanes_clean)

summary(model3)
```


    Call:
    lm(formula = BPSysAve ~ BMI5 * Sex + Age + Race1, data = nhanes_clean)

    Residuals:
        Min      1Q  Median      3Q     Max
    -46.475  -9.365  -1.110   8.627  94.294

    Coefficients:
                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)   88.74374    2.94784  30.105  < 2e-16 ***
    BMI5           1.27406    0.36534   3.487 0.000498 ***
    Sexmale        6.97722    3.55732   1.961 0.049973 *
    Age            0.47494    0.03533  13.444  < 2e-16 ***
    Race1Black     5.53017    1.20110   4.604  4.4e-06 ***
    Race1Hispanic  3.01401    1.57758   1.911 0.056206 .
    Race1Mexican  -0.49039    1.60288  -0.306 0.759677
    Race1Other     0.75346    1.43363   0.526 0.599251
    BMI5:Sexmale  -0.82920    0.59370  -1.397 0.162671
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 16.3 on 2022 degrees of freedom
    Multiple R-squared:  0.1001,    Adjusted R-squared:  0.09656
    F-statistic: 28.12 on 8 and 2022 DF,  p-value: < 2.2e-16

Code

``` r

confint(model3)
```

                          2.5 %     97.5 %
    (Intercept)   82.9626250089 94.5248534
    BMI5           0.5575679521  1.9905462
    Sexmale        0.0008297109 13.9536013
    Age            0.4056561204  0.5442140
    Race1Black     3.1746529153  7.8856964
    Race1Hispanic -0.0798301413  6.1078543
    Race1Mexican  -3.6338545428  2.6530673
    Race1Other    -2.0580826899  3.5650023
    BMI5:Sexmale  -1.9935264185  0.3351352

I compared the two models using an F-test.

Code

``` r

anova(model2, model3)
```

    Analysis of Variance Table

    Model 1: BPSysAve ~ BMI5 + Age + Sex + Race1
    Model 2: BPSysAve ~ BMI5 * Sex + Age + Race1
      Res.Df    RSS Df Sum of Sq      F Pr(>F)
    1   2023 537672
    2   2022 537154  1     518.2 1.9506 0.1627

### BMI Association by Sex

Since female is the reference group, I obtained the male slope by adding
the interaction coefficient to the female slope.

Code

``` r

female_slope <- coef(model3)["BMI5"]

male_slope <- female_slope +
  coef(model3)["BMI5:Sexmale"]

slope_table <- data.frame(
  Sex = c("Female", "Male"),
  Estimate = c(female_slope, male_slope)
)

slope_table$Estimate <- round(slope_table$Estimate, 3)

slope_table
```

         Sex Estimate
    1 Female    1.274
    2   Male    0.445

I also created a scatterplot with separate unadjusted regression lines
for males and females to visually compare their relationships between
BMI and blood pressure.

Code

``` r

ggplot(nhanes_clean,
       aes(x = BMI, y = BPSysAve, color = Sex)) +
  geom_point(alpha = 0.15) +
  geom_smooth(method = "lm",
              formula = y ~ x,
              se = FALSE) +
  labs(title = "BMI and Blood Pressure by Sex",
       subtitle = "Unadjusted regression lines",
       x = "BMI (kg/m²)",
       y = "Systolic blood pressure (mmHg)",
       color = "Sex") +
  theme_minimal()
```

![](nhanes-analysis_files/figure-html/unnamed-chunk-23-1.png)

The adjusted estimates were 1.274 mmHg for females and 0.445 mmHg for
males per five-unit increase in BMI. Although the female estimate was
larger, the interaction was not statistically significant under the
usual linear regression assumptions (p = 0.163). I therefore kept the
model without the interaction as my main model.

## 10. Discussion

I found a small positive association between BMI and systolic blood
pressure after adjustment. However, when I accounted for repeated
participant IDs, the confidence interval included zero. This made me
less confident about the association.

BMI alone explained less than 1% of the variation in blood pressure.
Even after adding age, sex, and race/ethnicity, the R-squared was only
about 0.10. Other factors not included in my model may help explain this
variation.

The LOESS curve also suggests that a single linear slope may not fully
capture the relationship at higher BMI values.

## 11. Limitations

First, NHANES is cross-sectional, so my results describe an association
rather than a causal relationship.

Second, I did not adjust for factors such as diet, smoking, physical
activity, or blood pressure medication. Residual confounding is
possible.

Third, complete-case analysis may introduce selection bias because the
included and excluded groups differed in their demographic
characteristics.

Finally, some participants appeared more than once in the dataset. I
accounted for repeated IDs in my sensitivity analysis, but I did not
account for the original NHANES survey design. The diagnostic plots also
suggested that the normality and constant variance assumptions were not
fully met.

For future work, I would consider additional covariates and use the
original NHANES survey data with appropriate survey methods.

## 12. Conclusion

I found a small positive association between BMI and systolic blood
pressure after adjustment. However, the confidence interval included
zero after accounting for repeated participant IDs. I also found little
evidence that the association differed by sex.

These results should be interpreted as associations within the NHANES
teaching dataset rather than causal effects.

## AI assistance

For this project, I chose to study BMI and blood pressure in NHANES and
compare foodborne and waterborne outbreak sizes. I approved the proposed
analyses and used ChatGPT to review my final project proposal. It helped
me to point out anything in the research questions or analysis plans
that needs correcting. Also help me tidy up the R code and improve the
grammar after I revise the content.

## References

Wu, Xiaoyan, Xue Yang, Ruiqi Shan, et al. 2017. “Potential Mediating
Biomarkers Underlying the Association of Body Mass Index or Waist
Circumference with Blood Pressure: Results from Three Population-Based
Studies.” *Scientific Reports* 7: 5364.
<https://doi.org/10.1038/s41598-017-05677-3>.
