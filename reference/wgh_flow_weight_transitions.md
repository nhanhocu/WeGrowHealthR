# Flow: incidence, persistence and remission of overweight and obesity (Ho 2026, manuscript under review)

Reproduces the structure of the weight-status transitions study: three
WHO 2007 BMI-for-age states (not overweight, overweight, obesity),
sex-specific continuous-time multistate models on the age scale with
rates that change between age bands, with and without misclassification
between adjacent states, and the quantities a school health program
needs:

## Usage

``` r
wgh_flow_weight_transitions(
  x = NULL,
  mode = NULL,
  age_cuts = c(7, 9, 11, 13, 15),
  min_moves = 30,
  misclassification = TRUE,
  covariates = TRUE,
  aphv = NULL,
  horizon = 3
)
```

## Arguments

- x:

  Growth data with `id`, `sex`, `age` and `baz` (or `bmi`), and
  optionally `site`, `year` and `haz`. When `NULL`, a simulated
  `wgh_like` cohort is generated.

- mode:

  Run mode (see
  [`wgh_config()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_config.md)).
  `NULL` keeps the current mode.

- age_cuts:

  Pre-specified cut points of the age bands.

- min_moves:

  Moves of each type needed per band and sex.

- misclassification:

  Fit the hidden Markov model.

- covariates:

  Fit the covariate model.

- aphv:

  Optional individual ages at peak height velocity: a data frame with
  `id` and `aphv`, or a report from
  [`wgh_flow_pubertal_spurt()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_pubertal_spurt.md).

- horizon:

  Years ahead for the risk chart.

## Value

A
[wgh_report](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_report.md).

## Details

- cohort description (`table1`), observed state pairs and crude rates,

- the age-band rule
  ([`wgh_msm_age_bands()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age_bands.md))
  and its log,

- annual incidence and remission by age band from the observed-state
  model and the hidden Markov model
  ([`wgh_weight_rates()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md)),

- probabilities of each state 3 and 5 years after ages 7, 10 and 13
  ([`wgh_msm_probs()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md))
  and expected years in each state from 6 to 15 years
  ([`wgh_msm_years_in_state()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md))
  from the headline model,

- the cumulative risk of first obesity from confirmed states with
  obesity absorbing
  ([`wgh_confirm_states()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_confirm_states.md)),

- hazard ratios for moving up and down, shared within each direction,
  for site, height-for-age, position within the weight band and calendar
  year,

- the estimated misclassification matrix and the fit check by interval
  length
  ([`wgh_msm_gap_check()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_gap_check.md)),

- a landmark risk chart for obesity about 3 years ahead
  ([`wgh_landmark_risk()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_landmark_risk.md)),

- optionally, the effect of pubertal phase (time from each child's own
  APHV) on moving up and down within the same age bands.

The hidden Markov model is the slowest step. It is fitted to at most
`subsample` children per sex (see
[`wgh_config()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_config.md)),
which is 500 per sex in `"dev"` mode. The headline model is the hidden
Markov model when it converged with standard errors, otherwise the
observed-state model. A hidden Markov model without standard errors is
not summarised in the tables and figures, and the model status says why.

## Examples

``` r
# \donttest{
# Two thousand simulated children and no hidden Markov model keep the
# example to about a minute
v <- wgh_simulate(2000, seed = 4)$visits
rep <- wgh_flow_weight_transitions(v, mode = "dev", misclassification = FALSE,
                                   covariates = FALSE, min_moves = 10)
rep
#> 
#> ── Incidence, persistence and remission of overweight and obesity (Ho 2026, manuscript under review) ──
#> 
#> Tables (11): table1, observed_pairs, crude_rates, band_gate, band_gate_log,
#> model_diagnostics, annual_rates, state_probabilities, years_in_state,
#> first_obesity, gap_check
#> Figures (4): fig_annual_rates, fig_years_in_state, fig_first_obesity,
#> fig_gap_check
#> Models: M0_Male, M0_Female, M3c_Male, M3c_Female
#> Model status: 15 ok, 1 failed, 2 skipped
#> ok: Age-band rule (final cuts: none)
#> ok: Multistate model M3c_Female (warning: State vector doesn't contain
#> observations of 3)
#> skipped: Landmark model, Male (fewer than 200 children or 30 events)
#> skipped: Landmark model, Female (fewer than 200 children or 30 events)
#> failed: Landmark risk chart (Too few children with a visit 3 years later to fit
#> the risk chart.)
#> Settings: mode = dev; age_cuts = none; min_moves = 10; B = 10; headline_model =
#> M0; hmm_children_per_sex = 500
rep$tables$annual_rates
#> # A tibble: 8 × 9
#>   model sex    band      age_start quantity      from_state    est  lower  upper
#>   <chr> <chr>  <fct>         <dbl> <fct>         <fct>       <dbl>  <dbl>  <dbl>
#> 1 M0    Male   5 to 18 y         5 Incident ove… Not overw… 0.0622 0.0477 0.0797
#> 2 M0    Male   5 to 18 y         5 Incident obe… Overweight 0.112  0.0995 0.134 
#> 3 M0    Male   5 to 18 y         5 Remission fr… Overweight 0.182  0.150  0.205 
#> 4 M0    Male   5 to 18 y         5 Remission fr… Obesity    0.160  0.137  0.236 
#> 5 M0    Female 5 to 18 y         5 Incident ove… Not overw… 0.0395 0.0317 0.0582
#> 6 M0    Female 5 to 18 y         5 Incident obe… Overweight 0.0490 0.0453 0.0816
#> 7 M0    Female 5 to 18 y         5 Remission fr… Overweight 0.233  0.219  0.273 
#> 8 M0    Female 5 to 18 y         5 Remission fr… Obesity    0.259  0.179  0.407 
plot(rep, "fig_annual_rates")
#> Warning: No shared levels found between `names(values)` of the manual scale and the
#> data's linetype values.

# }
```
