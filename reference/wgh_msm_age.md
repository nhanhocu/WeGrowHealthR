# Multistate model on the age scale with age-varying rates

Fits a continuous-time Markov model to panel observations of ordered
states with age as the time scale (`msm`). Moves are allowed between
adjacent states. Transition rates are piecewise constant between the
`age_cuts`, so incidence and remission can change with age. Options give
the three models of the weight-status transitions study:

## Usage

``` r
wgh_msm_age(
  data,
  age_cuts = NULL,
  misclassification = FALSE,
  absorbing = NULL,
  covariates = NULL,
  constraint = c("direction", "none"),
  misclass = 0.03,
  labels = NULL,
  maxit = 20000
)
```

## Arguments

- data:

  Data with `id`, `age` and integer `state` (from
  [`wgh_weight_states()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_weight_states.md),
  optionally
  [`wgh_confirm_states()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_confirm_states.md)
  and
  [`wgh_msm_data()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_data.md)).

- age_cuts:

  Cut points of the age bands (see
  [`wgh_msm_age_bands()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age_bands.md)).
  Cut points outside the observed ages are dropped.

- misclassification:

  Fit the hidden Markov version.

- absorbing:

  States that cannot be left.

- covariates:

  Covariate names.

- constraint:

  `"direction"` or `"none"`.

- misclass:

  Starting misclassification probability.

- labels:

  State labels (taken from a `weight_state` factor when present).

- maxit:

  Iteration limit of the optimiser.

## Value

An object of class `wgh_msm_age` (also `wgh_msm`) with the `msm` fit,
the model data, `diagnostics` and, for the hidden Markov model, the
estimated `misclassification` matrix.

## Details

- observed states (the default),

- a hidden Markov model in which each visit can be recorded one state
  above or below the true state (`misclassification = TRUE`), with the
  misclassification probabilities and the initial state distribution
  estimated (Jackson et al. 2003),

- an absorbing state (`absorbing = 3`) for the cumulative risk of first
  obesity. Follow-up then stops at the first visit in that state, and
  children who are in it at their first visit are left out, because they
  are not at risk of a first entry.

Covariate effects can be shared by all upward moves and by all downward
moves (`constraint = "direction"`). Covariates are not centred, so the
baseline rates refer to covariate values of zero (reference levels for
factors). The objective is scaled by its value at the starting values,
and convergence, the Hessian and the largest rate are recorded.

## References

Jackson CH (2011) <doi:10.18637/jss.v038.i08>.

## See also

[`wgh_weight_rates()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md),
[`wgh_msm_probs()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md),
[`wgh_msm_years_in_state()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md),
[`wgh_msm_gap_check()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_gap_check.md)

## Examples

``` r
# \donttest{
if (requireNamespace("msm", quietly = TRUE)) {
  ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Male", ])
  md <- wgh_msm_data(ws)
  m0 <- wgh_msm_age(md, age_cuts = c(9, 12))
  m0
  wgh_weight_rates(m0, B = 50)
}
#> # A tibble: 12 × 7
#>    band       age_start quantity                 from_state    est  lower  upper
#>    <fct>          <dbl> <fct>                    <fct>       <dbl>  <dbl>  <dbl>
#>  1 5 to 9 y           5 Incident overweight      Not overw… 0.0507 0.0356 0.0764
#>  2 5 to 9 y           5 Incident obesity         Overweight 0.0494 0.0311 0.0874
#>  3 5 to 9 y           5 Remission from overweig… Overweight 0.153  0.120  0.188 
#>  4 5 to 9 y           5 Remission from obesity   Obesity    0.138  0.0883 0.187 
#>  5 9 to 12 y          9 Incident overweight      Not overw… 0.0416 0.0272 0.0659
#>  6 9 to 12 y          9 Incident obesity         Overweight 0.125  0.0899 0.178 
#>  7 9 to 12 y          9 Remission from overweig… Overweight 0.114  0.0766 0.160 
#>  8 9 to 12 y          9 Remission from obesity   Obesity    0.138  0.101  0.200 
#>  9 12 to 19 y        12 Incident overweight      Not overw… 0.0547 0.0394 0.0830
#> 10 12 to 19 y        12 Incident obesity         Overweight 0.0610 0.0391 0.0891
#> 11 12 to 19 y        12 Remission from overweig… Overweight 0.156  0.119  0.213 
#> 12 12 to 19 y        12 Remission from obesity   Obesity    0.156  0.112  0.212 
# }
```
