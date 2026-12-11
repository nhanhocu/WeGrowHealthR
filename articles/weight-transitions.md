# Weight-status transitions: incidence, persistence and remission

> **About this vignette.** All data are simulated with
> [`wgh_simulate()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_simulate.md).
> The results show how the methods work and resemble the published
> patterns, but they are not the published findings and are not research
> results. The vignette is precomputed.

Prevalence tells a school how many children are overweight. It does not
say when children enter overweight or obesity, how long they stay, or
how many leave, which a program needs to know to decide when to act.
This vignette follows the weight-status transitions study of the
research program (Ho 2026) \[1\]: sex-specific continuous-time
multistate models on the age scale, with rates that change between age
bands, fitted with and without misclassification between adjacent states
\[2, 3\].

``` r

library(WeGrowHealthR)
wgh_config("dev")
#> WeGrowHealthR run mode: dev
v <- wgh_simulate(30000, seed = 2026)$visits
```

## 1. Weight states and a first look

[`wgh_weight_states()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_weight_states.md)
classifies each visit with the WHO 2007 BMI-for-age cut points: not
overweight (+1 or less), overweight (above +1 to +2) and obesity (above
+2).
[`wgh_msm_data()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_data.md)
removes visits closer than 0.25 years and children with a single visit.

``` r

ws <- wgh_weight_states(v[v$age > 5 & v$age <= 18 & abs(v$baz) <= 5, ])
md <- wgh_msm_data(ws)
table(md$sex, md$weight_state)
#>         
#>          Not overweight Overweight Obesity
#>   Male            11173       5195    4603
#>   Female          14387       3774    1184
```

## 2. Age bands with enough moves

Rates that change with age need enough observed moves of every type in
every band.
[`wgh_msm_age_bands()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age_bands.md)
starts from pre-specified cut points and merges the sparsest band with
its smaller neighbour until every band has at least `min_moves` moves of
each type in both sexes. The rule is fixed in advance and every merge is
logged.

``` r

gate <- wgh_msm_age_bands(md, cuts = c(7, 9, 11, 13, 15), min_moves = 30)
gate$log
#> # A tibble: 3 x 2
#>   cuts             band_min             
#>   <chr>            <chr>                
#> 1 7, 9, 11, 13, 15 39, 40, 34, 23, 20, 8
#> 2 7, 9, 11, 13     39, 40, 34, 23, 28   
#> 3 7, 9, 11         39, 40, 34, 51
gate$cuts
#> [1]  7  9 11
```

## 3. The observed-state model

[`wgh_msm_age()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age.md)
fits a Markov model with age as the time scale, moves between adjacent
states only and rates that are constant within each band. We fit boys
here.

``` r

boys <- md[md$sex == "Male", ]
m0 <- wgh_msm_age(boys, age_cuts = gate$cuts)
m0
#> <wgh_msm_age>: 3 states, observed states, 20971 visits from 6223 children
#> Age cuts: 7, 9, 11; absorbing: none
#> Converged: TRUE; Hessian: TRUE; largest rate 0.21 per year; 33 s
```

[`wgh_weight_rates()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md)
turns the model into the quantities of the study: the one-year
probability of moving up from each state (incidence) and of moving down
(remission), at the start of each age band. Intervals come from draws of
the parameter estimates from their asymptotic normal distribution.

``` r

rt <- wgh_weight_rates(m0, B = 200)
rt[, c("band", "quantity", "est", "lower", "upper")]
#> # A tibble: 16 x 5
#>    band      quantity                     est  lower  upper
#>    <fct>     <fct>                      <dbl>  <dbl>  <dbl>
#>  1 5 to 7 y  Incident overweight       0.0933 0.0803 0.108 
#>  2 5 to 7 y  Incident obesity          0.148  0.125  0.181 
#>  3 5 to 7 y  Remission from overweight 0.129  0.0995 0.159 
#>  4 5 to 7 y  Remission from obesity    0.108  0.0848 0.137 
#>  5 7 to 9 y  Incident overweight       0.0566 0.0459 0.0682
#>  6 7 to 9 y  Incident obesity          0.0881 0.0673 0.110 
#>  7 7 to 9 y  Remission from overweight 0.174  0.152  0.200 
#>  8 7 to 9 y  Remission from obesity    0.155  0.137  0.179 
#>  9 9 to 11 y Incident overweight       0.0702 0.0588 0.0814
#> 10 9 to 11 y Incident obesity          0.0741 0.0574 0.0946
#> # i 6 more rows
```

[`wgh_msm_probs()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md)
gives the probability of each state several years ahead.

``` r

pr <- wgh_msm_probs(m0, t1 = 7, t = c(3, 5), B = 200)
pr[pr$from == "Obesity", ]
#> # A tibble: 6 x 7
#>      t1     t from    to                est  lower upper
#>   <dbl> <dbl> <fct>   <fct>           <dbl>  <dbl> <dbl>
#> 1     7     3 Obesity Not overweight 0.0983 0.0838 0.114
#> 2     7     3 Obesity Overweight     0.268  0.248  0.292
#> 3     7     3 Obesity Obesity        0.633  0.602  0.664
#> 4     7     5 Obesity Not overweight 0.192  0.174  0.214
#> 5     7     5 Obesity Overweight     0.296  0.277  0.319
#> 6     7     5 Obesity Obesity        0.511  0.479  0.543
```

## 4. Separating real change from misclassification

The overweight band is only one standard deviation wide, so small errors
in height or weight move children across it in both directions. A single
recorded change can be noise. Two tools address this.

The first is a check. A Markov model predicts that the share of
intervals ending in the same state falls as intervals lengthen. Under
misclassification the observed share falls much less.
[`wgh_msm_gap_check()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_gap_check.md)
compares the two.

``` r

gc <- wgh_msm_gap_check(m0)
gc[gc$from_state == "Overweight", ]
#> # A tibble: 8 x 7
#>   band       from_state gap_group pairs observed expected difference
#>   <fct>      <fct>      <fct>     <int>    <dbl>    <dbl>      <dbl>
#> 1 5 to 7 y   Overweight about 1 y   712    0.680    0.728    -0.0478
#> 2 5 to 7 y   Overweight about 2 y   160    0.625    0.560     0.0651
#> 3 7 to 9 y   Overweight about 1 y   686    0.697    0.743    -0.0461
#> 4 7 to 9 y   Overweight about 2 y   145    0.634    0.577     0.0579
#> 5 9 to 11 y  Overweight about 1 y   525    0.676    0.756    -0.0798
#> 6 9 to 11 y  Overweight about 2 y   151    0.649    0.599     0.0497
#> 7 11 to 18 y Overweight about 1 y   775    0.697    0.777    -0.0798
#> 8 11 to 18 y Overweight about 2 y   276    0.670    0.614     0.0563
```

The second is a hidden Markov model that allows each visit to be
recorded one state above or below the true state, with the
misclassification probabilities estimated from the data. It is slow, so
we fit it to 1,500 boys.

``` r

set.seed(1)
sub <- boys[boys$id %in% sample(unique(boys$id), 1500), ]
m2 <- wgh_msm_age(sub, age_cuts = gate$cuts, misclassification = TRUE)
m2$diagnostics[, c("children", "converged", "hessian_ok", "seconds")]
#> # A tibble: 1 x 4
#>   children converged hessian_ok seconds
#>      <int> <lgl>     <lgl>        <dbl>
#> 1     1500 TRUE      TRUE          304.
m2$misclassification[m2$misclassification$true == "Overweight", ]
#> # A tibble: 3 x 5
#>   true       observed          est  lower  upper
#>   <fct>      <fct>           <dbl>  <dbl>  <dbl>
#> 1 Overweight Not overweight 0.0921 0.0653 0.129 
#> 2 Overweight Overweight     0.843  0.768  0.898 
#> 3 Overweight Obesity        0.0644 0.0449 0.0916
```

A simpler rule, used in the study and easy to apply to routine records,
is to require the same state at two consecutive visits before counting a
change.
[`wgh_confirm_states()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_confirm_states.md)
resets one-visit changes and drops a final change that cannot be
confirmed.

``` r

cs <- wgh_confirm_states(boys)
attr(cs, "confirmation")
#> # A tibble: 1 x 4
#>   visits_reset final_changes_dropped children visits
#>          <int>                 <int>    <int>  <int>
#> 1          599                   677     5865  19936
```

## 5. Years in each state and the risk of first obesity

[`wgh_msm_years_in_state()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md)
integrates the transition probabilities from a starting age, so it gives
the expected years spent in each state between two ages for a child in a
given state at the first age.

``` r

ys <- wgh_msm_years_in_state(m0, from_age = 6, to_age = 15, B = 100)
ys[ys$start_state == "Obesity", ]
#> # A tibble: 3 x 7
#>   start_state state          from_age to_age years lower upper
#>   <fct>       <fct>             <dbl>  <dbl> <dbl> <dbl> <dbl>
#> 1 Obesity     Not overweight        6     15  1.41  1.29  1.52
#> 2 Obesity     Overweight            6     15  2.18  2.06  2.35
#> 3 Obesity     Obesity               6     15  5.41  5.17  5.59
```

> **A note on
> [`msm::totlos.msm()`](https://chjackson.github.io/msm/reference/totlos.msm.html).**
> `totlos.msm(fit, start, fromt, tot)` assumes that the process starts
> in `start` at time 0, and `fromt` only moves the start of the counting
> window. With age as the time scale, `fromt = 6` therefore does not
> mean “in this state at age 6”. For models with age bands it also
> integrates each band from time 0 with that band’s rates rather than
> carrying the state distribution from one band to the next.
> [`wgh_msm_years_in_state()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md)
> integrates `pmatrix.msm(t = u - 6, t1 = 6)` instead, which answers the
> intended question.

Making obesity absorbing gives the cumulative risk of first obesity.
With `absorbing`, follow-up stops at the first obese visit and children
who are obese at their first visit are left out. Confirmed states keep a
single noisy visit from counting as incident obesity.

``` r

m3c <- wgh_msm_age(cs, age_cuts = gate$cuts, absorbing = 3)
first <- wgh_msm_probs(m3c, t1 = 6, t = 9, B = 200)
first[first$to == "Obesity" & first$from != "Obesity", ]
#> # A tibble: 2 x 7
#>      t1     t from           to         est   lower  upper
#>   <dbl> <dbl> <fct>          <fct>    <dbl>   <dbl>  <dbl>
#> 1     6     9 Not overweight Obesity 0.0101 0.00774 0.0130
#> 2     6     9 Overweight     Obesity 0.169  0.146   0.200
```

## 6. Who moves

Covariate effects can be shared by all upward moves and by all downward
moves (`constraint = "direction"`), which keeps the model small.
Position within the weight band is the BMI z-score centred and scaled
within each state.

``` r

boys$baz_c <- ave(boys$baz, boys$state, FUN = function(z) (z - mean(z)) / sd(z))
boys$haz_std <- (boys$haz - mean(boys$haz)) / sd(boys$haz)
m1 <- wgh_msm_age(boys, age_cuts = gate$cuts, covariates = c("baz_c", "haz_std"))
msm::hazard.msm(m1$fit)[c("baz_c", "haz_std")]
#> $baz_c
#>                          HR         L         U
#> State 1 - State 2 6.3702994 5.5594083 7.2994663
#> State 2 - State 1 0.2628106 0.2384685 0.2896374
#> State 2 - State 3 6.3702994 5.5594083 7.2994663
#> State 3 - State 2 0.2628106 0.2384685 0.2896374
#> 
#> $haz_std
#>                          HR         L        U
#> State 1 - State 2 1.0539250 0.9876996 1.124591
#> State 2 - State 1 0.9607973 0.9102078 1.014199
#> State 2 - State 3 1.0539250 0.9876996 1.124591
#> State 3 - State 2 0.9607973 0.9102078 1.014199
```

## 7. A risk chart for school health staff

[`wgh_landmark_risk()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_landmark_risk.md)
models obesity about 3 years ahead from current age and BMI z-score,
with cross-validation by child, and compares it with a model that uses
the current state only.

``` r

lmk <- wgh_landmark_risk(ws, horizon = 3)
lmk$performance
#> # A tibble: 2 x 9
#>   sex    children events model  auc_cv auc_cv_state_only calibration_intercept calibration_slope
#>   <chr>     <int>  <int> <chr>   <dbl>             <dbl>                 <dbl>             <dbl>
#> 1 Male       2736    604 linear  0.974             0.939              -0.00166             0.981
#> 2 Female     2505    147 linear  0.983             0.959              -0.00466             0.958
#> # i 1 more variable: brier <dbl>
plot(lmk)
```

![Heat map of the predicted risk of obesity three years later by current
age and BMI-for-age z-score, in boys and
girls.](figures/weight-unnamed-chunk-14-1.png)

## 8. The whole study in one call

[`wgh_flow_weight_transitions()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_weight_transitions.md)
runs the full analysis for both sexes: description, the age-band rule,
the observed-state, hidden Markov, confirmed-state and covariate models,
all derived quantities, the checks and the risk chart. Pass individual
APHV (for example a report from
[`wgh_flow_pubertal_spurt()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_pubertal_spurt.md))
through `aphv` to add pubertal phase as a time-varying covariate.

``` r

rep <- wgh_flow_weight_transitions(v, mode = "dev")
rep
#> 
#> -- Incidence, persistence and remission of overweight and obesity (Ho 2026, manuscript under review) --
#> 
#> Tables (14): table1, observed_pairs, crude_rates, band_gate, band_gate_log, model_diagnostics,
#> annual_rates, state_probabilities, years_in_state, first_obesity, hazard_ratios, misclassification,
#> gap_check, risk_chart_performance
#> Figures (5): fig_annual_rates, fig_years_in_state, fig_first_obesity, fig_risk_chart, fig_gap_check
#> Models: M0_Male, M0_Female, M3c_Male, M3c_Female, M1_Male, M1_Female, M2_Male, M2_Female
#> Model status: 20 ok, 0 failed, 1 skipped
#> ok: Age-band rule (final cuts: 7, 9, 11)
#> ok: Multistate model M2_Male (no standard errors; warning: Optimisation has probably not converged
#> to the maximum likelihood - Hessian is not positive definite.)
#> ok: Multistate model M2_Female (no standard errors; warning: Optimisation has probably not
#> converged to the maximum likelihood - Hessian is not positive definite.)
#> skipped: Headline model (hidden Markov model unavailable, observed-state model used)
#> Settings: mode = dev; age_cuts = 7/ 9/11; min_moves = 30; B = 10; headline_model = M0;
#> hmm_children_per_sex = 500
rep$tables$model_diagnostics[, c("model", "sex", "children", "converged", "hessian_ok", "seconds")]
#> # A tibble: 8 x 6
#>   model sex    children converged hessian_ok seconds
#>   <chr> <chr>     <int> <lgl>     <lgl>        <dbl>
#> 1 M0    Male       6223 TRUE      TRUE          34.5
#> 2 M0    Female     5776 TRUE      TRUE          31.5
#> 3 M3c   Male       4489 TRUE      TRUE          13.6
#> 4 M3c   Female     5169 TRUE      TRUE          25.8
#> 5 M1    Male       6223 TRUE      TRUE         104. 
#> 6 M1    Female     5776 TRUE      TRUE         105. 
#> 7 M2    Male        500 TRUE      FALSE        241. 
#> 8 M2    Female      500 TRUE      FALSE        294.
```

In development mode the hidden Markov model is fitted to 500 children
per sex. Here that is too few for four age bands: the Hessian is not
positive definite, so there are no standard errors. The model status
says so, and the flow falls back to the observed-state model for its
headline results. In `"analysis"` mode the hidden Markov model uses
5,000 children per sex, and section 4 shows that 1,500 boys were already
enough.

``` r

plot(rep, "fig_annual_rates")
```

![Annual probabilities of incident overweight, incident obesity and
remission from overweight and obesity by age band, for boys and girls,
from the observed-state and misclassification
models.](figures/weight-unnamed-chunk-16-1.png)

``` r

plot(rep, "fig_years_in_state")
```

![Stacked bars of the expected years in each weight state between 6 and
15 years by sex and weight state at age
6.](figures/weight-unnamed-chunk-17-1.png)

## References

1.  Ho NT. Age-specific incidence, persistence and remission of
    overweight and obesity in urban Vietnamese children aged 5 to 18
    years. Manuscript under review. 2026.
2.  Jackson CH. Multi-state models for panel data: the msm package
    for R. Journal of Statistical Software. 2011;38(8):1-28.
3.  Jackson CH, Sharples LD, Thompson SG, Duffy SW, Couto E. Multistate
    Markov models for disease progression with classification error.
    Journal of the Royal Statistical Society Series D. 2003;52:193-209.
