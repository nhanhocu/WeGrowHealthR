# Cohort z-scores: standardise a reference z-score against your own cohort

The monitoring formulas of
[`wgh_conditional_gain()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_conditional_gain.md)
and
[`wgh_thrive_lines()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_thrive_lines.md)
assume z-scores with mean 0 and SD 1 at every age in the population
being monitored. A cohort that differs from the WHO reference does not
meet this, and its children then regress toward the cohort's own mean
rather than toward zero. `wgh_cohort_z_model()` smooths the mean and SD
of a reference z-score over age within each sex (natural splines). The
SD comes from the mean absolute residual times \\\sqrt{\pi/2}\\, which
equals the SD for normal values. `wgh_cohort_z()` adds the standardised
value (the cohort z-score, `cz`). Because `cz` is a transformation of
the reference z-score, it can always be converted back to centimetres
(Book 1 Chapter 6).

## Usage

``` r
wgh_cohort_z_model(x, var = "haz", df = 4)

wgh_cohort_z(x, model = NULL, var = NULL, name = "cz")
```

## Arguments

- x:

  Growth data with `id` (or `pid`), `sex`, `age` and the z-score in
  `var`.

- var:

  Reference z-score to standardise (default `"haz"`).

- df:

  Degrees of freedom of the natural splines for the mean and SD.

- model:

  A `wgh_cz_model`. When `NULL`, it is fitted to `x`.

- name:

  Name of the new column.

## Value

`wgh_cohort_z_model()`: an object of class `wgh_cz_model`.
`wgh_cohort_z()`: `x` with the new column and the model in attribute
`"cz_model"`.

## Next steps

Estimate how cohort z-scores at two ages correlate with
[`wgh_age_correlation()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_age_correlation.md),
then judge each child's change with
[`wgh_monitor()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_monitor.md)
or
[`wgh_thrive_lines()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_thrive_lines.md).

## References

Cole TJ (1995) <doi:10.1136/adc.73.1.8>.

## See also

[`wgh_age_correlation()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_age_correlation.md),
[`wgh_monitor()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_monitor.md)

## Examples

``` r
czm <- wgh_cohort_z_model(growdat)
czm
#> <wgh_cz_model>: cohort standardisation of haz (spline df 4)
#> Male: 4625 visits, ages 1.5 to 18.5; mean 0.07, 0.03, 0.6, -0.76; SD 1.57,
#> 0.82, 0.78, 0.44
#> Female: 4038 visits, ages 1.5 to 18.5; mean -0.02, 0.58, 0.27, -0.6; SD 1.47,
#> 0.67, 0.66, 0.84
g <- wgh_cohort_z(growdat, czm)
c(mean = mean(g$cz), sd = sd(g$cz))
#>         mean           sd 
#> 0.0002439582 1.0145969512 
```
