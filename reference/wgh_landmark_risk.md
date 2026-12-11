# Landmark risk chart: risk of a state some years ahead

For each child, takes the earliest visit in `age_range` that has a
follow-up visit `horizon` years later (within `tol`) and models the
outcome at follow-up (z-score above `cut`) by logistic regression on
natural splines of current age (3 df) and current z-score (4 df), their
interaction and the interval length (van Houwelingen 2007). If that
model does not converge (complete separation, which happens when the
current z-score almost determines the outcome), an additive model and
then a linear model are used, and `performance$model` says which.
Performance comes from cross-validation by child (AUC, calibration
intercept and slope, Brier score) and is compared with a model on the
current state only. The fitted risk over a grid of age and z-score is a
chart that school health staff can read directly.

## Usage

``` r
wgh_landmark_risk(
  x,
  var = "baz",
  cut = 2,
  state_cuts = c(1, 2),
  horizon = 3,
  tol = 0.5,
  age_range = c(6, 14),
  folds = 5,
  z_grid = seq(-2, 3.5, by = 0.05),
  seed = 2026
)

# S3 method for class 'wgh_landmark'
plot(x, ...)
```

## Arguments

- x:

  Growth data with `id`, `sex`, `age` and `var`.

- var:

  Z-score variable.

- cut:

  Outcome: `var` above `cut` at follow-up.

- state_cuts:

  Cut points of the current state used by the state-only comparison
  model.

- horizon, tol:

  Follow-up interval (years) and accepted tolerance.

- age_range:

  Ages of the baseline visit.

- folds:

  Number of cross-validation folds.

- z_grid:

  Z-score values of the chart.

- seed:

  Random seed for the folds.

- ...:

  Ignored.

## Value

An object of class `wgh_landmark`: `performance`, `grid` and the fitted
`models` by sex.

## References

van Houwelingen HC (2007) <doi:10.1111/j.1467-9469.2006.00529.x>.

## Examples

``` r
lm3 <- wgh_landmark_risk(growdat, horizon = 3)
lm3$performance
#> # A tibble: 1 × 9
#>   sex   children events model  auc_cv auc_cv_state_only calibration_intercept
#>   <chr>    <int>  <int> <chr>   <dbl>             <dbl>                 <dbl>
#> 1 Male       407     85 linear  0.972             0.922              -0.00332
#> # ℹ 2 more variables: calibration_slope <dbl>, brier <dbl>
plot(lm3)
```
