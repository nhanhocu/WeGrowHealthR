## Monitoring individual growth: cohort z-scores, the correlation between
## ages, conditional SDS gain, thrive lines, the adaptive growth chart and
## curve matching (Book 1 Chapter 6, Book 2 Chapters 7, 15 and 16)

#' Cohort z-scores: standardise a reference z-score against your own cohort
#'
#' The monitoring formulas of [wgh_conditional_gain()] and
#' [wgh_thrive_lines()] assume z-scores with mean 0 and SD 1 at every age in
#' the population being monitored. A cohort that differs from the WHO
#' reference does not meet this, and its children then regress toward the
#' cohort's own mean rather than toward zero. `wgh_cohort_z_model()` smooths
#' the mean and SD of a reference z-score over age within each sex (natural
#' splines). The SD comes from the mean absolute residual times
#' \eqn{\sqrt{\pi/2}}, which equals the SD for normal values.
#' `wgh_cohort_z()` adds the standardised value (the cohort z-score, `cz`).
#' Because `cz` is a transformation of the reference z-score, it can always
#' be converted back to centimetres (Book 1 Chapter 6).
#'
#' @param x Growth data with `id` (or `pid`), `sex`, `age` and the z-score
#'   in `var`.
#' @param var Reference z-score to standardise (default `"haz"`).
#' @param df Degrees of freedom of the natural splines for the mean and SD.
#' @param model A `wgh_cz_model`. When `NULL`, it is fitted to `x`.
#' @param name Name of the new column.
#' @return `wgh_cohort_z_model()`: an object of class `wgh_cz_model`.
#'   `wgh_cohort_z()`: `x` with the new column and the model in attribute
#'   `"cz_model"`.
#' @references Cole TJ (1995) <doi:10.1136/adc.73.1.8>.
#' @seealso [wgh_age_correlation()], [wgh_monitor()]
#' @section Next steps:
#' Estimate how cohort z-scores at two ages correlate with
#' [wgh_age_correlation()], then judge each child's change with
#' [wgh_monitor()] or [wgh_thrive_lines()].
#' @examples
#' czm <- wgh_cohort_z_model(growdat)
#' czm
#' g <- wgh_cohort_z(growdat, czm)
#' c(mean = mean(g$cz), sd = sd(g$cz))
#' @export
wgh_cohort_z_model <- function(x, var = "haz", df = 4) {
  d <- as.data.frame(.gd(x, c("id", "age", "sex", var)))
  d <- d[!is.na(d[[var]]) & !is.na(d$age) & !is.na(d$sex), ]
  if (!is.numeric(df) || length(df) != 1 || df < 1) .stop("{.arg df} must be a single number of at least 1.")
  fits <- list()
  for (s in intersect(.sexes, as.character(unique(d$sex)))) {
    z <- d[d$sex == s, ]
    if (nrow(z) < 5 * (df + 1)) .stop("Too few {s} visits ({nrow(z)}) to smooth the mean and SD with {.arg df} = {df}.")
    z$y <- z[[var]]
    mu <- stats::lm(y ~ splines::ns(age, df = df), data = z)
    z$ad <- abs(stats::resid(mu))
    sdm <- stats::lm(ad ~ splines::ns(age, df = df), data = z)
    fits[[s]] <- list(mu = .strip_lm(mu), sd = .strip_lm(sdm), age_range = range(z$age), n = nrow(z))
  }
  structure(list(var = var, df = df, fits = fits), class = "wgh_cz_model")
}

#' @export
print.wgh_cz_model <- function(x, ...) {
  cli::cli_text("{.cls wgh_cz_model}: cohort standardisation of {.field {x$var}} (spline df {x$df})")
  for (s in names(x$fits)) {
    f <- x$fits[[s]]
    a <- seq(f$age_range[1], f$age_range[2], length.out = 4)
    cli::cli_text("  {s}: {f$n} visits, ages {round(f$age_range[1], 1)} to {round(f$age_range[2], 1)}; mean {paste(round(.cz_mean(x, a, s), 2), collapse = ', ')}; SD {paste(round(.cz_sd(x, a, s), 2), collapse = ', ')}")
  }
  invisible(x)
}

#' @rdname wgh_cohort_z_model
#' @export
wgh_cohort_z <- function(x, model = NULL, var = NULL, name = "cz") {
  model <- model %||% wgh_cohort_z_model(x, var = var %||% "haz")
  if (!inherits(model, "wgh_cz_model")) .stop("{.arg model} must come from {.fn wgh_cohort_z_model}.")
  var <- var %||% model$var
  d <- .gd(x, c("id", "age", "sex", var))
  d[[name]] <- (d[[var]] - .cz_mean(model, d$age, d$sex)) / .cz_sd(model, d$age, d$sex)
  out <- .regd(x, d)
  attr(out, "cz_model") <- model
  out
}

## Keep only what predict() needs from an lm fit, so models stay small
.strip_lm <- function(m) {
  m$model <- NULL; m$residuals <- NULL; m$fitted.values <- NULL; m$effects <- NULL
  m$qr$qr <- NULL
  attr(m$terms, ".Environment") <- baseenv()
  m
}
.lm_pred <- function(m, age) {
  X <- stats::model.matrix(stats::delete.response(m$terms), data.frame(age = age),
                           xlev = m$xlevels)
  drop(X %*% stats::coef(m))
}
.cz_mean <- function(model, age, sex) .cz_part(model, age, sex, "mu")
.cz_sd <- function(model, age, sex) .cz_part(model, age, sex, "sd") * sqrt(pi / 2)
.cz_part <- function(model, age, sex, part) {
  sex <- rep_len(as.character(.norm_sex(sex)), length(age))
  out <- rep(NA_real_, length(age))
  for (s in names(model$fits)) {
    i <- which(sex == s & !is.na(age))
    if (length(i)) out[i] <- .lm_pred(model$fits[[s]][[part]], age[i])
  }
  out
}

#' Correlation between z-scores at two ages
#'
#' Every monitoring tool needs the correlation between a child's z-scores at
#' two ages. It is highest for close measurements, falls as the interval
#' grows and dips around puberty. `wgh_age_correlation()` takes every pair of
#' visits from the same child (not only consecutive ones), computes the
#' correlation in cells of interval and mean age, and smooths the
#' Fisher-transformed correlations with a weighted regression on
#' \eqn{\log(\textrm{interval})} and a quadratic in mean age (Book 1 Chapter 6,
#' after Cole's model used by van Buuren 2023). `wgh_r_between()` returns the
#' fitted correlation for any pair of ages.
#'
#' @param x Growth data with `id`, `age` and `var`, usually the output of
#'   [wgh_cohort_z()].
#' @param var Z-score variable (default `"cz"`, falling back to `"haz"` when
#'   there is no `cz` column).
#' @param interval_breaks,age_breaks Cell boundaries in years. By default the
#'   mean-age cells are 1.5 years wide over the observed age range.
#' @param min_n Smallest number of pairs for a cell to enter the fit.
#' @param min_interval Pairs closer than this (years) are not used.
#' @return An object of class `wgh_r_model` with the fit and the observed
#'   cells (`$cells`).
#' @references van Buuren S (2023) <doi:10.1080/03014460.2023.2190619>.
#' @seealso [wgh_conditional_gain()], [wgh_thrive_lines()], [wgh_adaptive_chart()]
#' @examples
#' g <- wgh_cohort_z(growdat)
#' rm <- wgh_age_correlation(g)
#' rm
#' # One and six years apart in mid-childhood, and across puberty
#' round(wgh_r_between(rm, c(6, 6, 12), c(7, 12, 13)), 3)
#' @export
wgh_age_correlation <- function(x, var = NULL, interval_breaks = c(0.5, 1.5, 2.5, 3.5, 5, 8, 14),
                                age_breaks = NULL, min_n = 50, min_interval = 0.5) {
  dd <- .gd(x, c("id", "age"))
  var <- var %||% (if ("cz" %in% names(dd)) "cz" else "haz")
  .check_cols(dd, var, "wgh_age_correlation")
  d <- as.data.frame(dd[!is.na(dd[[var]]) & !is.na(dd$age), c("id", "age", var)])
  names(d)[3] <- "z"
  age_breaks <- age_breaks %||% seq(floor(min(d$age)), ceiling(max(d$age)) + 1.5, by = 1.5)
  p <- merge(d, stats::setNames(d, c("id", "age2", "z2")), by = "id")
  p <- p[p$age2 >= p$age + min_interval, ]
  if (!nrow(p)) .stop("No pairs of visits at least {min_interval} years apart.")
  p$interval <- p$age2 - p$age; p$mid_age <- (p$age + p$age2) / 2
  p$ib <- cut(p$interval, interval_breaks); p$ab <- cut(p$mid_age, age_breaks)
  p <- p[!is.na(p$ib) & !is.na(p$ab), ]
  cells <- .bind(lapply(split(p, list(p$ib, p$ab), drop = TRUE), function(z) {
    if (nrow(z) < min_n) return(NULL)
    tibble::tibble(interval_band = as.character(z$ib[1]), age_band = as.character(z$ab[1]), n = nrow(z),
                   r = stats::cor(z$z, z$z2), interval = mean(z$interval), mid_age = mean(z$mid_age))
  }))
  if (nrow(cells) < 4) .stop(c("Only {nrow(cells)} cell{?s} with at least {min_n} pairs.",
                               i = "Lower {.arg min_n} or widen the cells."))
  cells <- cells[cells$r > -0.99 & cells$r < 0.999, ]
  form <- if (length(unique(round(cells$mid_age))) >= 3) atanh(r) ~ log(interval) + mid_age + I(mid_age^2)
          else atanh(r) ~ log(interval)
  fit <- .strip_lm(stats::lm(form, data = cells, weights = cells$n))
  structure(list(fit = fit, cells = cells, var = var, age_range = range(d$age), n_pairs = nrow(p)),
            class = "wgh_r_model")
}

#' @export
print.wgh_r_model <- function(x, ...) {
  cli::cli_text("{.cls wgh_r_model}: correlation of {.field {x$var}} between ages, {nrow(x$cells)} cells from {x$n_pairs} visit pairs")
  a <- c(6, 9, 12, 15)
  a <- a[a >= x$age_range[1] & a + 1 <= x$age_range[2]]
  if (length(a)) cli::cli_text("  r one year apart at age {paste(a, collapse = ', ')}: {paste(sprintf('%.2f', wgh_r_between(x, a, a + 1)), collapse = ', ')}")
  invisible(x)
}

#' @rdname wgh_age_correlation
#' @param model A `wgh_r_model`.
#' @param age1,age2 Ages (recycled to a common length).
#' @export
wgh_r_between <- function(model, age1, age2) {
  if (!inherits(model, "wgh_r_model")) .stop("{.arg model} must come from {.fn wgh_age_correlation}.")
  n <- max(length(age1), length(age2))
  age1 <- rep_len(age1, n); age2 <- rep_len(age2, n)
  nd <- data.frame(interval = pmax(abs(age2 - age1), 0.25), mid_age = (age1 + age2) / 2)
  X <- stats::model.matrix(stats::delete.response(model$fit$terms), nd)
  r <- unname(tanh(drop(X %*% stats::coef(model$fit))))
  r <- pmin(pmax(r, 0), 0.999)
  r[abs(age2 - age1) < 1e-8] <- 1
  r
}

#' Conditional SDS gain
#'
#' The change that matters is the difference between where a child is and
#' where a child with the same starting point is expected to be, scaled by
#' how much that expectation varies:
#' \deqn{(z_2 - r z_1) / \sqrt{1 - r^2}.}
#' The result is itself a z-score. In a healthy population it has mean 0 and
#' SD 1 whatever the starting point, so a value below -1.645 means slower
#' growth than 95% of children who started in the same place. Unlike the
#' simple change \eqn{z_2 - z_1}, it is not correlated with the starting value,
#' so it is free of regression to the mean (Cole 1995).
#'
#' @param z1,z2 Z-scores at the first and second visit (on a scale with mean
#'   0 and SD 1 in the monitored population, see [wgh_cohort_z()]).
#' @param r Correlation between the two z-scores (from [wgh_r_between()]).
#' @return A numeric vector.
#' @references Cole TJ (1995) <doi:10.1136/adc.73.1.8>.
#' @examples
#' # A child who falls from +2 to +1.6 and one who falls from 0 to -0.4
#' wgh_conditional_gain(c(2, 0), c(1.6, -0.4), r = 0.9)
#' @export
wgh_conditional_gain <- function(z1, z2, r) {
  if (any(r < 0 | r >= 1, na.rm = TRUE)) .stop("{.arg r} must lie in [0, 1).")
  (z2 - r * z1) / sqrt(1 - r^2)
}

#' Monitor growth between consecutive visits
#'
#' Pairs each visit with the child's next visit and judges the change in
#' three ways: the simple change in cohort z-score, a centile-crossing rule
#' (a fall of more than `crossing` z-score units, two centile spaces of the
#' nine-centile chart by default) and the conditional SDS gain with its
#' flags. The cohort standardisation and the correlation model are fitted to
#' `x` unless supplied (Book 1 Chapter 6).
#'
#' @param x Growth data with `id`, `sex`, `age` and `var`.
#' @param var Reference z-score (default `"haz"`).
#' @param cz_model A [wgh_cohort_z_model()] or `NULL` to fit one. Use
#'   `cz_model = FALSE` to work on `var` directly (only when the population
#'   matches the reference).
#' @param r_model A [wgh_age_correlation()] model or `NULL` to fit one.
#' @param min_interval,max_interval Allowed interval between visits (years).
#' @param p Tail probability of the flags.
#' @param crossing Fall in z-score units that the crossing rule flags.
#' @return A tibble with one row per visit pair: `id`, `sex`, `age`,
#'   `age_next`, `interval`, `cz`, `cz_next`, `r`, `change`,
#'   `conditional_gain`, `flag_slow`, `flag_fast` and `flag_crossing`.
#'   Attribute `"calibration"` gives the mean and SD of the gain, the
#'   correlation of each change score with the start, and the flag rates.
#'   Attributes `"cz_model"` and `"r_model"` hold the models.
#' @seealso [wgh_thrive_lines()], [wgh_flag_rates()], [wgh_rtm()]
#' @examples
#' m <- wgh_monitor(growdat)
#' attr(m, "calibration")
#' table(crossing = m$flag_crossing, conditional = m$flag_slow)
#' @export
wgh_monitor <- function(x, var = "haz", cz_model = NULL, r_model = NULL, min_interval = 0.5,
                        max_interval = 1.5, p = 0.05, crossing = 2 * 0.67) {
  d <- .gd(x, c("id", "age", "sex", var))
  d <- d[!is.na(d[[var]]), ]
  if (isFALSE(cz_model)) {
    d$cz <- d[[var]]; cz_model <- NULL
  } else {
    cz_model <- cz_model %||% wgh_cohort_z_model(d, var = var)
    d <- wgh_cohort_z(d, cz_model, var = var)
  }
  r_model <- r_model %||% wgh_age_correlation(d, var = "cz")
  d <- as.data.frame(d[order(d$id, d$age), ])
  nx <- which(c(d$id[-1] == d$id[-nrow(d)], FALSE))
  out <- tibble::tibble(id = d$id[nx], sex = d$sex[nx], age = d$age[nx], age_next = d$age[nx + 1],
                        cz = d$cz[nx], cz_next = d$cz[nx + 1])
  out$interval <- out$age_next - out$age
  out <- out[out$interval >= min_interval & out$interval <= max_interval, ]
  out$r <- wgh_r_between(r_model, out$age, out$age_next)
  out$change <- out$cz_next - out$cz
  out$conditional_gain <- wgh_conditional_gain(out$cz, out$cz_next, out$r)
  out$flag_slow <- out$conditional_gain < stats::qnorm(p)
  out$flag_fast <- out$conditional_gain > stats::qnorm(1 - p)
  out$flag_crossing <- out$change < -crossing
  out <- out[, c("id", "sex", "age", "age_next", "interval", "cz", "cz_next", "r", "change",
                 "conditional_gain", "flag_slow", "flag_fast", "flag_crossing")]
  attr(out, "calibration") <- tibble::tibble(
    pairs = nrow(out), mean_gain = mean(out$conditional_gain), sd_gain = stats::sd(out$conditional_gain),
    cor_start_change = stats::cor(out$cz, out$change), cor_start_gain = stats::cor(out$cz, out$conditional_gain),
    pct_flag_slow = 100 * mean(out$flag_slow), pct_flag_fast = 100 * mean(out$flag_fast),
    pct_flag_crossing = 100 * mean(out$flag_crossing))
  attr(out, "cz_model") <- cz_model
  attr(out, "r_model") <- r_model
  out
}

#' Thrive lines
#'
#' Draws on the growth chart how far a child's measurement can fall (or
#' rise) before the change is slower (or faster) than that of a share `p` of
#' children who started at the same point. For a child measured at age
#' \eqn{t_0} with z-score \eqn{z_0}, the lower line at age \eqn{t} is
#' \deqn{r(t_0, t) z_0 + \Phi^{-1}(p) \sqrt{1 - r(t_0, t)^2},}
#' converted back to the reference z-score with the cohort mean and SD and
#' then to the measurement scale with the reference LMS values (Cole 1997,
#' Book 1 Chapter 6).
#'
#' @param age0,z0 Age and z-score of the starting measurement (cohort
#'   z-score when `cz_model` is given, reference z-score otherwise).
#' @param sex Sex of the child.
#' @param ages Ages at which to draw the lines.
#' @param r_model A [wgh_age_correlation()] model.
#' @param cz_model A [wgh_cohort_z_model()] or `NULL`.
#' @param p Tail probabilities, for example `c(0.05, 0.95)` for a lower and
#'   an upper line.
#' @param indicator,reference Passed to [wgh_reference()] to convert to cm
#'   (or kg, or kg/m2).
#' @return A tibble with `age`, `p`, `z_limit` (on the scale of `z0`),
#'   `reference_z` and `value` (measurement scale).
#' @references Cole TJ (1997) <doi:10.1016/S0140-6736(05)60886-0>.
#' @examples
#' g <- wgh_cohort_z(growdat)
#' rm <- wgh_age_correlation(g)
#' tl <- wgh_thrive_lines(age0 = 7, z0 = 0.5, sex = "Female", ages = seq(7, 10, by = 0.5),
#'                        r_model = rm, cz_model = attr(g, "cz_model"))
#' tl
#' @export
wgh_thrive_lines <- function(age0, z0, sex, ages, r_model, cz_model = NULL, p = 0.05,
                             indicator = "hfa", reference = "who") {
  if (length(age0) != 1 || length(z0) != 1 || length(sex) != 1) .stop("{.arg age0}, {.arg z0} and {.arg sex} must be single values.")
  ages <- ages[ages >= age0]
  grid <- expand.grid(age = ages, p = p)
  r <- wgh_r_between(r_model, age0, grid$age)
  grid$z_limit <- r * z0 + stats::qnorm(grid$p) * sqrt(1 - r^2)
  grid$reference_z <- if (is.null(cz_model)) grid$z_limit
                      else .cz_mean(cz_model, grid$age, sex) + .cz_sd(cz_model, grid$age, sex) * grid$z_limit
  lms <- wgh_reference(indicator, age = grid$age, sex = rep(sex, nrow(grid)), reference = reference)
  grid$value <- wgh_lms_value(grid$reference_z, lms$L, lms$M, lms$S)
  tibble::as_tibble(grid)
}

## Normal-theory conditional quantiles at target_age given z-scores at
## earlier ages (the adaptive chart, Book 2 Chapter 7)
.normal_cond_q <- function(hist_age, hist_z, target_age, r_model, taus) {
  k <- length(hist_age)
  ages <- c(hist_age, target_age)
  R <- outer(ages, ages, function(a, b) wgh_r_between(r_model, a, b))
  r12 <- R[seq_len(k), k + 1]
  Rk <- R[seq_len(k), seq_len(k), drop = FALSE] + diag(1e-6, k)
  w <- tryCatch(solve(Rk, r12), error = function(e) {
    ## fall back to the most recent visit when the correlations are inconsistent
    out <- rep(0, k); out[which.max(hist_age)] <- r12[which.max(hist_age)]; out
  })
  v <- max(1 - sum(w * r12), 1e-6)
  list(mean = sum(w * hist_z), sd = sqrt(v), q = sum(w * hist_z) + stats::qnorm(taus) * sqrt(v))
}

#' Adaptive growth chart for one child
#'
#' Generalises the conditional SDS gain to any number of earlier
#' measurements at exact ages. For each target age the expected z-score is
#' a weighted sum of the child's earlier z-scores, with weights from the
#' correlation model, and the conditional SD shrinks as more history is
#' used. The result is the child's personal reference band, which can be
#' drawn on a growth chart (van Buuren 2023, Book 1 Chapter 6 and Book 2
#' Chapter 7).
#'
#' @param history One child's visits with `age`, `sex` and the z-score:
#'   `cz` when `cz_model` is given (see [wgh_cohort_z()]), otherwise `var`.
#' @param target_ages Ages at which to predict.
#' @param r_model A [wgh_age_correlation()] model.
#' @param cz_model A [wgh_cohort_z_model()] or `NULL`.
#' @param taus Quantiles of the band.
#' @param var Reference z-score used when `cz_model` is `NULL`.
#' @param lag Only visits at least `lag` years before a target age are used.
#' @param max_visits Use at most this many of the most recent visits.
#' @param indicator,reference Passed to [wgh_reference()].
#' @return A tibble with `age`, `tau`, `z` (scale of the history),
#'   `reference_z`, `value`, `n_history` and `conditional_sd`.
#' @references van Buuren S (2023) <doi:10.1080/03014460.2023.2190619>.
#' @seealso [wgh_thrive_lines()], [wgh_curve_match()]
#' @examples
#' g <- wgh_cohort_z(growdat)
#' rm <- wgh_age_correlation(g)
#' kid <- g[g$pid == g$pid[which.max(table(g$pid)[g$pid])], ]
#' ac <- wgh_adaptive_chart(kid[kid$age < 9, ], target_ages = 9:11, r_model = rm,
#'                          cz_model = attr(g, "cz_model"))
#' ac[ac$tau == 0.5, ]
#' @export
wgh_adaptive_chart <- function(history, target_ages, r_model, cz_model = NULL,
                               taus = c(0.05, 0.25, 0.5, 0.75, 0.95), var = "haz", lag = 0,
                               max_visits = Inf, indicator = "hfa", reference = "who") {
  h <- as.data.frame(.gd(history, c("age", "sex")))
  zv <- if (is.null(cz_model)) var else "cz"
  .check_cols(h, zv, "wgh_adaptive_chart")
  if ("id" %in% names(h) && length(unique(h$id)) > 1) .stop("{.arg history} must hold the visits of one child.")
  h <- h[!is.na(h[[zv]]), ]
  h <- h[order(h$age), ]
  sex <- as.character(h$sex[1])
  out <- .bind(lapply(target_ages, function(ta) {
    hh <- h[h$age <= ta - lag + 1e-9 & h$age < ta, ]
    if (nrow(hh) > max_visits) hh <- utils::tail(hh, max_visits)
    if (!nrow(hh)) return(NULL)
    cq <- .normal_cond_q(hh$age, hh[[zv]], ta, r_model, taus)
    tibble::tibble(age = ta, tau = taus, z = cq$q, n_history = nrow(hh), conditional_sd = cq$sd)
  }))
  if (!nrow(out)) .stop("No visits before the target ages.")
  out$reference_z <- if (is.null(cz_model)) out$z else .cz_mean(cz_model, out$age, sex) + .cz_sd(cz_model, out$age, sex) * out$z
  lms <- wgh_reference(indicator, age = out$age, sex = rep(sex, nrow(out)), reference = reference)
  out$value <- wgh_lms_value(out$reference_z, lms$L, lms$M, lms$S)
  out[, c("age", "tau", "z", "reference_z", "value", "n_history", "conditional_sd")]
}

#' Curve matching: predicted quantiles from the most similar children
#'
#' For each child in `test`, finds the `k` children in `train` whose
#' matching variables are closest (Euclidean distance after dividing each
#' variable by `scale`) within the same groups `by`, and returns quantiles
#' of their outcomes. This is the curve matching benchmark of van Buuren
#' (2014), used in Book 2 Chapters 15 and 16 alongside the adaptive chart
#' and the conditional SDS gain.
#'
#' @param train,test Data frames.
#' @param outcome Outcome column in `train`.
#' @param match_on Columns to match on.
#' @param k Number of matched children.
#' @param scale Named numeric vector of divisors for `match_on`. By default
#'   the SD of each variable in `train`.
#' @param taus Quantiles to return.
#' @param by Grouping columns that must agree exactly (for example
#'   `c("sex", "target_age")`).
#' @return A matrix with one row per `test` row and one column per
#'   quantile (named `q0.050` and so on), ready for [wgh_score()].
#' @references van Buuren S (2014) <doi:10.1159/000365398>.
#' @examples
#' tr <- data.frame(sex = "Male", haz6 = rnorm(400), age6 = runif(400, 5.5, 6.5))
#' tr$haz12 <- 0.8 * tr$haz6 + rnorm(400, 0, 0.5)
#' te <- data.frame(sex = "Male", haz6 = c(-1, 0, 1.5), age6 = 6)
#' wgh_curve_match(tr, te, "haz12", c("haz6", "age6"), k = 50, by = "sex")
#' @export
wgh_curve_match <- function(train, test, outcome, match_on, k = 50, scale = NULL,
                            taus = c(0.05, 0.25, 0.5, 0.75, 0.95), by = NULL) {
  train <- as.data.frame(train); test <- as.data.frame(test)
  .check_cols(train, c(outcome, match_on, by), "wgh_curve_match")
  .check_cols(test, c(match_on, by), "wgh_curve_match")
  train <- train[stats::complete.cases(train[, c(outcome, match_on)]), , drop = FALSE]
  sc <- vapply(match_on, function(v) stats::sd(train[[v]]), numeric(1))
  if (!is.null(scale)) sc[names(scale)] <- scale
  sc[!is.finite(sc) | sc <= 0] <- 1
  key_tr <- if (length(by)) do.call(paste, c(train[by], sep = "\r")) else rep("", nrow(train))
  key_te <- if (length(by)) do.call(paste, c(test[by], sep = "\r")) else rep("", nrow(test))
  Xtr <- sweep(as.matrix(train[match_on]), 2, sc, "/")
  Xte <- sweep(as.matrix(test[match_on]), 2, sc, "/")
  out <- matrix(NA_real_, nrow(test), length(taus), dimnames = list(NULL, sprintf("q%.3f", taus)))
  for (i in seq_len(nrow(test))) {
    pool <- which(key_tr == key_te[i])
    if (!length(pool) || anyNA(Xte[i, ])) next
    dd <- sqrt(colSums((t(Xtr[pool, , drop = FALSE]) - Xte[i, ])^2))
    nn <- pool[order(dd)[seq_len(min(k, length(pool)))]]
    out[i, ] <- stats::quantile(train[[outcome]][nn], taus, names = FALSE)
  }
  out
}

#' False alarms of two monitoring rules in healthy children
#'
#' Simulates pairs of z-scores for children who are all growing normally,
#' with correlation `r` between the two true values and optional
#' measurement error, and reports how often a centile-crossing rule and a
#' conditional-gain rule flag them, by starting group. Every flag is a
#' false alarm. The conditional rule flags the share `p` in every group,
#' while the crossing rule misses short children and over-flags tall ones
#' (Book 1 Chapter 6).
#'
#' @param r Correlations between the two true z-scores.
#' @param n Children simulated for each value of `r`.
#' @param p Tail probability of the conditional rule.
#' @param crossing Fall (z-score units) that the crossing rule flags.
#' @param error_sd SD of measurement error added to both z-scores. The
#'   conditional rule then uses the correlation of the measured values.
#' @param seed Random seed (the caller's random state is restored).
#' @return A tibble of flag rates (percent) by `r` and starting group.
#' @examples
#' wgh_flag_rates(r = c(0.9, 0.6), n = 20000)
#' @export
wgh_flag_rates <- function(r = c(0.9, 0.8, 0.6), n = 1e5, p = 0.05, crossing = 2 * 0.67,
                           error_sd = 0, seed = 2026) {
  .local_seed(seed)
  .bind(lapply(r, function(rr) {
    t1 <- stats::rnorm(n); t2 <- rr * t1 + sqrt(1 - rr^2) * stats::rnorm(n)
    z1 <- (t1 + stats::rnorm(n, 0, error_sd)) / sqrt(1 + error_sd^2)
    z2 <- (t2 + stats::rnorm(n, 0, error_sd)) / sqrt(1 + error_sd^2)
    r_obs <- rr / (1 + error_sd^2)
    grp <- cut(z1, c(-Inf, -1, 0, 1, Inf), labels = c("below -1", "-1 to 0", "0 to 1", "above 1"))
    cr <- as.numeric(100 * tapply((z2 - z1) < -crossing, grp, mean))
    cg <- as.numeric(100 * tapply(wgh_conditional_gain(z1, z2, r_obs) < stats::qnorm(p), grp, mean))
    tibble::tibble(r = rr, error_sd = error_sd, start = factor(levels(grp), levels = levels(grp)),
                   crossing_rule_pct = cr, conditional_rule_pct = cg)
  }))
}
