# False alarms of two monitoring rules in healthy children

Simulates pairs of z-scores for children who are all growing normally,
with correlation `r` between the two true values and optional
measurement error, and reports how often a centile-crossing rule and a
conditional-gain rule flag them, by starting group. Every flag is a
false alarm. The conditional rule flags the share `p` in every group,
while the crossing rule misses short children and over-flags tall ones
(Book 1 Chapter 6).

## Usage

``` r
wgh_flag_rates(
  r = c(0.9, 0.8, 0.6),
  n = 1e+05,
  p = 0.05,
  crossing = 2 * 0.67,
  error_sd = 0,
  seed = 2026
)
```

## Arguments

- r:

  Correlations between the two true z-scores.

- n:

  Children simulated for each value of `r`.

- p:

  Tail probability of the conditional rule.

- crossing:

  Fall (z-score units) that the crossing rule flags.

- error_sd:

  SD of measurement error added to both z-scores. The conditional rule
  then uses the correlation of the measured values.

- seed:

  Random seed (the caller's random state is restored).

## Value

A tibble of flag rates (percent) by `r` and starting group.

## Examples

``` r
wgh_flag_rates(r = c(0.9, 0.6), n = 20000)
#> # A tibble: 8 × 5
#>       r error_sd start    crossing_rule_pct conditional_rule_pct
#>   <dbl>    <dbl> <fct>                <dbl>                <dbl>
#> 1   0.9        0 below -1            0                      5.06
#> 2   0.9        0 -1 to 0             0.0881                 5.40
#> 3   0.9        0 0 to 1              0.190                  4.87
#> 4   0.9        0 above 1             0.464                  4.55
#> 5   0.6        0 below -1            0.896                  4.98
#> 6   0.6        0 -1 to 0             2.58                   4.16
#> 7   0.6        0 0 to 1              7.77                   4.98
#> 8   0.6        0 above 1            19.1                    4.78
```
