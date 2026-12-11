# WeGrowHealthR 1.1.0

This release adds the methods of the revised books (individual growth
monitoring, from Chapter 6 of the first book and Chapters 7, 15 and 16 of
the advanced companion) and a fifteenth study flow, on weight-status
transitions.

## Monitoring individual growth (new)

* `wgh_cohort_z_model()` and `wgh_cohort_z()` standardise a reference
  z-score against the cohort itself (smoothed mean and SD by age within
  sex), so that monitoring formulas apply to a population that differs
  from the WHO reference. The result converts back to centimetres.
* `wgh_age_correlation()` estimates the correlation between z-scores at
  two ages from all pairs of visits, smoothed on the Fisher scale by
  interval and mean age, and `wgh_r_between()` returns it for any pair of
  ages.
* `wgh_conditional_gain()` computes the conditional SDS gain, and
  `wgh_monitor()` applies it to consecutive visit pairs with a calibration
  summary and flags from the conditional rule and a centile-crossing rule.
* `wgh_thrive_lines()` draws thrive lines on the measurement scale.
* `wgh_adaptive_chart()` gives a child's personal reference band from all
  earlier visits (the adaptive growth chart). With one earlier visit it
  reduces to the conditional SDS gain.
* `wgh_curve_match()` predicts quantiles from the most similar children
  (curve matching), in the format of `wgh_score()`.
* `wgh_flag_rates()` simulates the false alarms of the conditional and
  crossing rules in healthy children, optionally with measurement error.
* New vignette `vignette("monitoring")`.

## Weight-status transitions (new)

* `wgh_weight_states()` classifies visits into WHO 2007 BMI-for-age states
  (not overweight, overweight, obesity, optionally severe obesity).
* `wgh_confirm_states()` resets one-visit changes and drops unconfirmed
  final changes.
* `wgh_msm_age_bands()` applies a pre-specified rule that merges sparse age
  bands until each has enough moves of every type, and logs every merge.
* `wgh_msm_age()` fits multistate models on the age scale with rates that
  change between age bands, as observed states, as a hidden Markov model
  with misclassification between adjacent states, or with an absorbing
  state. Covariate effects can be shared within the upward and the
  downward direction. Convergence, the Hessian and the largest rate are
  recorded.
* `wgh_msm_probs()`, `wgh_weight_rates()` and `wgh_msm_years_in_state()`
  give transition probabilities, annual incidence and remission by age
  band, and expected years in each state, with intervals from draws of the
  parameter estimates. Probabilities are built from the fitted parameters
  and agree with `msm::pmatrix.msm()` to machine precision (tested).
  Years in each state integrate the probabilities from the starting age.
  This differs from `msm::totlos.msm()` with `fromt`, which assumes that
  the process starts at time 0 and, for models with age bands, does not
  carry the state distribution from one band to the next.
* `wgh_msm_gap_check()` compares observed and expected persistence over
  intervals of about one and about two years, a check for misclassification.
* `wgh_landmark_risk()` builds a landmark risk chart (risk of a state some
  years ahead by current age and z-score) with cross-validation by child,
  falling back to simpler models when the flexible one separates. It has a
  `plot()` method.
* `wgh_flow_weight_transitions()` reproduces the weight-status transitions
  study (Ho 2026, manuscript under review) in one call, optionally with
  pubertal phase from individual APHV. `wgh_references()` lists 15
  studies, and `wgh_use_pipeline()` adds the flow as a target.
* New vignette `vignette("weight-transitions")`.

## Corrections

* WHO height-for-age and BMI-for-age z-scores under five years now switch
  sharply from the length table to the height table at 731 days, as the
  WHO standard does. Before, ages within a week of the second birthday were
  interpolated across the step, which moved z-scores by up to 0.13. They
  now agree with 'anthro' to its two-decimal rounding. The simulation engine
  keeps the earlier smooth lookup for generating true growth, so a seed gives
  the same measurements as in 1.0.1. The bundled `growdat` and
  `growdat2_mini` were rebuilt: only the stored z-scores changed, in 28 and
  20 visits within days of the second or fifth birthday. The frozen growdat2
  cohort of `wgh_download()` is unchanged.
* `wgh_simulate()` gives a message when `years` starts before a site opens
  and `site_open` is not set, because those years then have no visits. The
  long-follow-up examples, tests and vignettes now set `site_open`, so their
  cohorts are followed for the 14 school years that the text describes. A
  new section of `?wgh_simulate` explains the setting.

## References

* `wgh_references()`, the flow reports, help pages, vignettes and the
  `source` column of `wgh_targets` now cite the published versions of three
  studies: the pubertal growth spurt study (Frontiers in Endocrinology
  2026;17:1965300), the BMI and height-for-age study (Scientific Reports, in
  press) and the malnutrition trends study (Journal of Preventive Medicine &
  Public Health 2027;60(2), in press). The two papers in press keep their
  preprint DOI until the journal DOI is issued.

# WeGrowHealthR 1.0.1

## Changes requested in the CRAN review

* `wgh_parallel()` now starts `getOption("mc.cores", 2L)` workers by
  default instead of all cores but one, so the package never uses more than
  two cores unless the user asks for more.
* The XGBoost data matrices and the random forest predictions now run on
  one thread, like the models themselves.
* The parallel computing vignette uses two workers throughout.
* The `Description` field of `DESCRIPTION` was rewritten as requested.

## Corrections

* `wgh_slopes()` failed with "dim(X) must have a positive length" when a
  bootstrap was run with a single quantile, because `apply()` dropped the
  dimensions of the replicate array. The draws are now built with
  `vapply()` and `matrix()`, and a test covers one quantile at one age.

## Checks, examples and pipeline

* The `\donttest` examples of the SITAR-based flows now use a small simulated
  cohort with 14 school years of follow-up, on which both SITAR models are
  well identified. On the short follow-up of `growdat2_mini` the girls' model
  was barely identifiable, so each of these examples took more than ten
  minutes. The SITAR examples fit 300 boys. The examples run with
  `--run-donttest` now take minutes instead of more than an hour.
* `wgh_use_pipeline()` names its targets after the studies
  (`secular_trends`, `spurt`, `height_prediction`, ...) and creates `dir`
  when it does not exist.
* The download test compares the downloaded data without the `provenance`
  attribute, which records the temporary file and time and so differs by
  design between two downloads.
* The `wgh_flextable()` example is in `\donttest{}`, because loading
  'flextable' the first time takes several seconds.

## Corrections

* The CRPS in `wgh_score()` and `wgh_score_rows()` is now the trapezoid-rule
  integral of the pinball loss over the quantile levels, with the loss taken
  to fall linearly to zero in the tails. Each quantile is weighted by the
  spacing of its neighbours. The earlier equal-weight mean underestimated the
  CRPS on unevenly spaced grids by about 30% for the default conditional
  reference grid. `wgh_condref_compare()`, `wgh_condref_cv()` and the
  conditional references flow use the corrected score. New tests compare it
  with the closed form on uneven grids and with forecasts of wrong tail
  behaviour.
* `wgh_paired_scores()` computes its p-value with the centred bootstrap,
  `(1 + #{|d* - mean(d*)| >= |d|}) / (B + 1)`. The interval remains the main
  result. A simulation test checks the size and power of the test.
* `wgh_download()` accepts the named value returned by `tools::md5sum()` and
  ignores case and spaces in `md5`. When the destination cannot be replaced
  in one rename, the old file is moved to a backup, the new file is moved in,
  and the backup is restored if that fails. New tests simulate failed renames
  and copies. `md5` defaults to `getOption("WeGrowHealthR.growdat2_md5")`.

## Simulation

* With `monotone = TRUE` (default), measured heights are now made
  non-decreasing by isotonic regression of each child's values (the closest
  non-decreasing sequence), instead of sorting them. Values change only where
  measurement error created a decrease, and no value moves to another visit.
  `monotone = FALSE` keeps raw measurement error and is documented as the
  choice for methods that must cope with negative observed increments.
* True heights are checked for monotonicity directly. If overrides make a
  true curve decrease, it is replaced by its running maximum and
  `velocity_true` set to 0 where it is flat, with a warning. Before, only the
  stored velocity was clipped.
* New tests compare both measurement modes: error mean and SD by age band,
  BMI distribution, observed velocity and height-for-age band transitions.
* The bundled datasets and the precomputed vignettes were regenerated.

## CRAN preparation

* Examples that need a suggested modelling package (46 help pages) now run
  only when that package is installed (`@examplesIf`), so the package checks
  cleanly without suggested packages. Tests and vignettes were already
  conditional. Checked in a library holding only the required packages.
* `DESCRIPTION` spells out the SITAR and SHAP acronyms, cites the SITAR and
  linear quantile mixed model papers with DOIs, and declares
  `Language: en-GB`.

## Further corrections and tests

* A `wgh_data` object now behaves like its data: `x$age`, `x$bmi <- ...`,
  `x[rows, ]` (returns a `wgh_data`), `x[rows, cols]` and `nrow(x)`. Before,
  `x[rows, ]` failed, so the README example did not run. See
  `?wgh_data_access`.
* `wgh_zscore()` and `wgh_reference()` return `NA` for negative ages (for
  example a date of birth entered after the measurement date). Before, the
  WHO 2006 table was extrapolated and gave impossible z-scores.
* New boundary tests: values exactly on a WHO cut-off, missing and
  out-of-range inputs, sex codes, mutually exclusive categories and the CDC
  percentile rules.
* A missing suggested package is now reported with the function that needs
  it.
* A test checks the frozen Book 2 cohort on the GitHub release: checksum,
  identical repeated downloads and rejection of a wrong checksum.
* README: what the optional packages are needed for, typical computing
  times by run mode, and the difference between software validation and
  clinical validation. `cran-comments.md` lists only observed check results.

## Release

* `wgh_download()` downloads the frozen Book 2 cohort from the GitHub
  release by default and verifies its checksum. It regenerates the cohort
  locally when offline.
* Repository, website and issue tracker links in `DESCRIPTION`, the README,
  `CITATION.cff` and `_pkgdown.yml`.
* The package is cited as software (`citation("WeGrowHealthR")`). Study
  papers are cited with `wgh_references()`. Shorter title for CRAN.
* GitHub Actions workflows for `R CMD check --as-cran` on Linux, Windows and
  macOS with all suggested packages, a weekly and pre-release integration
  workflow that runs all 14 flows on the three systems, and a pkgdown site.
* `CITATION.cff`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, issue templates
  and `cran-comments.md`.
* README wording on suggested packages and on the research program
  corrected.

# WeGrowHealthR 1.0.0

## Simulation

* `wgh_simulate()` keeps every child's measured heights non-decreasing with
  age (`monotone = TRUE`, default), so the observed height velocity is never
  negative. The true growth curves are always increasing and are checked.
  `monotone = FALSE` gives raw measurement error. The bundled data were
  regenerated.

## Parallel computing

* Bootstraps (`wgh_rq()`, `wgh_lqmm()`, `wgh_sitar_ci()`,
  `wgh_scalar_quantiles()`, `wgh_mediation()`, `wgh_link_outcome()`,
  `wgh_cluster_stability()`), the quantile grid of `wgh_lqmm()` and the
  cross-validation folds of `wgh_benchmark()`, `wgh_condref_cv()` and
  `wgh_condref_compare()` run on parallel workers when a plan is set with
  `wgh_parallel()`.
* Every task gets its own L'Ecuyer-CMRG random stream, so results are
  identical sequentially and in parallel, whatever the number of workers.
  Workers receive only the objects a task uses.
* `wgh_parallel()` validates all arguments before changing anything. New
  `wgh_parallel_info()`. New vignette `parallel-computing`.

## New tools

* `wgh_false_moves()`: share of band changes caused by measurement error.
* `wgh_quantile_forest()`: quantile random forests, also available as a
  benchmark in `wgh_condref(forest = TRUE)`, `wgh_condref_cv(forest = TRUE)`
  and `predict(type = "forest")`.
* `wgh_score_rows()`, `wgh_paired_scores()` and `wgh_condref_compare()`:
  row-level scores and child-by-child paired comparisons of references with
  a child-level bootstrap.

## Robustness

* `wgh_download()` writes the verified file with an atomic rename, checks
  every file operation and never replaces an existing destination with an
  unverified file.
* New validation tests against published WHO and CDC values, the `anthro`
  and `anthroplus` packages, closed-form scores, simulations with a known
  truth and matrix exponentials of multistate intensities. The integration
  tier now runs all 14 flows, checks SITAR recovery of known timing and the
  model selection rule.

## Documentation

* The reproducing-the-program vignette runs and explains all 14 flows.
* Every precomputed vignette states that its results come from simulated
  data and gives the run settings.

# WeGrowHealthR 0.10.0

Revision after the author's review and an external code audit.

## Names and data

* All function, data and preset names now use the `wgh` prefix, for example
  `wgh_data()`, `wgh_like` and `wgh_targets`.
* Example data use a `site` column for the school site.
* No institution names, place names or other identifying information appear
  in the package outside the formal citations of the studies.
* Studies are cited formally everywhere. `wgh_references()` returns the full
  citation and DOI of every study a flow reproduces, in the order requested.

## Data contract and references

* `wgh_data()` computes age at measurement from the date of birth and the
  date of measurement (`dob`, `date`, `date_format`), fills missing recorded
  ages from dates, warns when recorded and date-based ages disagree, and
  accepts ages in years, months or days.
* CDC 2000 growth charts (`cdc_lms`) are available in `wgh_reference()`,
  `wgh_zscore()`, `wgh_add_zscores()` and `wgh_classify(system = "cdc")`,
  together with custom LMS tables. `wgh_add_zscores(percentiles = TRUE)` adds
  percentiles. The provenance of the WHO and CDC tables is documented.

## Plots

* `wgh_plot_growth_chart()` draws percentile or SD curves (`lines`) from the
  WHO, CDC or a custom reference, with optional bands, labels and several
  children.
* Every plot function and `plot()` method accepts the display options of
  `wgh_plot_options()` (titles, labels, font size, legend, palette, point
  size, line width, transparency, intervals, facets and axis limits).
* `wgh_plot_fan()` opens the fan at the baseline measurement, overlays later
  measurements and the unconditional range, and no longer draws single-point
  lines. New `wgh_condref_centile()` and `wgh_plot_condref_calibration()`.
* New `wgh_plot_child_prediction()`, `wgh_benchmark_intervals()` and
  `wgh_benchmark_shap()` show and explain individual height predictions.

## Robustness

* Reports record the status of every model (`model_status`: ok, failed or
  skipped, with the reason and any warnings), print it and export it.
* Seeded functions restore the caller's random number state. Subsampling in
  the flows takes a `seed` argument.
* `wgh_config()` validates setting names and values.
* `wgh_parallel()` gains `max_size` and restores `future.globals.maxSize`.
* `wgh_download()` writes atomically, verifies checksums and records
  provenance.
* `wgh_fit_sitar()` limits the number of children by run mode
  (`max_children`).
* Every function that uses an optional package checks for it.
* Every exported function and dataset has examples.

## Documentation

* Vignettes were rewritten to explain code, options, outputs and next steps,
  and new study vignettes reproduce the tables and figures of each study:
  `trends-malnutrition`, `trajectories`, `growth-curves`,
  `growth-distributions`, `phenotypes-states` and `prediction`. The study
  vignettes are precomputed.
* The tutorial covers ages from dates, WHO and CDC references and growth
  chart options.

## Tests

* New tests for dates to age, CDC references, plot options, conditional
  reference calibration, transition counts, configuration checks, random
  number state, downloads, model status and legacy options, and an
  integration tier (`WGH_INTEGRATION=true`).

# WeGrowHealthR 0.9.0

First complete development version.
