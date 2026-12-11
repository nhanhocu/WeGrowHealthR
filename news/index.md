# Changelog

## WeGrowHealthR 1.1.0

This release adds the methods of the revised books (individual growth
monitoring, from Chapter 6 of the first book and Chapters 7, 15 and 16
of the advanced companion) and a fifteenth study flow, on weight-status
transitions.

### Monitoring individual growth (new)

- [`wgh_cohort_z_model()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cohort_z_model.md)
  and
  [`wgh_cohort_z()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cohort_z_model.md)
  standardise a reference z-score against the cohort itself (smoothed
  mean and SD by age within sex), so that monitoring formulas apply to a
  population that differs from the WHO reference. The result converts
  back to centimetres.
- [`wgh_age_correlation()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_age_correlation.md)
  estimates the correlation between z-scores at two ages from all pairs
  of visits, smoothed on the Fisher scale by interval and mean age, and
  [`wgh_r_between()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_age_correlation.md)
  returns it for any pair of ages.
- [`wgh_conditional_gain()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_conditional_gain.md)
  computes the conditional SDS gain, and
  [`wgh_monitor()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_monitor.md)
  applies it to consecutive visit pairs with a calibration summary and
  flags from the conditional rule and a centile-crossing rule.
- [`wgh_thrive_lines()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_thrive_lines.md)
  draws thrive lines on the measurement scale.
- [`wgh_adaptive_chart()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_adaptive_chart.md)
  gives a child’s personal reference band from all earlier visits (the
  adaptive growth chart). With one earlier visit it reduces to the
  conditional SDS gain.
- [`wgh_curve_match()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_curve_match.md)
  predicts quantiles from the most similar children (curve matching), in
  the format of
  [`wgh_score()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_score.md).
- [`wgh_flag_rates()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flag_rates.md)
  simulates the false alarms of the conditional and crossing rules in
  healthy children, optionally with measurement error.
- New vignette
  [`vignette("monitoring")`](https://nhanhocu.github.io/WeGrowHealthR/articles/monitoring.md).

### Weight-status transitions (new)

- [`wgh_weight_states()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_weight_states.md)
  classifies visits into WHO 2007 BMI-for-age states (not overweight,
  overweight, obesity, optionally severe obesity).
- [`wgh_confirm_states()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_confirm_states.md)
  resets one-visit changes and drops unconfirmed final changes.
- [`wgh_msm_age_bands()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age_bands.md)
  applies a pre-specified rule that merges sparse age bands until each
  has enough moves of every type, and logs every merge.
- [`wgh_msm_age()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age.md)
  fits multistate models on the age scale with rates that change between
  age bands, as observed states, as a hidden Markov model with
  misclassification between adjacent states, or with an absorbing state.
  Covariate effects can be shared within the upward and the downward
  direction. Convergence, the Hessian and the largest rate are recorded.
- [`wgh_msm_probs()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md),
  [`wgh_weight_rates()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md)
  and
  [`wgh_msm_years_in_state()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_probs.md)
  give transition probabilities, annual incidence and remission by age
  band, and expected years in each state, with intervals from draws of
  the parameter estimates. Probabilities are built from the fitted
  parameters and agree with
  [`msm::pmatrix.msm()`](https://chjackson.github.io/msm/reference/pmatrix.msm.html)
  to machine precision (tested). Years in each state integrate the
  probabilities from the starting age. This differs from
  [`msm::totlos.msm()`](https://chjackson.github.io/msm/reference/totlos.msm.html)
  with `fromt`, which assumes that the process starts at time 0 and, for
  models with age bands, does not carry the state distribution from one
  band to the next.
- [`wgh_msm_gap_check()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_gap_check.md)
  compares observed and expected persistence over intervals of about one
  and about two years, a check for misclassification.
- [`wgh_landmark_risk()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_landmark_risk.md)
  builds a landmark risk chart (risk of a state some years ahead by
  current age and z-score) with cross-validation by child, falling back
  to simpler models when the flexible one separates. It has a
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method.
- [`wgh_flow_weight_transitions()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flow_weight_transitions.md)
  reproduces the weight-status transitions study (Ho 2026, manuscript
  under review) in one call, optionally with pubertal phase from
  individual APHV.
  [`wgh_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_references.md)
  lists 15 studies, and
  [`wgh_use_pipeline()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_use_pipeline.md)
  adds the flow as a target.
- New vignette
  [`vignette("weight-transitions")`](https://nhanhocu.github.io/WeGrowHealthR/articles/weight-transitions.md).

### Corrections

- WHO height-for-age and BMI-for-age z-scores under five years now
  switch sharply from the length table to the height table at 731 days,
  as the WHO standard does. Before, ages within a week of the second
  birthday were interpolated across the step, which moved z-scores by up
  to 0.13. They now agree with ‘anthro’ to its two-decimal rounding. The
  simulation engine keeps the earlier smooth lookup for generating true
  growth, so a seed gives the same measurements as in 1.0.1. The bundled
  `growdat` and `growdat2_mini` were rebuilt: only the stored z-scores
  changed, in 28 and 20 visits within days of the second or fifth
  birthday. The frozen growdat2 cohort of
  [`wgh_download()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_download.md)
  is unchanged.
- [`wgh_simulate()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_simulate.md)
  gives a message when `years` starts before a site opens and
  `site_open` is not set, because those years then have no visits. The
  long-follow-up examples, tests and vignettes now set `site_open`, so
  their cohorts are followed for the 14 school years that the text
  describes. A new section of
  [`?wgh_simulate`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_simulate.md)
  explains the setting.

### References

- [`wgh_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_references.md),
  the flow reports, help pages, vignettes and the `source` column of
  `wgh_targets` now cite the published versions of three studies: the
  pubertal growth spurt study (Frontiers in Endocrinology
  2026;17:1965300), the BMI and height-for-age study (Scientific
  Reports, in press) and the malnutrition trends study (Journal of
  Preventive Medicine & Public Health 2027;60(2), in press). The two
  papers in press keep their preprint DOI until the journal DOI is
  issued.

## WeGrowHealthR 1.0.1

CRAN release: 2026-12-09

### Changes requested in the CRAN review

- [`wgh_parallel()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_parallel.md)
  now starts `getOption("mc.cores", 2L)` workers by default instead of
  all cores but one, so the package never uses more than two cores
  unless the user asks for more.
- The XGBoost data matrices and the random forest predictions now run on
  one thread, like the models themselves.
- The parallel computing vignette uses two workers throughout.
- The `Description` field of `DESCRIPTION` was rewritten as requested.

### Corrections

- [`wgh_slopes()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_slopes.md)
  failed with “dim(X) must have a positive length” when a bootstrap was
  run with a single quantile, because
  [`apply()`](https://rdrr.io/r/base/apply.html) dropped the dimensions
  of the replicate array. The draws are now built with
  [`vapply()`](https://rdrr.io/r/base/lapply.html) and
  [`matrix()`](https://rdrr.io/r/base/matrix.html), and a test covers
  one quantile at one age.

### Checks, examples and pipeline

- The `\donttest` examples of the SITAR-based flows now use a small
  simulated cohort with 14 school years of follow-up, on which both
  SITAR models are well identified. On the short follow-up of
  `growdat2_mini` the girls’ model was barely identifiable, so each of
  these examples took more than ten minutes. The SITAR examples fit 300
  boys. The examples run with `--run-donttest` now take minutes instead
  of more than an hour.
- [`wgh_use_pipeline()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_use_pipeline.md)
  names its targets after the studies (`secular_trends`, `spurt`,
  `height_prediction`, …) and creates `dir` when it does not exist.
- The download test compares the downloaded data without the
  `provenance` attribute, which records the temporary file and time and
  so differs by design between two downloads.
- The
  [`wgh_flextable()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_flextable.md)
  example is in `\donttest{}`, because loading ‘flextable’ the first
  time takes several seconds.

### Corrections

- The CRPS in
  [`wgh_score()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_score.md)
  and
  [`wgh_score_rows()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_score_rows.md)
  is now the trapezoid-rule integral of the pinball loss over the
  quantile levels, with the loss taken to fall linearly to zero in the
  tails. Each quantile is weighted by the spacing of its neighbours. The
  earlier equal-weight mean underestimated the CRPS on unevenly spaced
  grids by about 30% for the default conditional reference grid.
  [`wgh_condref_compare()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_compare.md),
  [`wgh_condref_cv()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_cv.md)
  and the conditional references flow use the corrected score. New tests
  compare it with the closed form on uneven grids and with forecasts of
  wrong tail behaviour.
- [`wgh_paired_scores()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_paired_scores.md)
  computes its p-value with the centred bootstrap,
  `(1 + #{|d* - mean(d*)| >= |d|}) / (B + 1)`. The interval remains the
  main result. A simulation test checks the size and power of the test.
- [`wgh_download()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_download.md)
  accepts the named value returned by
  [`tools::md5sum()`](https://rdrr.io/r/tools/md5sum.html) and ignores
  case and spaces in `md5`. When the destination cannot be replaced in
  one rename, the old file is moved to a backup, the new file is moved
  in, and the backup is restored if that fails. New tests simulate
  failed renames and copies. `md5` defaults to
  `getOption("WeGrowHealthR.growdat2_md5")`.

### Simulation

- With `monotone = TRUE` (default), measured heights are now made
  non-decreasing by isotonic regression of each child’s values (the
  closest non-decreasing sequence), instead of sorting them. Values
  change only where measurement error created a decrease, and no value
  moves to another visit. `monotone = FALSE` keeps raw measurement error
  and is documented as the choice for methods that must cope with
  negative observed increments.
- True heights are checked for monotonicity directly. If overrides make
  a true curve decrease, it is replaced by its running maximum and
  `velocity_true` set to 0 where it is flat, with a warning. Before,
  only the stored velocity was clipped.
- New tests compare both measurement modes: error mean and SD by age
  band, BMI distribution, observed velocity and height-for-age band
  transitions.
- The bundled datasets and the precomputed vignettes were regenerated.

### CRAN preparation

- Examples that need a suggested modelling package (46 help pages) now
  run only when that package is installed (`@examplesIf`), so the
  package checks cleanly without suggested packages. Tests and vignettes
  were already conditional. Checked in a library holding only the
  required packages.
- `DESCRIPTION` spells out the SITAR and SHAP acronyms, cites the SITAR
  and linear quantile mixed model papers with DOIs, and declares
  `Language: en-GB`.

### Further corrections and tests

- A `wgh_data` object now behaves like its data: `x$age`,
  `x$bmi <- ...`, `x[rows, ]` (returns a `wgh_data`), `x[rows, cols]`
  and `nrow(x)`. Before, `x[rows, ]` failed, so the README example did
  not run. See
  [`?wgh_data_access`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_data_access.md).
- [`wgh_zscore()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_zscore.md)
  and
  [`wgh_reference()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_reference.md)
  return `NA` for negative ages (for example a date of birth entered
  after the measurement date). Before, the WHO 2006 table was
  extrapolated and gave impossible z-scores.
- New boundary tests: values exactly on a WHO cut-off, missing and
  out-of-range inputs, sex codes, mutually exclusive categories and the
  CDC percentile rules.
- A missing suggested package is now reported with the function that
  needs it.
- A test checks the frozen Book 2 cohort on the GitHub release:
  checksum, identical repeated downloads and rejection of a wrong
  checksum.
- README: what the optional packages are needed for, typical computing
  times by run mode, and the difference between software validation and
  clinical validation. `cran-comments.md` lists only observed check
  results.

### Release

- [`wgh_download()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_download.md)
  downloads the frozen Book 2 cohort from the GitHub release by default
  and verifies its checksum. It regenerates the cohort locally when
  offline.
- Repository, website and issue tracker links in `DESCRIPTION`, the
  README, `CITATION.cff` and `_pkgdown.yml`.
- The package is cited as software (`citation("WeGrowHealthR")`). Study
  papers are cited with
  [`wgh_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_references.md).
  Shorter title for CRAN.
- GitHub Actions workflows for `R CMD check --as-cran` on Linux, Windows
  and macOS with all suggested packages, a weekly and pre-release
  integration workflow that runs all 14 flows on the three systems, and
  a pkgdown site.
- `CITATION.cff`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, issue
  templates and `cran-comments.md`.
- README wording on suggested packages and on the research program
  corrected.

## WeGrowHealthR 1.0.0

### Simulation

- [`wgh_simulate()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_simulate.md)
  keeps every child’s measured heights non-decreasing with age
  (`monotone = TRUE`, default), so the observed height velocity is never
  negative. The true growth curves are always increasing and are
  checked. `monotone = FALSE` gives raw measurement error. The bundled
  data were regenerated.

### Parallel computing

- Bootstraps
  ([`wgh_rq()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_rq.md),
  [`wgh_lqmm()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_lqmm.md),
  [`wgh_sitar_ci()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_sitar_ci.md),
  [`wgh_scalar_quantiles()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_scalar_quantiles.md),
  [`wgh_mediation()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_mediation.md),
  [`wgh_link_outcome()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_link_outcome.md),
  [`wgh_cluster_stability()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cluster_neighbours.md)),
  the quantile grid of
  [`wgh_lqmm()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_lqmm.md)
  and the cross-validation folds of
  [`wgh_benchmark()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_benchmark.md),
  [`wgh_condref_cv()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_cv.md)
  and
  [`wgh_condref_compare()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_compare.md)
  run on parallel workers when a plan is set with
  [`wgh_parallel()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_parallel.md).
- Every task gets its own L’Ecuyer-CMRG random stream, so results are
  identical sequentially and in parallel, whatever the number of
  workers. Workers receive only the objects a task uses.
- [`wgh_parallel()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_parallel.md)
  validates all arguments before changing anything. New
  [`wgh_parallel_info()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_parallel_info.md).
  New vignette `parallel-computing`.

### New tools

- [`wgh_false_moves()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_false_moves.md):
  share of band changes caused by measurement error.
- [`wgh_quantile_forest()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_quantile_forest.md):
  quantile random forests, also available as a benchmark in
  `wgh_condref(forest = TRUE)`, `wgh_condref_cv(forest = TRUE)` and
  `predict(type = "forest")`.
- [`wgh_score_rows()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_score_rows.md),
  [`wgh_paired_scores()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_paired_scores.md)
  and
  [`wgh_condref_compare()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_compare.md):
  row-level scores and child-by-child paired comparisons of references
  with a child-level bootstrap.

### Robustness

- [`wgh_download()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_download.md)
  writes the verified file with an atomic rename, checks every file
  operation and never replaces an existing destination with an
  unverified file.
- New validation tests against published WHO and CDC values, the
  `anthro` and `anthroplus` packages, closed-form scores, simulations
  with a known truth and matrix exponentials of multistate intensities.
  The integration tier now runs all 14 flows, checks SITAR recovery of
  known timing and the model selection rule.

### Documentation

- The reproducing-the-program vignette runs and explains all 14 flows.
- Every precomputed vignette states that its results come from simulated
  data and gives the run settings.

## WeGrowHealthR 0.10.0

Revision after the author’s review and an external code audit.

### Names and data

- All function, data and preset names now use the `wgh` prefix, for
  example
  [`wgh_data()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_data.md),
  `wgh_like` and `wgh_targets`.
- Example data use a `site` column for the school site.
- No institution names, place names or other identifying information
  appear in the package outside the formal citations of the studies.
- Studies are cited formally everywhere.
  [`wgh_references()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_references.md)
  returns the full citation and DOI of every study a flow reproduces, in
  the order requested.

### Data contract and references

- [`wgh_data()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_data.md)
  computes age at measurement from the date of birth and the date of
  measurement (`dob`, `date`, `date_format`), fills missing recorded
  ages from dates, warns when recorded and date-based ages disagree, and
  accepts ages in years, months or days.
- CDC 2000 growth charts (`cdc_lms`) are available in
  [`wgh_reference()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_reference.md),
  [`wgh_zscore()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_zscore.md),
  [`wgh_add_zscores()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_add_zscores.md)
  and `wgh_classify(system = "cdc")`, together with custom LMS tables.
  `wgh_add_zscores(percentiles = TRUE)` adds percentiles. The provenance
  of the WHO and CDC tables is documented.

### Plots

- [`wgh_plot_growth_chart()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_plot_growth_chart.md)
  draws percentile or SD curves (`lines`) from the WHO, CDC or a custom
  reference, with optional bands, labels and several children.
- Every plot function and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method
  accepts the display options of
  [`wgh_plot_options()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_plot_options.md)
  (titles, labels, font size, legend, palette, point size, line width,
  transparency, intervals, facets and axis limits).
- [`wgh_plot_fan()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_plot_fan.md)
  opens the fan at the baseline measurement, overlays later measurements
  and the unconditional range, and no longer draws single-point lines.
  New
  [`wgh_condref_centile()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_condref_centile.md)
  and
  [`wgh_plot_condref_calibration()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_plot_condref_calibration.md).
- New
  [`wgh_plot_child_prediction()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_plot_child_prediction.md),
  [`wgh_benchmark_intervals()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_benchmark_intervals.md)
  and
  [`wgh_benchmark_shap()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_benchmark_shap.md)
  show and explain individual height predictions.

### Robustness

- Reports record the status of every model (`model_status`: ok, failed
  or skipped, with the reason and any warnings), print it and export it.
- Seeded functions restore the caller’s random number state. Subsampling
  in the flows takes a `seed` argument.
- [`wgh_config()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_config.md)
  validates setting names and values.
- [`wgh_parallel()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_parallel.md)
  gains `max_size` and restores `future.globals.maxSize`.
- [`wgh_download()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_download.md)
  writes atomically, verifies checksums and records provenance.
- [`wgh_fit_sitar()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_fit_sitar.md)
  limits the number of children by run mode (`max_children`).
- Every function that uses an optional package checks for it.
- Every exported function and dataset has examples.

### Documentation

- Vignettes were rewritten to explain code, options, outputs and next
  steps, and new study vignettes reproduce the tables and figures of
  each study: `trends-malnutrition`, `trajectories`, `growth-curves`,
  `growth-distributions`, `phenotypes-states` and `prediction`. The
  study vignettes are precomputed.
- The tutorial covers ages from dates, WHO and CDC references and growth
  chart options.

### Tests

- New tests for dates to age, CDC references, plot options, conditional
  reference calibration, transition counts, configuration checks, random
  number state, downloads, model status and legacy options, and an
  integration tier (`WGH_INTEGRATION=true`).

## WeGrowHealthR 0.9.0

First complete development version.
