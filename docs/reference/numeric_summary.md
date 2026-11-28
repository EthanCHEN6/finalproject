# Summarize a numeric variable

Summarize a numeric variable

## Usage

``` r
numeric_summary(x)
```

## Arguments

- x:

  A numeric vector.

## Value

A data frame of descriptive statistics.

## Examples

``` r
numeric_summary(c(1, 2, 3, 4, NA))
#>   n missing mean       sd median IQR min max
#> 1 4       1  2.5 1.290994    2.5 1.5   1   4
```
