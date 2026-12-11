# Adaptive growth chart for one child

Generalises the conditional SDS gain to any number of earlier
measurements at exact ages. For each target age the expected z-score is
a weighted sum of the child's earlier z-scores, with weights from the
correlation model, and the conditional SD shrinks as more history is
used. The result is the child's personal reference band, which can be
drawn on a growth chart (van Buuren 2023, Book 1 Chapter 6 and Book 2
Chapter 7).

## Usage

``` r
wgh_adaptive_chart(
  history,
  target_ages,
  r_model,
  cz_model = NULL,
  taus = c(0.05, 0.25, 0.5, 0.75, 0.95),
  var = "haz",
  lag = 0,
  max_visits = Inf,
  indicator = "hfa",
  reference = "who"
)
```

## Arguments

- history:

  One child's visits with `age`, `sex` and the z-score: `cz` when
  `cz_model` is given (see
  [`wgh_cohort_z()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cohort_z_model.md)),
  otherwise `var`.

- target_ages:

  Ages at which to predict.

- r_model:

  A
  [`wgh_age_correlation()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_age_correlation.md)
  model.

- cz_model:

  A
  [`wgh_cohort_z_model()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cohort_z_model.md)
  or `NULL`.

- taus:

  Quantiles of the band.

- var:

  Reference z-score used when `cz_model` is `NULL`.

- lag:

  Only visits at least `lag` years before a target age are used.

- max_visits:

  Use at most this many of the most recent visits.

- indicator, reference:

  Passed to
  [`wgh_reference()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_reference.md).

## Value

A tibble with `age`, `tau`, `z` (scale of the history), `reference_z`,
`value`, `n_history` and `conditional_sd`.

## References

van Buuren S (2023) <doi:10.1080/03014460.2023.2190619>.

## See also

[`wgh_thrive_lines()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_thrive_lines.md),
[`wgh_curve_match()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_curve_match.md)

## Examples

``` r
g <- wgh_cohort_z(growdat)
rm <- wgh_age_correlation(g)
kid <- g[g$pid == g$pid[which.max(table(g$pid)[g$pid])], ]
ac <- wgh_adaptive_chart(kid[kid$age < 9, ], target_ages = 9:11, r_model = rm,
                         cz_model = attr(g, "cz_model"))
ac[ac$tau == 0.5, ]
#> # A tibble: 3 × 7
#>     age   tau     z reference_z value n_history conditional_sd
#>   <int> <dbl> <dbl>       <dbl> <dbl>     <int>          <dbl>
#> 1     9   0.5  2.50        2.09  145.         6          0.229
#> 2    10   0.5  2.33        2.12  151.         6          0.406
#> 3    11   0.5  2.15        2.15  158.         6          0.531
```
