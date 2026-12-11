# Growth distributions: quantile models, growth inequality and conditional references

> **About this vignette.** All data are simulated with
> [`wgh_simulate()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_simulate.md).
> The results show how the methods work and resemble the published
> patterns, but they are not the published findings and are not research
> results. The functions run in development mode, with 50 bootstrap
> replicates for the quantile models and 5-fold cross-validation for the
> references.

Means hide what happens at the edges of a distribution. A child at the
5th centile of height and a child at the 95th may respond differently to
the same BMI. This vignette shows three ways of modelling the whole
distribution, each from a study of the research program:

1.  how BMI relates to height-for-age at different quantiles and ages,
    with quantile regression and linear quantile mixed models (Ho 2026)
    \[1\],
2.  how the spread of height-for-age changes with BMI and age, a measure
    of growth inequality (Ho 2026) \[2\], and
3.  conditional growth references, which say where a child is expected
    to be at a later age given the child’s own earlier growth (Ho 2026)
    \[3\].

The vignette is precomputed.

``` r

library(WeGrowHealthR)
wgh_config("dev")
#> WeGrowHealthR run mode: dev
v <- wgh_simulate(30000, seed = 2026)$visits
fl <- wgh_sample_flow(v, "Ages 5 to 18" = ~ age >= 5 & age <= 18.5,
                      "Plausible z-scores" = ~ abs(haz) < 6 & abs(baz) < 6,
                      "At least 3 visits" = wgh_min_visits(3))
a <- fl$data
girls <- a[a$sex == "Female", ]
boys <- a[a$sex == "Male", ]
```

## 1. Quantile regression of HAZ on BAZ

The model lets the association of BAZ with HAZ change smoothly with age,
through a natural spline of age interacting with BAZ:

``` r

f <- haz ~ splines::ns(age, knots = c(8, 11, 14), Boundary.knots = c(5, 18.5)) * baz
```

Write the knots and boundary knots into the formula. If they were chosen
from the data, every bootstrap replicate would get a slightly different
basis and the replicates could not be combined.

[`wgh_rq()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_rq.md)
fits the model at each quantile in `taus`, reads the BAZ slope at the
`anchor_ages` by contrast (the change in predicted HAZ when BAZ rises by
one unit at that age), and gets intervals from a bootstrap that
resamples children (`B` replicates), so repeated visits are handled
correctly.

``` r

fit_g <- wgh_rq(girls, f, taus = c(0.05, 0.25, 0.5, 0.75, 0.95), anchor_ages = c(6, 9, 12, 15), B = 50)
fit_g
#> <wgh_rq>: 5 quantiles, 15628 visits from 3827 children, 50 bootstrap replicates
#> Slope of baz by age and quantile:
#> # A tibble: 20 x 6
#>      age   tau estimate boot_se  lower  upper
#>    <dbl> <dbl>    <dbl>   <dbl>  <dbl>  <dbl>
#>  1     6  0.05    0.019   0.029 -0.033  0.074
#>  2     9  0.05    0.096   0.019  0.066  0.131
#>  3    12  0.05    0.036   0.021  0.005  0.084
#>  4    15  0.05   -0.09    0.039 -0.149 -0.004
#>  5     6  0.25    0.096   0.021  0.055  0.13 
#>  6     9  0.25    0.167   0.015  0.131  0.193
#>  7    12  0.25    0.098   0.017  0.061  0.122
#>  8    15  0.25   -0.034   0.022 -0.074  0.012
#>  9     6  0.5     0.132   0.019  0.097  0.164
#> 10     9  0.5     0.166   0.013  0.147  0.197
#> 11    12  0.5     0.083   0.016  0.062  0.115
#> 12    15  0.5     0.032   0.018 -0.002  0.064
#> 13     6  0.75    0.153   0.019  0.132  0.193
#> 14     9  0.75    0.254   0.016  0.223  0.28 
#> 15    12  0.75    0.135   0.016  0.098  0.172
#> 16    15  0.75    0.035   0.019  0.002  0.068
#> 17     6  0.95    0.209   0.033  0.134  0.27 
#> 18     9  0.95    0.281   0.023  0.238  0.32 
#> 19    12  0.95    0.246   0.027  0.195  0.283
#> 20    15  0.95    0.119   0.029  0.058  0.153
```

The printout gives the BAZ slope at each age and quantile with its
bootstrap standard error and interval. The same table is in
`fit_g$slopes`.

``` r

plot(fit_g, y_label = "Change in HAZ per unit BAZ")
```

![BAZ slope on HAZ by quantile at four ages,
girls](figures/dist-rq-slopes-1.png)

Before puberty the slope is positive and largest at the upper quantiles:
higher BMI goes with greater height, most of all among the tallest
girls. By 15 years the slope is close to zero in the middle of the
distribution and negative at the 5th centile, the same convergence seen
in
[`vignette("trajectories")`](https://nhanhocu.github.io/WeGrowHealthR/articles/trajectories.md).

[`wgh_test_heterogeneity()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_test_heterogeneity.md)
tests whether the slopes at one age are equal across quantiles, and
[`wgh_test_sex_difference()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_test_heterogeneity.md)
whether boys and girls differ:

``` r

fit_b <- wgh_rq(boys, f, taus = c(0.05, 0.25, 0.5, 0.75, 0.95), anchor_ages = c(6, 9, 12, 15), B = 50)
wgh_test_heterogeneity(fit_g, age = 12)
#> # A tibble: 1 x 7
#>     age chi_sq    df  p_value top_minus_bottom lower upper
#>   <dbl>  <dbl> <dbl>    <dbl>            <dbl> <dbl> <dbl>
#> 1    12   72.4     4 6.99e-15            0.210 0.142 0.248
wgh_test_sex_difference(fit_b, fit_g, age = 12)$joint
#> # A tibble: 1 x 4
#>     age chi_sq    df  p_value
#>   <dbl>  <dbl> <int>    <dbl>
#> 1    12   25.0     5 0.000139
```

[`wgh_slopes()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_slopes.md)
reads slopes at any other ages from the same fit, for example
`wgh_slopes(fit_g, ages = c(7, 13))`.

### Accounting for repeated visits: LQMM

Quantile regression treats visits as independent and handles clustering
only through the bootstrap. A linear quantile mixed model adds a random
intercept for each child.
[`wgh_lqmm()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_lqmm.md)
has the same interface as
[`wgh_rq()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_rq.md)
and retries with more iterations when the optimiser warns.

``` r

set.seed(1)
small <- girls[girls$id %in% sample(unique(girls$id), 600), ]
lq <- wgh_lqmm(small, f, taus = c(0.1, 0.5, 0.9), anchor_ages = c(6, 9, 12, 15), B = 0)
lq$slopes
#> # A tibble: 12 x 3
#>      age   tau estimate
#>    <dbl> <dbl>    <dbl>
#>  1     6   0.1   0.0745
#>  2     9   0.1   0.135 
#>  3    12   0.1   0.105 
#>  4    15   0.1   0.0181
#>  5     6   0.5   0.154 
#>  6     9   0.5   0.266 
#>  7    12   0.5   0.163 
#>  8    15   0.5   0.0344
#>  9     6   0.9   0.0203
#> 10     9   0.9   0.0821
#> 11    12   0.9  -0.0102
#> 12    15   0.9  -0.118
lq$convergence
#> # A tibble: 3 x 6
#>     tau ok    converged ladder_step method messages
#>   <dbl> <lgl> <lgl>           <dbl> <chr>  <chr>   
#> 1   0.1 TRUE  TRUE                1 gs     ""      
#> 2   0.5 TRUE  TRUE                1 gs     ""      
#> 3   0.9 TRUE  TRUE                1 gs     ""
```

The `convergence` table reports, for each quantile, whether the fit
converged, which step of the retry ladder was needed and the messages of
the failed attempts.

## 2. Growth inequality: the spread of height-for-age

The same quantile model describes the spread of the distribution. The
distance between the 95th and the 5th centile of HAZ (`range90`) and the
interquartile range (`iqr`) can be read at any age and BAZ.
[`wgh_dispersion()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_dispersion.md)
does that, with bootstrap intervals, and also reports the change in
spread per unit of BAZ.

``` r

dsp <- wgh_dispersion(fit_g, ages = c(6, 9, 12, 15), exposure_values = c(-1, 0, 1, 2, 3))
head(dsp$spread)
#> # A tibble: 6 x 8
#>     age   baz range90   iqr range90_lower range90_upper iqr_lower iqr_upper
#>   <dbl> <dbl>   <dbl> <dbl>         <dbl>         <dbl>     <dbl>     <dbl>
#> 1     6    -1    2.09 0.857          1.98          2.22     0.794     0.903
#> 2     9    -1    1.97 0.723          1.89          2.08     0.665     0.763
#> 3    12    -1    1.87 0.798          1.78          1.99     0.751     0.842
#> 4    15    -1    1.79 0.751          1.66          1.92     0.676     0.825
#> 5     6     0    2.28 0.915          2.20          2.35     0.865     0.954
#> 6     9     0    2.16 0.810          2.10          2.24     0.770     0.850
dsp$change
#> # A tibble: 4 x 7
#>     age range90_per_unit iqr_per_unit range90_lower range90_upper iqr_lower iqr_upper
#>   <dbl>            <dbl>        <dbl>         <dbl>         <dbl>     <dbl>     <dbl>
#> 1     6            0.189       0.0573        0.107          0.243   0.0138     0.0951
#> 2     9            0.185       0.0867        0.142          0.234   0.0656     0.115 
#> 3    12            0.210       0.0375        0.142          0.248   0.00278    0.0667
#> 4    15            0.210       0.0693        0.0759         0.269   0.0157     0.108
```

A spread read at a BAZ where few children are measured is an
extrapolation.
[`wgh_support()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_support.md)
counts the children near each age and BAZ and flags the supported cells:

``` r

sup <- wgh_support(girls, "baz", ages = c(6, 9, 12, 15), exposure_values = c(-1, 0, 1, 2, 3))
head(sup)
#> # A tibble: 6 x 4
#>     age   baz n_local supported
#>   <dbl> <dbl>   <int> <lgl>    
#> 1     6    -1     107 TRUE     
#> 2     9    -1     162 TRUE     
#> 3    12    -1      88 TRUE     
#> 4    15    -1      82 TRUE     
#> 5     6     0     200 TRUE     
#> 6     9     0     282 TRUE
```

``` r

sp <- merge(dsp$spread, sup[, c("age", "baz", "supported")], by = c("age", "baz"))
library(ggplot2)
ggplot(sp[sp$supported, ], aes(baz, range90, colour = factor(age))) +
  geom_errorbar(aes(ymin = range90_lower, ymax = range90_upper), width = 0.1) +
  geom_line() + geom_point() + scale_colour_wgh() + theme_wgh() +
  labs(x = "BMI-for-age z-score", y = "HAZ P95 minus P5", colour = "Age")
```

![Spread of HAZ (P95 minus P5) by BAZ at four ages,
girls](figures/dist-spread-1.png)

In these simulated girls the spread widens by about 0.2 HAZ units for
each unit of BAZ at every age (`dsp$change`): girls with higher BMI
differ more from each other in height than girls with normal BMI, a form
of growth inequality that a mean model cannot show.

## 3. Conditional growth references

A WHO chart compares a child with all children of the same age and sex.
A conditional reference compares the child with children who had the
same starting point. It answers a clinical question: given this child’s
height and BMI at 6 years, where should the child’s height-for-age be at
10, 12 or 14 years? A child who stays inside the WHO band can still fall
well below the course expected from the child’s own history, and that is
what a conditional reference detects.

### A cohort with long follow-up

Conditional references need children measured both in a conditioning
window and years later. The simulation settings below give a cohort
followed for 14 school years with little dropout: `years` sets the
calendar years, `site_open` the year each site starts examining children
(2018 by default, so it must move back with `years`), `dropout` the
yearly probability of leaving, and `entry_first_prob` the share of
children enrolled from their first eligible year.

``` r

long <- wgh_simulate(12000, preset = "reference", seed = 11, years = 2012:2025,
                     dropout = c(intercept = -4, age = 0), entry_first_prob = 0.9,
                     site_open = c(Site1 = 2012, Site2 = 2012, Site3 = 2012))$visits
```

### Building the panel

[`wgh_conditional_panel()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_conditional_panel.md)
takes, for each child, the visit nearest `anchor` (6 years) within the
conditioning `window` as the baseline, a second visit near `anchor2` for
a slope, and the visit nearest each target age (within `tol` years) as
the outcome. Children are not dropped for lacking the second visit.

``` r

cp <- wgh_conditional_panel(long, window = c(5, 9), anchor = 6, anchor2 = 8, targets = c(10, 12, 14))
table(cp$sex, cp$target_nominal)
#>         
#>            10   12   14
#>   Male   2311 1837 1394
#>   Female 2124 1687 1299
head(cp[, c("id", "sex", "baseline_age", "baseline_haz", "baseline_baz", "target_nominal", "target_age", "target")])
#> # A tibble: 6 x 8
#>   id      sex    baseline_age baseline_haz baseline_baz target_nominal target_age target
#>   <chr>   <fct>         <dbl>        <dbl>        <dbl>          <dbl>      <dbl>  <dbl>
#> 1 C000004 Male           5.53        2.90         0.242             10      10.6   2.13 
#> 2 C000005 Male           6.00       -0.032       -1.54              10      10.2  -0.721
#> 3 C000007 Male           5.92        1.40         1.58              10       9.83  0.522
#> 4 C000010 Male           5.72        0.156        0.388             10      10.5  -0.178
#> 5 C000011 Male           5.53        0.627        1.29              10      10.4   0.999
#> 6 C000014 Female         6.42       -0.935        1.48              10      10.3  -0.041
```

### Fitting the references

[`wgh_condref()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref.md)
fits quantile regressions of the target HAZ on the baseline features, by
sex and target age, over a grid of quantiles. The `formula` sets the
baseline features (default baseline HAZ, BAZ and age). Three benchmarks
are stored alongside: the unconditional reference (the target
distribution ignoring the baseline), persistence (baseline plus the
typical change) and the WHO band (standard normal quantiles).

``` r

cr <- wgh_condref(cp)
cr
#> <wgh_condref>: 6 sex-by-target models, 9 quantiles
#> # A tibble: 6 x 3
#>   sex    target     n
#>   <chr>   <dbl> <int>
#> 1 Male       10  2311
#> 2 Female     10  2124
#> 3 Male       12  1837
#> 4 Female     12  1687
#> 5 Male       14  1394
#> 6 Female     14  1299
```

[`predict()`](https://rdrr.io/r/stats/predict.html) returns the
predicted quantiles for any child, under the conditional model or a
benchmark (`type`):

``` r

child <- cp[cp$target_nominal == 14 & cp$baseline_haz < -1, ][1, ]
round(predict(cr, child), 2)
#>      q0.030 q0.050 q0.100 q0.250 q0.500 q0.750 q0.900 q0.950 q0.970
#> [1,]  -2.54   -2.4  -2.25  -1.89   -1.5  -1.15  -0.85  -0.69  -0.48
round(predict(cr, child, type = "who"), 2)
#>      q0.030 q0.050 q0.100 q0.250 q0.500 q0.750 q0.900 q0.950 q0.970
#> [1,]  -1.88  -1.64  -1.28  -0.67      0   0.67   1.28   1.64   1.88
```

For this child, who started below -1 HAZ, the conditional range at 14
years is centred well below zero, near the child’s own level, and is
much narrower than the WHO range.

### Showing one child: the fan chart

[`wgh_plot_fan()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_plot_fan.md)
draws the expected course. The fan opens at the baseline measurement
(known, so it has no width) and widens to the predicted 25th to 75th and
5th to 95th centile ranges at each target age. The grey band is the WHO
-2 to +2 SD range, `show_unconditional = TRUE` adds the cohort’s
unconditional range, and `observed` overlays the child’s later
measurements.

Here is a child whose height-for-age drifted downwards. We find such a
child with
[`wgh_condref_centile()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_centile.md)
(next section): flagged below the conditional 3rd centile at 14 years,
yet still inside the WHO band.

``` r

sc <- wgh_condref_centile(cr, cp)
full <- names(which(table(cp$id) == 3))
drift <- sc[sc$target_nominal == 14 & sc$cond_flag == "below" & sc$target > -2 & sc$id %in% full, ][1, ]
drift[, c("id", "sex", "baseline_age", "baseline_haz", "target", "cond_centile")]
#> # A tibble: 1 x 6
#>   id      sex    baseline_age baseline_haz target cond_centile
#>   <chr>   <fct>         <dbl>        <dbl>  <dbl>        <dbl>
#> 1 C000102 Female         6.48       -0.915  -1.53        0.425
```

``` r

later <- long[long$pid == drift$id & long$age > drift$baseline_age, c("age", "haz")]
wgh_plot_fan(cr, drift, observed = later, show_unconditional = TRUE,
             title = "A child drifting below the expected course")
```

![Fan chart of a child whose height drifts below the expected
range](figures/dist-fan-drift-1.png)

Every measurement of this child stays inside the WHO band, so a standard
growth chart raises no alarm. The conditional fan shows that the child
started inside the expected course and left it, which is the signal a
clinician would want to see. For contrast, a child growing as expected:

``` r

typ <- sc[sc$target_nominal == 14 & abs(sc$cond_centile - 50) < 10 & sc$id %in% full, ][1, ]
later_t <- long[long$pid == typ$id & long$age > typ$baseline_age, c("age", "haz")]
wgh_plot_fan(cr, typ, observed = later_t, title = "A child growing along the expected course")
```

![Fan chart of a child growing along the expected
course](figures/dist-fan-typical-1.png)

### Conditional centiles and flags

[`wgh_condref_centile()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_centile.md)
places each observed target value in its predicted distribution.
`cond_centile` is the conditional centile (0 to 100), `cond_z` its
normal score, and `cond_flag` is `"below"` or `"above"` when the centile
is outside 3 to 97 (`flag`).

``` r

table(sc$target_nominal, sc$cond_flag)
#>     
#>      above below within
#>   10   133   132   4170
#>   12   107   107   3310
#>   14    79    81   2533
# children inside the WHO band but outside their own expected range
mean(abs(sc$target) < 2 & sc$cond_flag != "within", na.rm = TRUE)
#> [1] 0.05229065
```

### Are the references any good?

A reference is useful if its ranges are both honest and narrow.
[`wgh_condref_cv()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_cv.md)
fits the references on part of the children and scores them on the
others (`folds` child-level folds, or `folds = "site"` to leave one site
out):

- `crps` (continuous ranked probability score) and `wis` (weighted
  interval score) measure the accuracy of the whole predicted
  distribution. Lower is better.
- `coverage_90` is the share of children inside the predicted 90% range.
  It should be close to 0.90.
- `width_90` is the width of that range. Narrower is more useful, as
  long as coverage holds.

``` r

cv <- wgh_condref_cv(cp, folds = 5)
aggregate(cbind(crps, wis, coverage_90, width_90) ~ model, data = cv, FUN = mean)
#>           model      crps       wis coverage_90 width_90
#> 1   conditional 0.2452094 0.2033723   0.8991311 1.455423
#> 2   persistence 0.3344986 0.2806425   0.8986853 2.036112
#> 3 unconditional 0.5513451 0.4583044   0.8989700 3.315677
#> 4           who 0.5538032 0.4611450   0.8926086 3.289707
```

All four references cover about 90% of children, so all are honest. The
conditional reference has by far the lowest CRPS and WIS and a 90% range
less than half as wide as the WHO range: it says much more about each
child for the same honesty. Persistence is in between, because it uses
the baseline but ignores BMI and regression to the mean.

### A flexible benchmark and a child-by-child comparison

Is the linear conditional reference too simple? A quantile random forest
([`wgh_quantile_forest()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_quantile_forest.md),
built on `ranger`) makes no assumption about the shape of the
relationship, so it is a demanding benchmark (Book 2 Chapter 15).
`forest = TRUE` adds it to the cross-validation.

Comparing average scores across models ignores that the models predict
the same children.
[`wgh_condref_compare()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_compare.md)
scores every held-out prediction and compares two references child by
child, with a bootstrap that resamples children
([`wgh_paired_scores()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_paired_scores.md),
Book 2 Chapter 16). A negative difference means the model scores better
than the reference.

``` r

cmp <- wgh_condref_compare(cp, models = c("conditional", "persistence", "forest"), reference = "who",
                           folds = 5, B = 500)
cmp[, c("model", "reference", "mean_new", "mean_old", "mean_diff", "lower", "upper", "relative_change_pct")]
#> # A tibble: 3 x 8
#>   model       reference mean_new mean_old mean_diff  lower  upper relative_change_pct
#>   <chr>       <chr>        <dbl>    <dbl>     <dbl>  <dbl>  <dbl>               <dbl>
#> 1 conditional who          0.239    0.559    -0.320 -0.332 -0.308               -57.3
#> 2 persistence who          0.324    0.559    -0.235 -0.248 -0.221               -42.0
#> 3 forest      who          0.255    0.559    -0.304 -0.315 -0.292               -54.4
wgh_condref_compare(cp, models = "forest", reference = "conditional", folds = 5, B = 500)[,
  c("model", "reference", "mean_diff", "lower", "upper", "relative_change_pct")]
#> # A tibble: 1 x 6
#>   model  reference   mean_diff  lower  upper relative_change_pct
#>   <chr>  <chr>           <dbl>  <dbl>  <dbl>               <dbl>
#> 1 forest conditional    0.0163 0.0137 0.0192                6.83
```

The first table shows how much each reference improves on the WHO band
for the same children. The second asks whether the forest improves on
the linear conditional reference. When its interval lies above zero the
forest is worse, and the simpler linear model, which can be written as
an equation and explained, is preferred.

[`wgh_plot_condref_calibration()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_plot_condref_calibration.md)
checks every quantile, not only the 90% range, with out-of-fold
predictions. Points on the diagonal mean that, for example, 10% of
children fall below the predicted 10th centile.

``` r

wgh_plot_condref_calibration(cp, folds = 5)
```

![Observed against predicted centiles for three
references](figures/dist-calibration-1.png)

## 4. The three studies in one call each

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
ineq <- wgh_flow_growth_inequality(v)
ineq$tables$change_per_baz
#> # A tibble: 8 x 8
#>   sex      age range90_per_unit iqr_per_unit range90_lower range90_upper iqr_lower iqr_upper
#>   <chr>  <dbl>            <dbl>        <dbl>         <dbl>         <dbl>     <dbl>     <dbl>
#> 1 Male       6           0.209        0.0874       0.157          0.291     0.0437    0.112 
#> 2 Male       9           0.133        0.0606       0.0729         0.197     0.0345    0.0805
#> 3 Male      12           0.143        0.0482       0.111          0.180     0.0239    0.0805
#> 4 Male      15           0.0385       0.0386       0.00390        0.0763    0.0146    0.0539
#> 5 Female     6           0.188        0.0527       0.0843         0.207     0.0171    0.0828
#> 6 Female     9           0.190        0.0931       0.155          0.208     0.0654    0.119 
#> 7 Female    12           0.206        0.0395       0.132          0.231     0.0345    0.0540
#> 8 Female    15           0.196        0.0632       0.112          0.221     0.0402    0.110
cond <- wgh_flow_conditional_references(long, window = c(5, 9), targets = c(10, 12, 14))
cond$tables$cv_scores
#>            model    sex target    pinball      crps       wis coverage_50 coverage_80 coverage_90
#> 1    conditional Female     10 0.07345489 0.2095359 0.1743907   0.5005949   0.7982077   0.8972619
#> 2    persistence Female     10 0.08145887 0.2304270 0.1925966   0.4992279   0.8017130   0.8983473
#> 3  unconditional Female     10 0.21853603 0.6250653 0.5185102   0.4925273   0.7993655   0.9004804
#> 4            who Female     10 0.22060082 0.6287224 0.5230660   0.4306810   0.7338685   0.8509045
#> 5    conditional   Male     10 0.06386097 0.1821705 0.1514846   0.5006684   0.8035972   0.8995376
#> 6    persistence   Male     10 0.10654521 0.2987639 0.2514377   0.5054331   0.7991361   0.9002811
#> 7  unconditional   Male     10 0.18480695 0.5278794 0.4386722   0.4975235   0.8001425   0.8991511
#> 8            who   Male     10 0.18475524 0.5272747 0.4383357   0.5049514   0.8074456   0.9147892
#> 9    conditional Female     12 0.08905480 0.2557138 0.2116983   0.4956673   0.7959145   0.9023205
#> 10   persistence Female     12 0.10492142 0.2974439 0.2482905   0.4986728   0.7968904   0.8971173
#> 11 unconditional Female     12 0.20454389 0.5863193 0.4859636   0.4992504   0.7997210   0.8973893
#> 12           who Female     12 0.20505201 0.5874948 0.4872834   0.4381860   0.7576989   0.8694233
#> 13   conditional   Male     12 0.09507658 0.2717349 0.2256950   0.4994536   0.7960938   0.8955658
#> 14   persistence   Male     12 0.13092883 0.3681060 0.3091346   0.5018254   0.8016890   0.8983653
#> 15 unconditional   Male     12 0.19840228 0.5648672 0.4707242   0.4968007   0.7989557   0.8987320
#> 16           who   Male     12 0.19886684 0.5656047 0.4716310   0.4841505   0.7750988   0.8828083
#> 17   conditional Female     14 0.07692829 0.2188827 0.1822428   0.4954386   0.7942291   0.8980848
#> 18   persistence Female     14 0.13364056 0.3750778 0.3154928   0.4973146   0.7979799   0.8976751
#> 19 unconditional Female     14 0.15351386 0.4330840 0.3630299   0.4995039   0.8007357   0.9000241
#> 20           who Female     14 0.15786055 0.4408113 0.3720978   0.6177127   0.8889842   0.9573244
#> 21   conditional   Male     14 0.11624758 0.3348261 0.2765173   0.4829998   0.7957432   0.8978656
#> 22   persistence   Male     14 0.15547790 0.4369936 0.3669546   0.5005814   0.8002339   0.8976212
#> 23 unconditional   Male     14 0.19897032 0.5718938 0.4733704   0.5020006   0.7991443   0.8944816
#> 24           who   Male     14 0.19929250 0.5725666 0.4742121   0.4608293   0.7696934   0.8811021
#>     width_50  width_80 width_90
#> 1  0.5206433 0.9915442 1.270666
#> 2  0.5645000 1.0753333 1.383333
#> 3  1.6074167 2.9366667 3.688333
#> 4  1.3489795 2.5631031 3.289707
#> 5  0.4563949 0.8724400 1.082361
#> 6  0.6864167 1.3945000 1.854117
#> 7  1.3259167 2.5207667 3.159533
#> 8  1.3489795 2.5631031 3.289707
#> 9  0.6662067 1.2141519 1.515829
#> 10 0.7452500 1.3888333 1.764000
#> 11 1.5345000 2.7594667 3.482167
#> 12 1.3489795 2.5631031 3.289707
#> 13 0.7041627 1.2811553 1.612778
#> 14 0.8830833 1.7237000 2.238450
#> 15 1.3799167 2.7139333 3.438467
#> 16 1.3489795 2.5631031 3.289707
#> 17 0.5348383 1.0263590 1.292021
#> 18 0.8740833 1.7034000 2.314617
#> 19 1.0460000 2.0240667 2.684717
#> 20 1.3489795 2.5631031 3.289707
#> 21 0.8609981 1.5881223 1.967338
#> 22 1.0511667 1.9851000 2.630400
#> 23 1.4630000 2.7306667 3.408483
#> 24 1.3489795 2.5631031 3.289707
cond$tables$flags
#>      sex target_nominal below above
#> 1   Male             10   2.9   3.0
#> 2 Female             10   3.0   3.0
#> 3   Male             12   3.0   3.0
#> 4 Female             12   3.0   3.1
#> 5   Male             14   3.1   2.9
#> 6 Female             14   2.9   2.9
```

``` r

plot(dist, "fig_coefficient_functions")
```

![BAZ coefficient functions by sex](figures/dist-flow-coef-1.png)

``` r

plot(cond, "fig_fan_low")
```

![Fan chart of an example child from the
flow](figures/dist-flow-fan-1.png)

`engine = "lqmm"` (default) uses linear quantile mixed models as in the
study, and `sensitivity = TRUE` adds a smooth quantile regression check
with `qgam`. Both are slower.

## Where to go next

- [`vignette("prediction")`](https://nhanhocu.github.io/WeGrowHealthR/articles/prediction.md)
  explains individual conditional predictions with SHAP values.
- [`vignette("phenotypes-states")`](https://nhanhocu.github.io/WeGrowHealthR/articles/phenotypes-states.md)
  looks at movement between height bands over time.

## References

1.  Ho NT. The age-varying association between BMI and height-for-age in
    Vietnamese schoolchildren: a sex-stratified quantile regression
    study. Scientific Reports. 2026. In press. Preprint: medRxiv
    2026.09.08.26362487. <https://doi.org/10.64898/2026.09.08.26362487>

2.  Ho NT. Growth inequality over age and BMI in Vietnamese children:
    age-varying dispersion of the conditional height-for-age
    distribution from quantile regression. Manuscript under review.
    2026.

3.  Ho NT. Conditional growth references for Vietnamese children:
    quantile regression of growth distributions and phenotypes.
    medRxiv. 2026. 2026.09.23.26363771.
    <https://doi.org/10.64898/2026.09.23.26363771>
