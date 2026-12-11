# Reproducing the research program with flows

> **About this vignette.** All data are simulated with
> [`wgh_simulate()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_simulate.md).
> The flows run in development mode (`wgh_config("dev")`): SITAR models
> use at most 1,000 children each, bootstraps use 10 replicates and
> cross-validation 3 folds. The results show what each flow produces.
> They resemble the published patterns but are not the published
> findings, and they are not research results.

WeGrowHealthR reproduces the analyses of a research program on the
growth of urban schoolchildren. Each study has a **flow**: one function
that runs the analysis from visits to tables and figures and returns a
`wgh_report`. Called with your data, a flow runs the same analysis on
them. Called without data, it simulates a cohort that resembles the
published one.

This vignette first explains how flows work, then runs every one of the
15 flows on the same simulated cohort, showing for each the report, one
of its tables and one of its figures, and what to look at. It ends with
chaining, pipelines, your own data, corrected methods and citation.

## The studies and their flows

| Ref | Study | Flow | Reuses |
|:---|:---|:---|:---|
| \[1\] | Ho et al. 2026, Sci Rep 16:7515 | [`wgh_flow_secular_trends()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_secular_trends.md) |  |
| \[2\] | Ho et al. 2027, J Prev Med Public Health, in press | [`wgh_flow_malnutrition_trends()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_malnutrition_trends.md) |  |
| \[3\] | Ho et al. 2026, medRxiv 2026.07.26.26358003 | [`wgh_flow_index_trajectory()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_index_trajectory.md) |  |
| \[4\] | Ho et al. 2026, Front Endocrinol 17:1965300 | [`wgh_flow_pubertal_spurt()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_pubertal_spurt.md) |  |
| \[5\] | Ho 2026, manuscript under review, late-adolescent height prediction | [`wgh_flow_height_prediction()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_height_prediction.md) | pubertal spurt report |
| \[6\] | Ho 2026, Sci Rep, in press | [`wgh_flow_distributional_height()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_distributional_height.md) |  |
| \[7\] | Ho 2026, medRxiv 2026.09.04.26362313 | [`wgh_flow_velocity_distribution()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_velocity_distribution.md) | pubertal spurt report |
| \[8\] | Ho 2026, medRxiv 2026.09.09.26362696 | [`wgh_flow_spurt_duration()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_spurt_duration.md) | pubertal spurt report |
| \[9\] | Ho 2026, medRxiv 2026.09.05.26362315 | [`wgh_flow_growth_phenotypes()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_growth_phenotypes.md) | pubertal spurt report |
| \[10\] | Ho 2026, medRxiv 2026.09.23.26363771 | [`wgh_flow_conditional_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_conditional_references.md) |  |
| \[11\] | Ho 2026, manuscript under review, canalization | [`wgh_flow_canalization()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_canalization.md) |  |
| \[12\] | Ho 2026, manuscript under review, growth inequality | [`wgh_flow_growth_inequality()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_growth_inequality.md) |  |
| \[13\] | Ho 2026, manuscript in preparation, growth phenotypes and later health | [`wgh_flow_phenotype_outcomes()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_phenotype_outcomes.md) | growth phenotype report |
| \[14\] | Ho 2026, manuscript under review, explainable growth prediction | [`wgh_flow_explain_prediction()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_explain_prediction.md) |  |
| \[15\] | Ho 2026, manuscript under review, weight-status transitions | [`wgh_flow_weight_transitions()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_weight_transitions.md) |  |

The full references are listed at the end.
[`wgh_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_references.md)
returns them with their DOIs.

## How a flow works

Every flow takes the data as `x` and a run `mode`, and returns a report:

- `rep$tables`: named tables, the tables of the study,
- `rep$figures`: named ggplot figures, shown with `plot(rep, "name")`,
- `rep$models`: the fitted models,
- `rep$sample_flow`: the analytic sample, step by step,
- `rep$model_status`: every model that was fitted, failed or skipped,
  with the reason,
- `rep$settings`: the settings used.

`wgh_export(rep, "folder")` writes every table to one Excel workbook,
every figure as TIFF and PDF at 600 dpi, and a reproducibility bundle.

## The cohort

All flows below use one simulated cohort followed for 14 school years,
so that children are seen both before puberty and in late adolescence.

``` r

wgh_config("dev")
#> WeGrowHealthR run mode: dev
v <- wgh_simulate(8000, seed = 7, years = 2012:2025, missing_years = integer(),
                  dropout = c(intercept = -4, age = 0), entry_first_prob = 0.9,
                  site_open = c(Site1 = 2012, Site2 = 2012, Site3 = 2012))$visits
c(children = length(unique(v$pid)), visits = nrow(v))
#> children   visits 
#>     7589    40594
```

## 1. Secular trends, prevalence and regional differences \[1\]

[`wgh_flow_secular_trends()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_secular_trends.md)
describes the cohort, compares median height by age across calendar
years and sites, fits GEE calendar trends, and estimates nutritional
status prevalence with simultaneous intervals and trend tests.
`fit_lms = TRUE` (default) also fits cohort LMS centiles with `gamlss`.

``` r

trends <- wgh_flow_secular_trends(v, fit_lms = FALSE)
trends
#> 
#> -- Secular trends, prevalence and regional differences (Ho et al. 2026, Sci Rep 16:7515) --
#> 
#> Tables (12): table1_visits, median_height_by_age_year, median_trend_tests,
#> height_first_vs_last_year, height_site_differences, gee_height_slopes, prevalence_5_18,
#> prevalence_under5, overweight_obesity_by_year, overweight_obesity_by_site, stunting_by_age_group,
#> trend_tests
#> Figures (3): fig_median_height, fig_prevalence_trend, fig_status_bars
#> Models: gee_height
#> Model status: 1 ok, 0 failed, 1 skipped
#> skipped: Cohort LMS height centiles (fit_lms = FALSE)
#> Settings: mode = dev; n_children = 7589; n_visits = 40594
trends$tables$overweight_obesity_by_site
#> # A tibble: 6 x 7
#>   sex    site      n cases prevalence lower upper
#>   <chr>  <chr> <int> <int>      <dbl> <dbl> <dbl>
#> 1 Male   Site1  9994  5082       50.9  49.9  51.8
#> 2 Female Site1  9773  2854       29.2  28.3  30.1
#> 3 Male   Site2  4531  2415       53.3  51.8  54.7
#> 4 Female Site2  4045  1336       33.0  31.6  34.5
#> 5 Male   Site3  1787  1063       59.5  57.2  61.7
#> 6 Female Site3  1524   581       38.1  35.7  40.6
```

``` r

plot(trends, "fig_prevalence_trend")
```

![Overweight or obesity by year and sex](figures/flows-f1-1.png)

**What to look at.** The sex difference in overweight and obesity, the
differences between sites and the direction of the calendar trend.

## 2. Stunting, thinness, obesity and the double burden \[2\]

[`wgh_flow_malnutrition_trends()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_malnutrition_trends.md)
estimates four indicators by sex and year, tests trends, fits GEE
logistic models of calendar trends within age groups and measures the
double burden of malnutrition in children and in populations.

``` r

maln <- wgh_flow_malnutrition_trends(v)
maln
#> 
#> -- Stunting, thinness, obesity and double burden (Ho et al. 2027, J Prev Med Public Health, in press) --
#> 
#> Tables (6): table1, prevalence_by_year, trend_tests, gee_odds_ratios, double_burden, median_by_site
#> Figures (4): fig_trends, fig_status_bars, fig_dbm_heatmap, fig_or_forest
#> Model status: 4 ok, 0 failed, 0 skipped
#> ok: GEE calendar trend, stunting (warning: Skipping age group(s) 10-14 y with fewer than 10 events.
#> | Skipping age group(s) 5-9 y with fewer than 10 events.)
#> Settings: mode = dev; n_children = 7589
head(maln$tables$gee_odds_ratios)
#> # A tibble: 6 x 12
#>   indicator sex    term      estimate     se   lower    upper p_value age_group or_per_year or_lower
#>   <chr>     <chr>  <chr>        <dbl>  <dbl>   <dbl>    <dbl>   <dbl> <chr>           <dbl>    <dbl>
#> 1 stunting  Male   age_grou~  -0.0192 0.0206 -0.0595  0.0212  0.351   <5 y            0.981    0.942
#> 2 stunting  Male   age_grou~  -0.101  0.0476 -0.194  -0.00738 0.0344  5-9 y           0.904    0.824
#> 3 stunting  Male   age_grou~  -0.0780 0.0567 -0.189   0.0331  0.169   15-18 y         0.925    0.828
#> 4 stunting  Female age_grou~  -0.0304 0.0190 -0.0677  0.00686 0.110   <5 y            0.970    0.935
#> 5 stunting  Female age_grou~  -0.0435 0.0575 -0.156   0.0693  0.450   10-14 y         0.957    0.855
#> 6 stunting  Female age_grou~  -0.0743 0.0288 -0.131  -0.0178  0.00993 15-18 y         0.928    0.877
#> # i 1 more variable: or_upper <dbl>
```

``` r

plot(maln, "fig_or_forest")
```

![Odds ratios per calendar year for four
indicators](figures/flows-f2-1.png)

**What to look at.** Odds ratios below 1 mean an indicator becomes less
common each year. Age groups with too few cases are skipped and listed
in the model status.

## 3. Prepubertal BMI and the height trajectory \[3\]

[`wgh_flow_index_trajectory()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_index_trajectory.md)
assigns a BMI category at a prepubertal index age, compares HAZ between
categories at milestone ages, fits mixed models of the HAZ trajectory
and reports contrasts at stated ages.

``` r

traj <- wgh_flow_index_trajectory(v)
traj
#> 
#> -- Prepubertal BMI and height trajectory (Ho et al. 2026, medRxiv 2026.07.26.26358003) --
#> 
#> Tables (9): index_category, kruskal_wallis, dunn, median_haz, fit_stats_male, fit_stats_female,
#> contrasts, bmi_change, sensitivity_4plus_visits
#> Figures (2): fig_trajectories, fig_height_trajectories
#> Models: Male, Female
#> Settings: mode = dev; index_age = 11/ 9
head(traj$tables$contrasts)
#> # A tibble: 6 x 10
#>   sex   contrast               age estimate     SE    df asymp.LCL asymp.UCL z.ratio  p.value
#>   <chr> <fct>                <dbl>    <dbl>  <dbl> <dbl>     <dbl>     <dbl>   <dbl>    <dbl>
#> 1 Male  Overweight - Normal      8   0.118  0.0430   Inf    0.0148     0.221    2.74 1.24e- 2
#> 2 Male  Obesity - Normal         8   0.185  0.0435   Inf    0.0807     0.289    4.25 6.52e- 5
#> 3 Male  Obesity - Overweight     8   0.0671 0.0477   Inf   -0.0471     0.181    1.41 1.60e- 1
#> 4 Male  Overweight - Normal     10   0.172  0.0398   Inf    0.0765     0.267    4.31 3.20e- 5
#> 5 Male  Obesity - Normal        10   0.303  0.0403   Inf    0.206      0.399    7.52 1.70e-13
#> 6 Male  Obesity - Overweight    10   0.131  0.0440   Inf    0.0254     0.236    2.97 2.97e- 3
```

``` r

plot(traj, "fig_trajectories")
```

![HAZ trajectories by prepubertal BMI category](figures/flows-f3-1.png)

**What to look at.** The height advantage of children with obesity
before puberty, and how it shrinks or reverses in adolescence.

## 4. The pubertal growth spurt by SITAR \[4\]

[`wgh_flow_pubertal_spurt()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_pubertal_spurt.md)
fits SITAR models for boys and girls, checks them, estimates the
population APHV and PHV with intervals, extracts each child’s timing and
intensity and relates them to prepubertal BMI and height. Its report is
reused by the next flows.

``` r

spurt <- wgh_flow_pubertal_spurt(v)
#> SITAR fitted to a random 1000 of 2245 children (run mode "dev").
#> SITAR fitted to a random 1000 of 1968 children (run mode "dev").
spurt
#> 
#> -- Pubertal growth spurt by SITAR (Ho et al. 2026, Front Endocrinol 17:1965300) --
#> 
#> Tables (7): age_density, model_diagnostics, aphv_phv_population, individual_effects,
#> individual_summary, timing_models, early_timing_logistic
#> Figures (3): fig_velocity, fig_height, fig_aphv_by_bmi
#> Models: sitar_male, sitar_female
#> Diagnostics: identifiability
#> Settings: mode = dev; ci_B = 0
spurt$tables$aphv_phv_population
#> # A tibble: 2 x 10
#>   sex    method           aphv aphv_lower aphv_upper   phv phv_lower phv_upper n_children replicates
#>   <chr>  <chr>           <dbl>      <dbl>      <dbl> <dbl>     <dbl>     <dbl>      <int>      <int>
#> 1 Male   legacy (not a ~ 12.1       12.1       12.1   9.80      9.76      9.83       1000         NA
#> 2 Female legacy (not a ~  9.23       9.18       9.28  7.56      7.51      7.61       1000         NA
```

``` r

plot(spurt, "fig_velocity")
```

![Mean height velocity of boys and girls](figures/flows-f4-1.png)

**What to look at.** Girls reach their peak years before boys. The
`early_timing_logistic` table shows how prepubertal BMI and height
predict early timing.

## 5. Predicting late-adolescent height \[5\]

[`wgh_flow_height_prediction()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_height_prediction.md)
builds a cohort of prepubertal features and late-adolescent height,
compares nine models on the same folds and by site, attaches prediction
intervals, checks calibration and agreement, explains the gradient
boosting model with SHAP and shows a prediction for one child.

``` r

pred <- wgh_flow_height_prediction(v, spurt = spurt)
#> Warning in predict.lm(m, te): prediction from rank-deficient fit; attr(*, "non-estim") has doubtful
#> cases

#> Warning in predict.lm(m, te): prediction from rank-deficient fit; attr(*, "non-estim") has doubtful
#> cases
#> Warning: M6 explains more than 90% of the variance.
#> i SITAR b and c were estimated with visits from the outcome window, so part of this performance is
#>   leakage. Treat M6 as an upper bound.
pred
#> 
#> -- Late-adolescent height prediction (Ho 2026, manuscript under review) --
#> 
#> Tables (10): attrition, table1, cv_performance, apparent_performance, leave_one_site_out,
#> m5_vs_m7_bootstrap, m5_coefficients, prediction_intervals_m5, shap_importance_m7_boys,
#> example_prediction
#> Figures (6): fig_cv_rmse, fig_calibration_m5, fig_bland_altman_m5, fig_obs_pred_all,
#> fig_shap_beeswarm_m7_boys, fig_child_prediction
#> Models: benchmark, loso
#> Diagnostics: model_errors
#> Settings: mode = dev; cohort_n = 1378
pred$tables$cv_performance[, c("sex", "model", "n", "RMSE", "R2")]
#> # A tibble: 18 x 5
#>    sex    model     n  RMSE       R2
#>    <chr>  <chr> <int> <dbl>    <dbl>
#>  1 Male   M0      689  4.40  0.0312 
#>  2 Male   M1      689  1.70  0.855  
#>  3 Male   M2      689  1.42  0.898  
#>  4 Male   M3      689  1.66  0.862  
#>  5 Male   M4      689  1.49  0.889  
#>  6 Male   M5      689  1.56  0.879  
#>  7 Male   M6      280  1.15  0.934  
#>  8 Male   M7      689  1.46  0.894  
#>  9 Male   M8      689  1.67  0.860  
#> 10 Female M0      689  4.79 -0.00195
#> # i 8 more rows
```

``` r

plot(pred, "fig_child_prediction")
```

![Predicted late-adolescent height of one child on a growth
chart](figures/flows-f5-1.png)

**What to look at.** Whether complex models beat the linear mixed model
(M5), the width and coverage of the prediction intervals, and that M6 is
an upper bound because SITAR timing uses outcome-window visits (the flow
warns about this).

## 6. BMI and the height-for-age distribution \[6\]

[`wgh_flow_distributional_height()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_distributional_height.md)
fits quantile models of HAZ on BAZ with a spline of age, by sex, reads
BAZ slopes at stated ages with a child-level bootstrap and tests whether
slopes differ across quantiles and between the sexes. `engine = "lqmm"`
(default) uses linear quantile mixed models as in the study, `"rq"` the
faster pooled model used here.

``` r

dist <- wgh_flow_distributional_height(v, engine = "rq")
dist
#> 
#> -- BMI and the height-for-age distribution (Ho 2026, Sci Rep, in press) --
#> 
#> Tables (6): mean_model_slopes_male, mean_model_slopes_female, quantile_slopes, heterogeneity,
#> sex_difference, crossing
#> Figures (2): fig_coefficient_functions, fig_spread_by_bmi
#> Models: Male, Male_mean, Female, Female_mean
#> Model status: 14 ok, 0 failed, 1 skipped
#> skipped: qgam sensitivity analysis (sensitivity = FALSE)
#> Settings: mode = dev; engine = rq
head(dist$tables$quantile_slopes)
#> # A tibble: 6 x 7
#>   sex     age   tau estimate boot_se    lower  upper
#>   <chr> <dbl> <dbl>    <dbl>   <dbl>    <dbl>  <dbl>
#> 1 Male      6  0.1   0.0115   0.0220 -0.0229  0.0366
#> 2 Male      9  0.1  -0.0209   0.0452 -0.0596  0.0648
#> 3 Male     12  0.1   0.0372   0.0234  0.00124 0.0696
#> 4 Male     15  0.1  -0.00794  0.0342 -0.0568  0.0351
#> 5 Male      6  0.25  0.0183   0.0187  0.00222 0.0573
#> 6 Male      9  0.25  0.0691   0.0333  0.0306  0.127
```

``` r

plot(dist, "fig_coefficient_functions")
```

![BAZ slopes on HAZ across quantiles by age and
sex](figures/flows-f6-1.png)

**What to look at.** Whether the BAZ slope differs between the lower and
upper quantiles, and how it changes from childhood to adolescence.

## 7. Prepubertal BMI and the distribution of pubertal velocity \[7\]

[`wgh_flow_velocity_distribution()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_velocity_distribution.md)
relates prepubertal BMI to the whole distribution of height velocity
around puberty, and to each child’s timing, intensity and peak velocity,
with quantile models and a mediation analysis through timing.

``` r

vel <- wgh_flow_velocity_distribution(v, spurt = spurt)
vel
#> 
#> -- Prepubertal BMI and the distribution of pubertal velocity (Ho 2026, medRxiv 2026.09.04.26362313) --
#> 
#> Tables (3): velocity_quantile_slopes, scalar_quantiles, mediation_timing
#> Figures (3): fig_velocity_aphv_male, fig_velocity_aphv_female, fig_velocity_slopes
#> Settings: mode = dev
vel$tables$mediation_timing
#> # A tibble: 8 x 5
#>   sex    effect                  estimate   lower    upper
#>   <chr>  <chr>                      <dbl>   <dbl>    <dbl>
#> 1 Male   Total effect              0.0463  0.0277  0.0676 
#> 2 Male   Natural direct effect    -0.0600 -0.0690 -0.0419 
#> 3 Male   Natural indirect effect   0.106   0.0906  0.115  
#> 4 Male   Proportion mediated       2.30    1.66    3.36   
#> 5 Female Total effect              0.0640  0.0221  0.121  
#> 6 Female Natural direct effect    -0.0519 -0.0621 -0.00959
#> 7 Female Natural indirect effect   0.116   0.0577  0.146  
#> 8 Female Proportion mediated       1.81    1.08    2.87
```

``` r

plot(vel, "fig_velocity_slopes")
```

![Change in velocity per BAZ unit across velocity
quantiles](figures/flows-f7-1.png)

**What to look at.** Higher prepubertal BMI raises velocity before the
usual peak age and lowers it later, because it shifts the spurt earlier.
The mediation table shows how much of the BMI effect on peak velocity
passes through timing.

## 8. The duration of the pubertal spurt \[8\]

[`wgh_flow_spurt_duration()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_spurt_duration.md)
measures each child’s spurt width on the spurt amplitude, shows how
often the older fraction-of-peak definition is censored, and relates
duration to prepubertal BMI with and without adjustment for timing and
intensity.

``` r

dur <- wgh_flow_spurt_duration(v, spurt = spurt)
dur
#> 
#> -- Duration of the pubertal growth spurt (Ho 2026, medRxiv 2026.09.09.26362696) --
#> 
#> Tables (6): duration_features, censoring, fpca_variance, duration_ols, duration_quantile,
#> sex_interaction
#> Figures (1): fig_duration_by_bmi
#> Model status: 2 ok, 0 failed, 0 skipped
#> Settings: mode = dev
dur$tables$censoring
#> # A tibble: 4 x 4
#>   sex    definition               pct_left_censored median_width
#>   <chr>  <chr>                                <dbl>        <dbl>
#> 1 Male   amplitude (default)                      0         2.33
#> 2 Male   fraction of PHV (legacy)               100        NA   
#> 3 Female amplitude (default)                      0         3.58
#> 4 Female fraction of PHV (legacy)               100        NA
dur$tables$duration_ols
#> # A tibble: 4 x 7
#>   sex    model                     term      estimate     lower     upper    p_value
#>   <chr>  <chr>                     <chr>        <dbl>     <dbl>     <dbl>      <dbl>
#> 1 Female unadjusted                baz_pre -0.0667    -0.0937   -0.0398   0.00000146
#> 2 Female adjusted_timing_intensity baz_pre -0.00521   -0.0131    0.00269  0.196     
#> 3 Male   unadjusted                baz_pre -0.0129    -0.0191   -0.00669  0.0000502 
#> 4 Male   adjusted_timing_intensity baz_pre -0.0000543 -0.000332  0.000224 0.702
```

``` r

plot(dur, "fig_duration_by_bmi", alpha = 0.4)
```

![Spurt duration by prepubertal BAZ](figures/flows-f8-1.png)

**What to look at.** The censoring table, and whether the BMI
association with duration remains after adjusting for timing and
intensity.

## 9. Peri-pubertal growth phenotypes \[9\]

[`wgh_flow_growth_phenotypes()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_growth_phenotypes.md)
summarises trajectories with functional PCA, adds SITAR timing and
intensity, clusters children with Gaussian mixtures, names the
phenotypes, checks their stability and validity, and relates them to
late height-for-age.

``` r

pheno <- wgh_flow_growth_phenotypes(v, spurt = spurt)
pheno
#> 
#> -- Growth phenotypes by functional clustering (Ho 2026, medRxiv 2026.09.05.26362315) --
#> 
#> Tables (5): centroids, stability, validation, late_haz_link, leakage_note
#> Figures (4): fig_bic_male, fig_phenotypes_male, fig_bic_female, fig_phenotypes_female
#> Models: Male, Female
#> Model status: 4 ok, 0 failed, 0 skipped
#> Settings: mode = dev; max_age = 18
pheno$tables$centroids
#> # A tibble: 8 x 8
#>   sex    cluster name        share    fpc1   fpc2       b       c
#>   <chr>    <dbl> <chr>       <dbl>   <dbl>  <dbl>   <dbl>   <dbl>
#> 1 Male         1 Slow        0.521 -0.347  -0.329  0.380  -0.519 
#> 2 Male         2 Early, fast 0.262  0.311   0.976 -0.732   0.998 
#> 3 Male         3 Average     0.217  0.457  -0.385 -0.0286  0.0426
#> 4 Female       1 Early, fast 0.203  0.477   1.24  -0.976   1.29  
#> 5 Female       2 Slow        0.237 -0.157  -0.679  0.482  -0.787 
#> 6 Female       3 Average     0.320 -0.0207  0.232 -0.368   0.230 
#> 7 Female       4 Average 1   0.127 -0.450   0.129 -0.0916 -0.210 
#> 8 Female       5 Late, slow  0.113  0.0353 -1.62   1.90   -1.09
pheno$tables$stability
#> # A tibble: 2 x 6
#>   sex        G model ari_median ari_lower ari_upper
#>   <chr>  <int> <chr>      <dbl>     <dbl>     <dbl>
#> 1 Male       3 EVV        0.603     0.250     0.820
#> 2 Female     5 VVV        0.370     0.260     0.509
```

``` r

plot(pheno, "fig_phenotypes_female")
```

![Mean HAZ trajectory of each phenotype in
girls](figures/flows-f9-1.png)

**What to look at.** Interpretable phenotypes (for example tall, early
and fast), their shares, and an adjusted Rand index well above zero.

## 10. Conditional growth references \[10\]

[`wgh_flow_conditional_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_conditional_references.md)
predicts each child’s later height-for-age distribution from earlier
growth, validates the references against unconditional, persistence and
WHO benchmarks by cross-validation and by site, checks calibration,
flags children outside their own expected range and draws fan charts.

``` r

cond <- wgh_flow_conditional_references(v, window = c(5, 9), targets = c(10, 12, 14))
cond
#> 
#> -- Conditional growth references (Ho 2026, medRxiv 2026.09.23.26363771) --
#> 
#> Tables (9): panel_size, table1, coefficients_median, cv_scores_by_fold, cv_scores,
#> leave_one_site_out, calibration, centiles, flags
#> Figures (4): fig_scores, fig_calibration, fig_fan_low, fig_fan_high
#> Models: condref
#> Settings: mode = dev; window = 5/9; targets = 10/12/14
aggregate(cbind(crps, coverage_90, width_90) ~ model, data = cond$tables$cv_scores, FUN = mean)
#>           model      crps coverage_90 width_90
#> 1   conditional 0.2018669   0.8922096 1.207722
#> 2   persistence 0.2353793   0.8962005 1.421317
#> 3 unconditional 0.4030854   0.8972545 2.408653
#> 4           who 0.4840259   0.9330873 3.289707
cond$tables$flags
#>      sex target_nominal below above
#> 1   Male             10   3.0   2.9
#> 2 Female             10   3.0   3.0
#> 3   Male             12   3.0   3.0
#> 4 Female             12   3.0   3.1
#> 5   Male             14   2.9   2.9
#> 6 Female             14   2.9   3.0
```

``` r

plot(cond, "fig_fan_low")
```

![Fan chart of an example child with later
measurements](figures/flows-f10-1.png)

**What to look at.** The conditional reference has the lowest CRPS with
coverage near 90% and a much narrower range than the WHO band.

## 11. Canalization, catch-up and catch-down \[11\]

[`wgh_flow_canalization()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_canalization.md)
puts visits into height-for-age bands, builds transition matrices,
summarises persistence, catch-up and catch-down by age, fits a
continuous-time multistate model and mixed models of catch-up and
catch-down.

``` r

canal <- wgh_flow_canalization(v)
#> boundary (singular) fit: see help('isSingular')
#> boundary (singular) fit: see help('isSingular')
canal
#> 
#> -- Canalization, catch-up and catch-down (Ho 2026, manuscript under review) --
#> 
#> Tables (10): bands, transition_matrix, canalization, msm_intensity_check, msm_pmatrix_1y,
#> msm_sojourn, msm_hazard_ratios, msm_prevalence, glmm_catch_up, glmm_catch_down
#> Figures (2): fig_transition_heatmap, fig_prevalence_check
#> Models: msm, glmm_up, glmm_down
#> Settings: mode = dev
canal$tables$canalization
#> # A tibble: 6 x 7
#>   sex    age_block transitions persistence catch_up catch_down toward_median
#>   <chr>  <chr>           <int>       <dbl>    <dbl>      <dbl>         <dbl>
#> 1 Male   [5,9)            5354        87.8    18.0       20.7          19.5 
#> 2 Female [5,9)            5071        77.9    57.2        8.10         19.6 
#> 3 Male   [9,13)           3986        73.0    46.5        9.87         21.7 
#> 4 Female [9,13)           3867        78.9    17.6       34.7          30.6 
#> 5 Male   [13,19)          2887        68.1     3.77      72.3          47.9 
#> 6 Female [13,19)          2614        87.6     6.77      19.8           9.21
```

``` r

plot(canal, "fig_transition_heatmap")
```

![Transition percentages between height bands by
sex](figures/flows-f11-1.png)

**What to look at.** High persistence on the diagonal, moves mostly to
adjacent bands, and the warning that part of every move is measurement
error.
[`wgh_false_moves()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_false_moves.md)
estimates how large that part is:

``` r

wgh_false_moves(v, error_sds = c(0.5, 1))
#> No error-free height in the data. The recorded height is used as the reference, so the shares are
#> lower bounds.
#> # A tibble: 2 x 6
#>   error_sd_cm n_transitions persistence_pct observed_moves_pct false_moves_pct missed_moves_pct
#>         <dbl>         <int>           <dbl>              <dbl>           <dbl>            <dbl>
#> 1         0.5         31396            77.1               22.9            31.4             23.6
#> 2         1           31396            71.7               28.3            51.1             32.5
```

## 12. Growth inequality over age and BMI \[12\]

[`wgh_flow_growth_inequality()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_growth_inequality.md)
reads the spread of the height-for-age distribution (the 5th to 95th
centile range and the interquartile range) at each age and BAZ, with
bootstrap intervals, and flags combinations with little data.

``` r

ineq <- wgh_flow_growth_inequality(v)
ineq
#> 
#> -- Growth inequality: spread of height by BMI (Ho 2026, manuscript under review) --
#> 
#> Tables (5): spread, change_per_baz, support, sample_size, empirical_check
#> Figures (2): fig_range90, fig_iqr
#> Models: Male, Female
#> Settings: mode = dev
ineq$tables$change_per_baz
#> # A tibble: 8 x 8
#>   sex      age range90_per_unit iqr_per_unit range90_lower range90_upper iqr_lower iqr_upper
#>   <chr>  <dbl>            <dbl>        <dbl>         <dbl>         <dbl>     <dbl>     <dbl>
#> 1 Male       6           0.185        0.0871        0.158          0.276    0.0685    0.115 
#> 2 Male       9           0.162        0.107         0.140          0.210    0.0758    0.123 
#> 3 Male      12           0.154        0.0877        0.0953         0.216    0.0468    0.129 
#> 4 Male      15           0.0912       0.0370        0.0587         0.165    0.0148    0.0685
#> 5 Female     6           0.172        0.0794        0.104          0.235    0.0383    0.106 
#> 6 Female     9           0.166        0.0938        0.121          0.226    0.0670    0.102 
#> 7 Female    12           0.155        0.0724        0.0792         0.194    0.0247    0.0872
#> 8 Female    15           0.230        0.0794        0.148          0.310    0.0539    0.114
```

``` r

plot(ineq, "fig_range90")
```

![Spread of HAZ by BAZ at four ages](figures/flows-f12-1.png)

**What to look at.** Whether the spread widens or narrows as BAZ rises,
and at which ages.

## 13. Growth phenotypes and later outcomes, growth side \[13\]

[`wgh_flow_phenotype_outcomes()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_phenotype_outcomes.md)
links the phenotypes of flow 9 to a later outcome with bootstrap
intervals and a dose-response model on timing. By default the outcome is
overweight or obesity at 15 years or older. Pass your own outcome table
as `outcome_data`.

``` r

outc <- wgh_flow_phenotype_outcomes(v, phenotypes = pheno)
outc
#> 
#> -- Growth phenotypes and later outcomes, growth side (Ho 2026, manuscript in preparation) --
#> 
#> Tables (4): representativeness, phenotype_outcome, dose_response_timing, mediation
#> Figures (1): fig_forest
#> Settings: mode = dev; outcome = late_overweight_obesity
outc$tables$phenotype_outcome
#> # A tibble: 6 x 8
#>   sex    term                 estimate   lower  upper odds_ratio or_lower or_upper
#>   <chr>  <chr>                   <dbl>   <dbl>  <dbl>      <dbl>    <dbl>    <dbl>
#> 1 Male   phenotypeEarly, fast    0.231 -0.0979  0.771      1.26     0.907    2.16 
#> 2 Male   phenotypeAverage        0.182  0.182   0.611      1.20     1.20     1.84 
#> 3 Female phenotypeEarly, fast    0.887  0.904   1.37       2.43     2.47     3.94 
#> 4 Female phenotypeSlow          -0.144 -0.366   0.127      0.866    0.693    1.14 
#> 5 Female phenotypeAverage 1      0.293  0.199   0.997      1.34     1.22     2.71 
#> 6 Female phenotypeLate, slow    -0.459 -0.559  -0.153      0.632    0.572    0.858
```

``` r

plot(outc, "fig_forest")
```

![Odds ratios of late overweight or obesity by
phenotype](figures/flows-f13-1.png)

**What to look at.** Which phenotypes carry higher odds of the later
outcome, and the warnings for phenotypes with few events.

## 14. Explainable individual growth prediction \[14\]

[`wgh_flow_explain_prediction()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_explain_prediction.md)
explains the conditional reference models with exact SHAP values at the
median and outer quantiles, compares them with permutation importance
and checks that feature rankings are stable across folds.

``` r

expl <- wgh_flow_explain_prediction(v, window = c(5, 9), targets = c(10, 12))
expl
#> 
#> -- Explainable individual growth prediction (Ho 2026, manuscript under review) --
#> 
#> Tables (4): importance, permutation, rank_stability, interaction
#> Figures (3): fig_waterfall_example, fig_beeswarm_example, fig_quantile_resolved
#> Settings: mode = dev; taus = 0.1/0.5/0.9
expl$tables$rank_stability
#> # A tibble: 4 x 5
#>   sex    target scheme  mean_spearman top_feature 
#>   <chr>   <dbl> <chr>           <dbl> <chr>       
#> 1 Male       10 5 folds             1 baseline_haz
#> 2 Male       12 5 folds             1 baseline_haz
#> 3 Female     10 5 folds             1 baseline_haz
#> 4 Female     12 5 folds             1 baseline_haz
```

``` r

plot(expl, "fig_quantile_resolved")
```

![Mean absolute SHAP by quantile, sex and target
age](figures/flows-f14-1.png)

**What to look at.** Baseline height-for-age dominates every quantile,
and the rankings are stable (mean Spearman correlation near 1).

## 15. Incidence, persistence and remission of overweight and obesity \[15\]

[`wgh_flow_weight_transitions()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_weight_transitions.md)
fits sex-specific multistate models of three weight states on the age
scale, with rates that change between age bands, with and without
misclassification between adjacent states. It reports annual incidence
and remission, the state several years ahead, years spent in each state,
the risk of first obesity, who moves, a check for misclassification and
a risk chart. Passing the pubertal spurt report as `aphv` adds pubertal
phase as a time-varying covariate.

``` r

wt <- wgh_flow_weight_transitions(v, aphv = spurt)
wt
#> 
#> -- Incidence, persistence and remission of overweight and obesity (Ho 2026, manuscript under review) --
#> 
#> Tables (14): table1, observed_pairs, crude_rates, band_gate, band_gate_log, model_diagnostics,
#> annual_rates, state_probabilities, years_in_state, first_obesity, hazard_ratios, misclassification,
#> gap_check, risk_chart_performance
#> Figures (5): fig_annual_rates, fig_years_in_state, fig_first_obesity, fig_risk_chart, fig_gap_check
#> Models: M0_Male, M0_Female, M3c_Male, M3c_Female, P0_Male, P0_Female, M1_Male, M1_Female, M2_Male,
#> M2_Female
#> Model status: 26 ok, 0 failed, 0 skipped
#> ok: Age-band rule (final cuts: 7, 9, 11, 13)
#> Settings: mode = dev; age_cuts = 7/ 9/11/13; min_moves = 30; B = 10; headline_model = M2;
#> hmm_children_per_sex = 500
wt$tables$hazard_ratios[wt$tables$hazard_ratios$model == "P0", ]
#> # A tibble: 8 x 7
#>   model sex    covariate direction    hr lower upper
#>   <chr> <chr>  <chr>     <chr>     <dbl> <dbl> <dbl>
#> 1 P0    Male   phaseperi Upward     2.21 1.17   4.18
#> 2 P0    Male   phaseperi Downward   1.16 0.760  1.76
#> 3 P0    Male   phasepost Upward     4.41 1.67  11.7 
#> 4 P0    Male   phasepost Downward   1.43 0.767  2.69
#> 5 P0    Female phaseperi Upward     1.43 0.878  2.33
#> 6 P0    Female phaseperi Downward   1.30 0.863  1.95
#> 7 P0    Female phasepost Upward     1.57 0.836  2.95
#> 8 P0    Female phasepost Downward   1.41 0.822  2.42
```

``` r

plot(wt, "fig_annual_rates")
```

![Annual probabilities of incident overweight, incident obesity and
remission by age band and sex](figures/flows-f15-1.png)

**What to look at.** Whether entry into overweight and obesity is
concentrated at some ages and remission at others, whether the
misclassification model lowers both rates, and the hazard ratios for
pubertal phase within the same age bands
([`vignette("weight-transitions")`](https://nhanhocu.github.io/WeGrowHealthR/articles/weight-transitions.md)
explains each step).

## Chaining and pipelines

The SITAR models of the pubertal spurt study are reused by flows 5, 7,
8, 9 and 15, and the phenotypes by flow 13, as above.
[`wgh_use_pipeline()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_use_pipeline.md)
writes a `targets` pipeline that chains all the flows in this order and
caches each step:

``` r

wgh_use_pipeline("my_project", data_file = "visits.rds", mode = "publication")
targets::tar_make()
```

For long runs, start parallel workers first with
[`wgh_parallel()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_parallel.md)
(see
[`vignette("parallel-computing")`](https://nhanhocu.github.io/WeGrowHealthR/articles/parallel-computing.md)).

## Using your own data

``` r

gd <- wgh_data(mydata, id = "child_id", sex = "sex", dob = "birth_date", date = "visit_date",
               height = "height_cm", weight = "weight_kg", site = "school")
wgh_config("publication")
rep <- wgh_flow_secular_trends(gd)
wgh_export(rep, "secular_trends")
```

## Corrected methods and legacy options

Reviewing the original analysis code found a few errors. The package
uses the corrected method by default and keeps an option that reproduces
the original output:

| Default (corrected) | Legacy option | What changed |
|----|----|----|
| `wgh_sitar_ci(method = "bootstrap")` | `method = "legacy"` | APHV and PHV intervals come from a bootstrap over children |
| [`wgh_sitar_effects()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_sitar_effects.md) | `legacy_c_labels = TRUE` | Positive SITAR intensity `c` means a faster spurt |
| Exact individual APHV | none | Exact SITAR formula instead of APHV plus `b` |
| `wgh_curve_features(reference = "takeoff")` | `reference = "zero"` | Duration measured on the spurt amplitude |
| `wgh_zscore(method = "who")` | `method = "lms"` or `"symmetric"` | WHO restricted tails for weight and BMI |
| `wgh_benchmark(site_effect = "fixed")` | `site_effect = "random"` | Site as a fixed effect in the model ladder |
| [`wgh_leakage_check()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_leakage_check.md) | none | Features from outcome-window visits are flagged |

[`wgh_compare_outputs()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_compare_outputs.md)
compares a report’s tables with frozen tables from the original code,
column by column.

## Citing

Please cite the package (`citation("WeGrowHealthR")`) and the studies
whose analyses you reproduce.

## References

1.  Ho NT, Bangsberg D, Hermiston ML, et al. Overweight and obesity
    epidemic, temporal trends and regional disparities in physical
    growth of Vietnamese children. Scientific Reports. 2026;16:7515.
    <https://doi.org/10.1038/s41598-026-37210-w>

2.  Ho NT, Hermiston ML, Nguyen MA, Nguyen QV, Dao AQ, Tran CTL, Le HTM,
    Pham TV, Phung LT, Nguyen HT, Nguyen QN, Phung LN, Do CT, Pham AN.
    Stunting, thinness, obesity, and double burden of malnutrition in
    Vietnamese urban children. Journal of Preventive Medicine & Public
    Health. 2027;60(2). In press. Preprint: medRxiv 2026.07.26.26358982.
    <https://doi.org/10.64898/2026.07.26.26358982>

3.  Ho NT, Hermiston ML, Nguyen QT, Nguyen MA, Nguyen QV, Dao AQ, Tran
    CTL, Nguyen QN, Phung LN, Do CT, Pham AN. Effect of pre-pubertal
    body mass index status on longitudinal height trajectory in
    Vietnamese children: 2018-2025 school health analysis.
    medRxiv. 2026. 2026.07.26.26358003.
    <https://doi.org/10.64898/2026.07.26.26358003>

4.  Ho NT, Nguyen QV, Dao AQ, Tran CTL, Pham AN. Pubertal growth spurt
    characteristics of Vietnamese urban schoolchildren: population- and
    individual-level analysis using SITAR. Frontiers in Endocrinology.
    2026;17:1965300. <https://doi.org/10.3389/fendo.2026.1965300>

5.  Ho NT. Predicting late-adolescent height from prepubertal growth
    trajectories in Vietnamese schoolchildren. Manuscript under review.
    2026.

6.  Ho NT. The age-varying association between BMI and height-for-age in
    Vietnamese schoolchildren: a sex-stratified quantile regression
    study. Scientific Reports. 2026. In press. Preprint: medRxiv
    2026.09.08.26362487. <https://doi.org/10.64898/2026.09.08.26362487>

7.  Ho NT. Prepubertal body mass index reshapes the distribution of
    pubertal growth velocity in Vietnamese children: a SITAR-based
    quantile analysis. medRxiv. 2026. 2026.09.04.26362313.
    <https://doi.org/10.64898/2026.09.04.26362313>

8.  Ho NT. Body mass index and the duration of the pubertal growth spurt
    in Vietnamese urban children. medRxiv. 2026. 2026.09.09.26362696.
    <https://doi.org/10.64898/2026.09.09.26362696>

9.  Ho NT. Distinct peri-pubertal growth phenotypes among Vietnamese
    urban children: a functional clustering analysis of 2018-2025 school
    health data. medRxiv. 2026. 2026.09.05.26362315.
    <https://doi.org/10.64898/2026.09.05.26362315>

10. Ho NT. Conditional growth references for Vietnamese children:
    quantile regression of growth distributions and phenotypes.
    medRxiv. 2026. 2026.09.23.26363771.
    <https://doi.org/10.64898/2026.09.23.26363771>

11. Ho NT. Height trajectory canalization, catch-up, and catch-down
    growth in urban Vietnamese children. Manuscript under review. 2026.

12. Ho NT. Growth inequality over age and BMI in Vietnamese children:
    age-varying dispersion of the conditional height-for-age
    distribution from quantile regression. Manuscript under review.
    2026.

13. Ho NT. Peri-pubertal growth phenotypes and later health in
    Vietnamese schoolchildren. Manuscript in preparation. 2026.

14. Ho NT. Explainable individualized growth prediction: interpreting
    conditional height-for-age predictions across the growth
    distribution. Manuscript under review. 2026.

15. Ho NT. Age-specific incidence, persistence and remission of
    overweight and obesity in urban Vietnamese children aged 5 to 18
    years. Manuscript under review. 2026.
