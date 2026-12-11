## Update submission (1.1.0)

This is an update of WeGrowHealthR, which was accepted on CRAN as version
1.0.1. It adds:

* functions for monitoring individual growth (conditional SDS gain, thrive
  lines, adaptive growth charts and curve matching),
* multistate and hidden Markov models of weight-status transitions with
  age-varying rates, their summaries and checks, a landmark risk chart and a
  fifteenth study flow,
* a correction of WHO height-for-age and BMI-for-age z-scores within a week
  of the second birthday, where the length and height tables meet,
* two vignettes,
* updated citations for three studies that are now published or in press.

The bundled datasets `growdat` and `growdat2_mini` were rebuilt with the
corrected z-scores (48 values in total, measurements unchanged).

## Test environments and results

* Local, Ubuntu 24.04, R 4.3.3, `R CMD check --as-cran` (21 November
  2026): 0 errors, 0 warnings and no notes from the package. Rerun on 11
  December 2026 after the reference update: 0 errors, all tests passed. Examples with
  `--run-donttest` took 15 minutes in total, tests 36 seconds. The check
  machine could not install 'learnr' and 'targets', had no LaTeX
  'inconsolata' font, no 'tidy' and no time server, which gave notes and
  warnings about those tools only.
* win-builder, R devel: RESULT_WINDEVEL
* macOS builder, R release: RESULT_MAC
* GitHub Actions (Ubuntu R devel, release and oldrel-1, Windows and macOS
  release): RESULT_GHA

## Reverse dependencies

There are no reverse dependencies.

## Notes for the reviewer

* The CRAN review of version 1.0.1 asked for at most 2 cores in examples,
  vignettes and tests. This still holds: the new functions are sequential
  unless the user sets a plan with `wgh_parallel()` or `future::plan()`,
  and the new flow uses the package's parallel map, which defaults to 2
  workers.
* The new references in DESCRIPTION are given as authors (year)
  <doi:...>. Possibly misspelled words in DESCRIPTION are author surnames
  (Geraci, Shlomo, Buuren), the official spelling "SuperImposition" in the
  name of SITAR, "SHapley Additive exPlanations" and "SHAP", and the
  standard term "multistate".
* Examples that fit multistate models are in `\donttest{}`. The longest new
  example is the weight-transitions flow on 2,000 simulated children (about
  one minute). Its long tests are skipped on CRAN.
* Nine of the twelve vignettes are precomputed because their models take
  several minutes (one of them, on weight-status transitions, is new). The
  new vignette on growth monitoring runs live in a few seconds. The sources
  of the precomputed vignettes are kept in the package repository.
