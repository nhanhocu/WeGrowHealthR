# Check a multistate model against observed persistence by interval length

A Markov model predicts that the share of intervals ending in the same
state falls as intervals lengthen. When single visits are misclassified,
observed persistence is lower than predicted over short intervals and
falls much less with a longer gap. This check compares observed and
expected persistence for intervals of about 1 year and about 2 years, by
age band and starting state (the fit check of the weight-status
transitions study).

## Usage

``` r
wgh_msm_gap_check(object, data = NULL, split = 1.5, max_gap = 2.5)
```

## Arguments

- object:

  A
  [`wgh_msm_age()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age.md)
  model of observed states.

- data:

  Data with `id`, `age` and `state` (default: the model data).

- split:

  Intervals up to `split` years are "about 1 y", longer ones "about 2
  y".

- max_gap:

  Longest interval used.

## Value

A tibble with `band`, `from_state`, `gap_group`, `pairs`, `observed`,
`expected` and `difference`.

## Examples

``` r
# \donttest{
if (requireNamespace("msm", quietly = TRUE)) {
  ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Male", ])
  m0 <- wgh_msm_age(wgh_msm_data(ws), age_cuts = c(9, 12))
  wgh_msm_gap_check(m0)
}
#> # A tibble: 18 × 7
#>    band       from_state     gap_group pairs observed expected difference
#>    <fct>      <fct>          <fct>     <int>    <dbl>    <dbl>      <dbl>
#>  1 5 to 9 y   Not overweight about 1 y   448    0.938    0.950   -0.0129 
#>  2 5 to 9 y   Not overweight about 2 y    99    0.960    0.912    0.0473 
#>  3 9 to 12 y  Not overweight about 1 y   214    0.953    0.957   -0.00419
#>  4 9 to 12 y  Not overweight about 2 y    60    0.917    0.914    0.00251
#>  5 12 to 19 y Not overweight about 1 y   230    0.943    0.946   -0.00253
#>  6 12 to 19 y Not overweight about 2 y    62    0.919    0.902    0.0169 
#>  7 5 to 9 y   Overweight     about 1 y   170    0.765    0.794   -0.0289 
#>  8 5 to 9 y   Overweight     about 2 y    62    0.726    0.635    0.0908 
#>  9 9 to 12 y  Overweight     about 1 y   112    0.696    0.761   -0.0642 
#> 10 9 to 12 y  Overweight     about 2 y    34    0.647    0.612    0.0351 
#> 11 12 to 19 y Overweight     about 1 y    89    0.674    0.781   -0.106  
#> 12 12 to 19 y Overweight     about 2 y    31    0.677    0.638    0.0391 
#> 13 5 to 9 y   Obesity        about 1 y   168    0.851    0.861   -0.00937
#> 14 5 to 9 y   Obesity        about 2 y    38    0.816    0.756    0.0600 
#> 15 9 to 12 y  Obesity        about 1 y   100    0.8      0.862   -0.0616 
#> 16 9 to 12 y  Obesity        about 2 y    31    0.774    0.747    0.0275 
#> 17 12 to 19 y Obesity        about 1 y    68    0.824    0.845   -0.0219 
#> 18 12 to 19 y Obesity        about 2 y    33    0.758    0.726    0.0317 
# }
```
