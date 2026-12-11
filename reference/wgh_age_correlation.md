# Correlation between z-scores at two ages

Every monitoring tool needs the correlation between a child's z-scores
at two ages. It is highest for close measurements, falls as the interval
grows and dips around puberty. `wgh_age_correlation()` takes every pair
of visits from the same child (not only consecutive ones), computes the
correlation in cells of interval and mean age, and smooths the
Fisher-transformed correlations with a weighted regression on
\\\log(\textrm{interval})\\ and a quadratic in mean age (Book 1 Chapter
6, after Cole's model used by van Buuren 2023). `wgh_r_between()`
returns the fitted correlation for any pair of ages.

## Usage

``` r
wgh_age_correlation(
  x,
  var = NULL,
  interval_breaks = c(0.5, 1.5, 2.5, 3.5, 5, 8, 14),
  age_breaks = NULL,
  min_n = 50,
  min_interval = 0.5
)

wgh_r_between(model, age1, age2)
```

## Arguments

- x:

  Growth data with `id`, `age` and `var`, usually the output of
  [`wgh_cohort_z()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cohort_z_model.md).

- var:

  Z-score variable (default `"cz"`, falling back to `"haz"` when there
  is no `cz` column).

- interval_breaks, age_breaks:

  Cell boundaries in years. By default the mean-age cells are 1.5 years
  wide over the observed age range.

- min_n:

  Smallest number of pairs for a cell to enter the fit.

- min_interval:

  Pairs closer than this (years) are not used.

- model:

  A `wgh_r_model`.

- age1, age2:

  Ages (recycled to a common length).

## Value

An object of class `wgh_r_model` with the fit and the observed cells
(`$cells`).

## References

van Buuren S (2023) <doi:10.1080/03014460.2023.2190619>.

## See also

[`wgh_conditional_gain()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_conditional_gain.md),
[`wgh_thrive_lines()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_thrive_lines.md),
[`wgh_adaptive_chart()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_adaptive_chart.md)

## Examples

``` r
g <- wgh_cohort_z(growdat)
rm <- wgh_age_correlation(g)
rm
#> <wgh_r_model>: correlation of cz between ages, 48 cells from 11741 visit pairs
#> r one year apart at age 6, 9, 12, 15: 0.97, 0.94, 0.94, 0.95
# One and six years apart in mid-childhood, and across puberty
round(wgh_r_between(rm, c(6, 6, 12), c(7, 12, 13)), 3)
#> [1] 0.967 0.669 0.936
```
