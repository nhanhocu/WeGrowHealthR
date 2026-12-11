# Monitor growth between consecutive visits

Pairs each visit with the child's next visit and judges the change in
three ways: the simple change in cohort z-score, a centile-crossing rule
(a fall of more than `crossing` z-score units, two centile spaces of the
nine-centile chart by default) and the conditional SDS gain with its
flags. The cohort standardisation and the correlation model are fitted
to `x` unless supplied (Book 1 Chapter 6).

## Usage

``` r
wgh_monitor(
  x,
  var = "haz",
  cz_model = NULL,
  r_model = NULL,
  min_interval = 0.5,
  max_interval = 1.5,
  p = 0.05,
  crossing = 2 * 0.67
)
```

## Arguments

- x:

  Growth data with `id`, `sex`, `age` and `var`.

- var:

  Reference z-score (default `"haz"`).

- cz_model:

  A
  [`wgh_cohort_z_model()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cohort_z_model.md)
  or `NULL` to fit one. Use `cz_model = FALSE` to work on `var` directly
  (only when the population matches the reference).

- r_model:

  A
  [`wgh_age_correlation()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_age_correlation.md)
  model or `NULL` to fit one.

- min_interval, max_interval:

  Allowed interval between visits (years).

- p:

  Tail probability of the flags.

- crossing:

  Fall in z-score units that the crossing rule flags.

## Value

A tibble with one row per visit pair: `id`, `sex`, `age`, `age_next`,
`interval`, `cz`, `cz_next`, `r`, `change`, `conditional_gain`,
`flag_slow`, `flag_fast` and `flag_crossing`. Attribute `"calibration"`
gives the mean and SD of the gain, the correlation of each change score
with the start, and the flag rates. Attributes `"cz_model"` and
`"r_model"` hold the models.

## See also

[`wgh_thrive_lines()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_thrive_lines.md),
[`wgh_flag_rates()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flag_rates.md),
[`wgh_rtm()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_rtm.md)

## Examples

``` r
m <- wgh_monitor(growdat)
attr(m, "calibration")
#> # A tibble: 1 × 8
#>   pairs mean_gain sd_gain cor_start_change cor_start_gain pct_flag_slow
#>   <int>     <dbl>   <dbl>            <dbl>          <dbl>         <dbl>
#> 1  4017     0.169    1.07           -0.151        -0.0210          3.91
#> # ℹ 2 more variables: pct_flag_fast <dbl>, pct_flag_crossing <dbl>
table(crossing = m$flag_crossing, conditional = m$flag_slow)
#>         conditional
#> crossing FALSE TRUE
#>    FALSE  3860  157
```
