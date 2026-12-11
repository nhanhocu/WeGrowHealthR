# Transition probabilities, rates and years in state from an age-scale model

Summaries of a
[`wgh_msm_age()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age.md)
model with intervals from `B` draws of the parameter estimates from
their asymptotic normal distribution, the method that `msm` uses for
[`msm::pmatrix.msm()`](https://chjackson.github.io/msm/reference/pmatrix.msm.html)
intervals, extended here to sums of probabilities and to time spent in
each state:

## Usage

``` r
wgh_msm_probs(object, t1, t = 1, B = NULL, level = 0.95, seed = 2026)

wgh_weight_rates(object, B = NULL, level = 0.95, seed = 2026)

wgh_msm_years_in_state(
  object,
  from_age,
  to_age,
  B = NULL,
  level = 0.95,
  seed = 2026,
  step = 0.05
)
```

## Arguments

- object:

  A
  [`wgh_msm_age()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age.md)
  model.

- t1:

  Starting ages.

- t:

  Horizons (years).

- B:

  Number of draws for the intervals (default from the run mode, see
  [`wgh_config()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_config.md)).
  `B = 0` gives point estimates only.

- level:

  Interval level.

- seed:

  Random seed for the draws (the caller's state is restored).

- from_age, to_age:

  Window for the years in each state.

- step:

  Integration step (years).

## Value

Tibbles with `est`, `lower` and `upper`.

## Details

- `wgh_msm_probs()`: probability of each state `t` years after age `t1`,
  given the state at `t1`.

- `wgh_weight_rates()`: one-year probabilities of moving up from each
  state (incidence) and of moving down (remission) at the start of every
  age band.

- `wgh_msm_years_in_state()`: expected years spent in each state between
  two ages, by state at the first age.

## Examples

``` r
# \donttest{
if (requireNamespace("msm", quietly = TRUE)) {
  ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Female", ])
  m0 <- wgh_msm_age(wgh_msm_data(ws), age_cuts = 10)
  wgh_msm_probs(m0, t1 = 7, t = 3, B = 50)
  wgh_msm_years_in_state(m0, from_age = 6, to_age = 12, B = 50)
}
#> # A tibble: 9 × 7
#>   start_state    state          from_age to_age  years  lower  upper
#>   <fct>          <fct>             <dbl>  <dbl>  <dbl>  <dbl>  <dbl>
#> 1 Not overweight Not overweight        6     12 5.42   5.27   5.56  
#> 2 Overweight     Not overweight        6     12 2.85   2.53   3.37  
#> 3 Obesity        Not overweight        6     12 1.58   1.21   2.16  
#> 4 Not overweight Overweight            6     12 0.530  0.407  0.673 
#> 5 Overweight     Overweight            6     12 2.75   2.37   3.04  
#> 6 Obesity        Overweight            6     12 2.04   1.75   2.39  
#> 7 Not overweight Obesity               6     12 0.0537 0.0326 0.0821
#> 8 Overweight     Obesity               6     12 0.400  0.246  0.599 
#> 9 Obesity        Obesity               6     12 2.38   1.76   2.98  
# }
```
