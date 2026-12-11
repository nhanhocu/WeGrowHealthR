# WeGrowHealthR

WeGrowHealthR gives you ready-made functions and one-call workflows for
longitudinal child growth data, from raw child anthropometric records to
publication tables and figures. It accompanies the books *Child Growth
Data Analysis and Modeling with R* (Book 1) and its advanced companion
(Book 2), and it reproduces the main analyses of a child growth research
program on urban schoolchildren, with published and ongoing studies (see
[`wgh_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_references.md)).
Both books are in preparation, and this site will link to them when they
are published.

The package is separate from the WeGrow-Health mobile application.

## Installation

The released version from CRAN:

``` r

install.packages("WeGrowHealthR")
```

The development version from GitHub, which may be ahead of CRAN:

``` r

# install.packages("remotes")
remotes::install_github("nhanhocu/WeGrowHealthR")
```

From a release tarball downloaded from the [releases
page](https://github.com/nhanhocu/WeGrowHealthR/releases):

``` r

install.packages("WeGrowHealthR_1.1.0.tar.gz", repos = NULL, type = "source")
```

Parallel computing needs the package installed (not loaded with
[`devtools::load_all()`](https://devtools.r-lib.org/reference/load_all.html)).

Modelling engines (`sitar`, `quantreg`, `lqmm`, `msm`, `fdapace`,
`mclust`, `xgboost`, `ranger`, `kernelshap`, `gamlss` and others) are
suggested packages, needed only by the functions that use them: data
handling, z-scores, classification, prevalence and the simulation engine
work without them. A function that needs one checks whether it is
installed. If it is missing, an interactive session asks whether to
install it, and a non-interactive session stops with a message that
names the package and the function that needs it. To install all of them
at once: `install.packages("WeGrowHealthR", dependencies = TRUE)` once
the package is on CRAN, or
`remotes::install_github("nhanhocu/WeGrowHealthR", dependencies = TRUE)`.

Computing time depends on the run mode set with
[`wgh_config()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_config.md):
`"dev"` (subsamples and few bootstrap replicates, for trying things
out), `"analysis"` and `"publication"` (full data and replicates). On a
2-core laptop in `"dev"` mode most flows take under a minute, the SITAR
flows a few minutes, and all 15 flows together about 12 minutes. In
`"publication"` mode on a full cohort, bootstraps of SITAR and quantile
mixed models can take hours. Use
[`wgh_parallel()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_parallel.md)
to spread them over several cores.

## A short example

``` r

library(WeGrowHealthR)
wgh_config("dev")                                  # fast settings for trying things out

# Your own data: age is computed from date of birth and date of measurement
gd <- wgh_data(growdat, id = "pid", sex = "sex", dob = "dob", date = "examdate",
               height = "height", weight = "weight", site = "site")

cl <- wgh_classify(gd)                             # WHO z-scores and nutritional status
wgh_prevalence(cl[cl$age >= 5, ], "obesity", by = c("sex", "year"))

wgh_plot_growth_chart(growdat, ids = "C000001", reference = "cdc", lines = "sd")

spurt <- wgh_flow_pubertal_spurt()                 # a whole study in one call, on simulated data
spurt                                              # tables, figures and model status
plot(spurt, "fig_velocity", base_size = 13)
wgh_export(spurt, "pubertal_spurt_results")        # Excel tables, TIFF and PDF figures
```

## What is inside

| Layer | Content |
|----|----|
| Foundation | [`wgh_data()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_data.md) data contract (ages from dates or recorded ages), run modes ([`wgh_config()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_config.md)), [`wgh_sample_flow()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_sample_flow.md) attrition tracking, [`theme_wgh()`](https://nhanhocu.github.io/WeGrowHealthR/reference/theme_wgh.md) and [`wgh_plot_options()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_plot_options.md) for every plot, export and reproducibility bundles |
| Modules | Cleaning, WHO and CDC z-scores and percentiles, false band moves from measurement error, quantile random forests, paired score comparisons, prevalence and trends, mixed-model trajectories, SITAR and the pubertal spurt, quantile regression and LQMM, dispersion, conditional references, individual monitoring (conditional SDS gain, thrive lines, adaptive charts, curve matching), functional phenotypes, states and multistate models, weight-status transitions with misclassification, landmark risk charts, prediction benchmarks, SHAP, mediation |
| Flows | One function per study (`wgh_flow_*()`) returning every table and figure as a `wgh_report` |
| Pipeline | [`wgh_use_pipeline()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_use_pipeline.md) writes a `targets` pipeline that chains the flows |
| Parallel computing | [`wgh_parallel()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_parallel.md) runs bootstraps, quantile grids and cross-validation folds on several cores, with identical results whatever the number of workers |
| Simulation | [`wgh_simulate()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_simulate.md) builds cohorts that resemble published patterns, with a truth file |

| Study | Flow |
|----|----|
| Secular trends, prevalence and regional differences (Ho et al. 2026, Sci Rep 16:7515) | [`wgh_flow_secular_trends()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_secular_trends.md) |
| Stunting, thinness, obesity and double burden (Ho et al. 2027, J Prev Med Public Health, in press) | [`wgh_flow_malnutrition_trends()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_malnutrition_trends.md) |
| Prepubertal BMI and height trajectory (Ho et al. 2026, medRxiv 2026.07.26.26358003) | [`wgh_flow_index_trajectory()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_index_trajectory.md) |
| Pubertal growth spurt by SITAR (Ho et al. 2026, Front Endocrinol 17:1965300) | [`wgh_flow_pubertal_spurt()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_pubertal_spurt.md) |
| Late-adolescent height prediction (Ho 2026, manuscript under review) | [`wgh_flow_height_prediction()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_height_prediction.md) |
| BMI and the height-for-age distribution (Ho 2026, Sci Rep, in press) | [`wgh_flow_distributional_height()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_distributional_height.md) |
| Pubertal growth velocity distribution (Ho 2026, medRxiv 2026.09.04.26362313) | [`wgh_flow_velocity_distribution()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_velocity_distribution.md) |
| Duration of the pubertal spurt (Ho 2026, medRxiv 2026.09.09.26362696) | [`wgh_flow_spurt_duration()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_spurt_duration.md) |
| Peri-pubertal growth phenotypes (Ho 2026, medRxiv 2026.09.05.26362315) | [`wgh_flow_growth_phenotypes()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_growth_phenotypes.md) |
| Conditional growth references (Ho 2026, medRxiv 2026.09.23.26363771) | [`wgh_flow_conditional_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_conditional_references.md) |
| Canalization, catch-up and catch-down (Ho 2026, manuscript under review) | [`wgh_flow_canalization()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_canalization.md) |
| Growth inequality over age and BMI (Ho 2026, manuscript under review) | [`wgh_flow_growth_inequality()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_growth_inequality.md) |
| Growth phenotypes and later health, growth side (Ho 2026, manuscript in preparation) | [`wgh_flow_phenotype_outcomes()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_phenotype_outcomes.md) |
| Explainable individualized growth prediction (Ho 2026, manuscript under review) | [`wgh_flow_explain_prediction()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_explain_prediction.md) |
| Incidence, persistence and remission of overweight and obesity (Ho 2026, manuscript under review) | [`wgh_flow_weight_transitions()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_weight_transitions.md) |

Full citations: `wgh_references(format = "text")`.

## About the data

All bundled data are simulated. The `wgh_like` preset of
[`wgh_simulate()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_simulate.md)
is set to resemble published patterns of the school health cohort (age
at peak height velocity, the spread of pubertal timing, overweight and
obesity by sex, site and calendar trends), so flows give tables and
figures similar to those of the studies. The numbers are not findings.
No individual-level real data, and no model fitted to real data, is
included.

The package is for analysis and teaching. Its methods are checked
against published reference values, established packages and simulated
cohorts with known truth (see `tests/`). That is software validation,
not clinical validation: predictions and references fitted with the
package need external validation in the population where they will be
used.

## Author

Nhan Thi Ho, MD, PhD (author and maintainer, <nhanhocumc@gmail.com>).

## Getting help and contributing

Report bugs and suggest features in the [issue
tracker](https://github.com/nhanhocu/WeGrowHealthR/issues), using
simulated data in examples (never real child data). See
`CONTRIBUTING.md` and the code of conduct.

## Citation

``` r

citation("WeGrowHealthR")
wgh_references(format = "text")
```
