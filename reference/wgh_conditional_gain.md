# Conditional SDS gain

The change that matters is the difference between where a child is and
where a child with the same starting point is expected to be, scaled by
how much that expectation varies: \$\$(z_2 - r z_1) / \sqrt{1 -
r^2}.\$\$ The result is itself a z-score. In a healthy population it has
mean 0 and SD 1 whatever the starting point, so a value below -1.645
means slower growth than 95% of children who started in the same place.
Unlike the simple change \\z_2 - z_1\\, it is not correlated with the
starting value, so it is free of regression to the mean (Cole 1995).

## Usage

``` r
wgh_conditional_gain(z1, z2, r)
```

## Arguments

- z1, z2:

  Z-scores at the first and second visit (on a scale with mean 0 and SD
  1 in the monitored population, see
  [`wgh_cohort_z()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cohort_z_model.md)).

- r:

  Correlation between the two z-scores (from
  [`wgh_r_between()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_age_correlation.md)).

## Value

A numeric vector.

## References

Cole TJ (1995) <doi:10.1136/adc.73.1.8>.

## Examples

``` r
# A child who falls from +2 to +1.6 and one who falls from 0 to -0.4
wgh_conditional_gain(c(2, 0), c(1.6, -0.4), r = 0.9)
#> [1] -0.4588315 -0.9176629
```
