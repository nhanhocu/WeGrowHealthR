## Weight-status transitions: age-varying multistate models with and without
## misclassification, derived probabilities with simulation intervals, model
## checks and a landmark risk chart (the weight-status transitions study,
## Ho 2026, manuscript under review)

.weight_labels <- c("Not overweight", "Overweight", "Obesity")

#' Weight states from BMI-for-age z-scores
#'
#' Classifies each visit by cut points on a z-score. The defaults give the
#' three WHO 2007 states used in the weight-status transitions study: not
#' overweight (BAZ of +1 or less, thinness included), overweight (above +1
#' to +2) and obesity (above +2). Add a cut at +3 for severe obesity.
#'
#' @param x Growth data.
#' @param var Z-score variable (default `"baz"`).
#' @param cuts Increasing cut points. A value above a cut point moves to the
#'   next state.
#' @param labels State labels, one more than `cuts`.
#' @return `x` with a factor `weight_state` and its integer code `state`.
#' @seealso [wgh_confirm_states()], [wgh_msm_age()]
#' @examples
#' ws <- wgh_weight_states(growdat)
#' table(ws$sex, ws$weight_state)
#' @export
wgh_weight_states <- function(x, var = "baz", cuts = c(1, 2), labels = NULL) {
  d <- .gd(x, c("id", "age", var))
  if (is.unsorted(cuts, strictly = TRUE)) .stop("{.arg cuts} must be strictly increasing.")
  labels <- labels %||% (if (length(cuts) == 2) .weight_labels
                         else if (length(cuts) == 3) c(.weight_labels, "Severe obesity")
                         else paste("State", seq_len(length(cuts) + 1)))
  if (length(labels) != length(cuts) + 1) .stop("{.arg labels} needs {length(cuts) + 1} values.")
  st <- 1L + rowSums(outer(d[[var]], cuts, ">"))
  d$state <- as.integer(st)
  d$weight_state <- factor(labels[d$state], levels = labels)
  .regd(x, d)
}

#' Confirmed states: remove single-visit changes
#'
#' A change of state that is reversed at the next visit is most often
#' measurement noise near a cut point. This rule resets such one-visit
#' changes to the previous state and drops a final change that cannot be
#' confirmed by a later visit, then keeps children with at least two
#' visits. Requiring the same state at two consecutive visits is easy to
#' apply to routine records and gave estimates close to a hidden Markov
#' model in the weight-status transitions study.
#'
#' @param x Data with `id`, `age` and `state`.
#' @return `x` with confirmed `state` (and `weight_state` when present).
#'   Attribute `"confirmation"` counts the reset and dropped visits.
#' @examples
#' ws <- wgh_weight_states(growdat[growdat$age >= 5, ])
#' cs <- wgh_confirm_states(ws)
#' attr(cs, "confirmation")
#' @export
wgh_confirm_states <- function(x) {
  d <- as.data.frame(.gd(x, c("id", "age", "state")))
  d <- d[!is.na(d$state), ]
  d <- d[order(d$id, d$age), ]
  same_prev <- c(FALSE, d$id[-1] == d$id[-nrow(d)])
  same_next <- c(d$id[-1] == d$id[-nrow(d)], FALSE)
  prev <- c(NA, d$state[-nrow(d)]); nxt <- c(d$state[-1], NA)
  blip <- same_prev & same_next & d$state != prev & nxt == prev
  blip[is.na(blip)] <- FALSE
  d$state[blip] <- prev[blip]
  prev2 <- c(NA, d$state[-nrow(d)])
  last_unconf <- same_prev & !same_next & d$state != prev2
  last_unconf[is.na(last_unconf)] <- FALSE
  d <- d[!last_unconf, ]
  nv <- table(d$id)
  d <- d[d$id %in% names(nv)[nv >= 2], ]
  if ("weight_state" %in% names(d) && is.factor(d$weight_state))
    d$weight_state <- factor(levels(d$weight_state)[d$state], levels = levels(d$weight_state))
  out <- .regd(x, d)
  attr(out, "confirmation") <- tibble::tibble(visits_reset = sum(blip), final_changes_dropped = sum(last_unconf),
                                              children = length(unique(d$id)), visits = nrow(d))
  out
}

## consecutive visit pairs within a child
.visit_pairs <- function(d, max_gap = Inf) {
  d <- d[order(d$id, d$age), ]
  i <- which(c(d$id[-1] == d$id[-nrow(d)], FALSE))
  p <- data.frame(id = d$id[i], age0 = d$age[i], age1 = d$age[i + 1], s0 = d$state[i], s1 = d$state[i + 1])
  for (v in intersect(c("sex", "site"), names(d))) p[[v]] <- d[[v]][i]
  p$gap <- p$age1 - p$age0
  p[p$gap <= max_gap, ]
}

.band_labels_cuts <- function(cuts, lo, hi) {
  b <- c(lo, cuts, hi)
  paste0(b[-length(b)], " to ", b[-1], " y")
}

#' Age bands for piecewise-constant transition rates
#'
#' A multistate model with rates that change at age cut points needs enough
#' observed moves of every type in every band. Starting from pre-specified
#' cut points, the band with the fewest moves of any type (in any group) is
#' merged with its smaller neighbour until every band has at least
#' `min_moves` upward and downward moves from each state, in every group.
#' The rule is fixed in advance and every merge is logged. In the
#' weight-status transitions study a threshold of 100 merged ages 11 to 18
#' years into one band and failed the model checks, while 30 kept all bands.
#'
#' @param x Data with `id`, `age` and `state` (and the `by` columns).
#' @param cuts Pre-specified cut points (years).
#' @param min_moves Smallest number of moves of each type per band and group.
#' @param by Groups that must each meet the rule (default `"sex"`).
#' @return A list with the final `cuts`, the `counts` of moves by band and
#'   group, and the `log` of merges.
#' @examples
#' ws <- wgh_weight_states(growdat[growdat$age >= 5, ])
#' gate <- wgh_msm_age_bands(ws, cuts = c(7, 9, 11, 13, 15), min_moves = 10)
#' gate$cuts
#' gate$log
#' @export
wgh_msm_age_bands <- function(x, cuts = c(7, 9, 11, 13, 15), min_moves = 30, by = "sex") {
  d <- as.data.frame(.gd(x, c("id", "age", "state", by)))
  p <- .visit_pairs(d[!is.na(d$state), ])
  K <- max(d$state, na.rm = TRUE)
  key <- if (length(by)) do.call(paste, c(p[by], sep = "/")) else rep("All", nrow(p))
  count_moves <- function(cc) {
    band <- findInterval(p$age0, cc) + 1
    nb <- length(cc) + 1
    .bind(lapply(sort(unique(key)), function(g) .bind(lapply(seq_len(nb), function(b) {
      z <- p[key == g & band == b, ]
      v <- c(stats::setNames(vapply(seq_len(K - 1), function(i) sum(z$s0 == i & z$s1 > i), numeric(1)), paste0("up_from_", seq_len(K - 1))),
             stats::setNames(vapply(2:K, function(i) sum(z$s0 == i & z$s1 < i), numeric(1)), paste0("down_from_", 2:K)))
      tibble::as_tibble(c(list(group = g, band = b), as.list(v), list(min_count = min(v))))
    }))))
  }
  lg <- list()
  repeat {
    cnt <- count_moves(cuts)
    worst <- vapply(split(cnt$min_count, cnt$band), min, numeric(1))
    lg[[length(lg) + 1]] <- tibble::tibble(cuts = paste(cuts, collapse = ", "), band_min = paste(worst, collapse = ", "))
    if (all(worst >= min_moves) || !length(cuts)) break
    b <- which.min(worst); nb <- length(cuts) + 1
    drop <- if (b == 1) 1 else if (b == nb) nb - 1 else if (worst[b - 1] <= worst[b + 1]) b - 1 else b
    cuts <- cuts[-drop]
  }
  lo <- floor(min(d$age)); hi <- ceiling(max(d$age))
  cnt$band <- .band_labels_cuts(cuts, lo, hi)[cnt$band]
  if (!all(worst >= min_moves)) .warn("Even a single band has fewer than {min_moves} moves of some type.")
  list(cuts = cuts, counts = cnt, log = .bind(lg))
}

#' Multistate model on the age scale with age-varying rates
#'
#' Fits a continuous-time Markov model to panel observations of ordered
#' states with age as the time scale (`msm`). Moves are allowed between
#' adjacent states. Transition rates are piecewise constant between the
#' `age_cuts`, so incidence and remission can change with age. Options give
#' the three models of the weight-status transitions study:
#'
#' * observed states (the default),
#' * a hidden Markov model in which each visit can be recorded one state
#'   above or below the true state (`misclassification = TRUE`), with the
#'   misclassification probabilities and the initial state distribution
#'   estimated (Jackson et al. 2003),
#' * an absorbing state (`absorbing = 3`) for the cumulative risk of first
#'   obesity. Follow-up then stops at the first visit in that state, and
#'   children who are in it at their first visit are left out, because
#'   they are not at risk of a first entry.
#'
#' Covariate effects can be shared by all upward moves and by all downward
#' moves (`constraint = "direction"`). Covariates are not centred, so the
#' baseline rates refer to covariate values of zero (reference levels for
#' factors). The objective is scaled by its value at the starting values,
#' and convergence, the Hessian and the largest rate are recorded.
#'
#' @param data Data with `id`, `age` and integer `state` (from
#'   [wgh_weight_states()], optionally [wgh_confirm_states()] and
#'   [wgh_msm_data()]).
#' @param age_cuts Cut points of the age bands (see [wgh_msm_age_bands()]).
#'   Cut points outside the observed ages are dropped.
#' @param misclassification Fit the hidden Markov version.
#' @param absorbing States that cannot be left.
#' @param covariates Covariate names.
#' @param constraint `"direction"` or `"none"`.
#' @param misclass Starting misclassification probability.
#' @param labels State labels (taken from a `weight_state` factor when
#'   present).
#' @param maxit Iteration limit of the optimiser.
#' @return An object of class `wgh_msm_age` (also `wgh_msm`) with the `msm`
#'   fit, the model data, `diagnostics` and, for the hidden Markov model,
#'   the estimated `misclassification` matrix.
#' @references Jackson CH (2011) <doi:10.18637/jss.v038.i08>.
#' @seealso [wgh_weight_rates()], [wgh_msm_probs()],
#'   [wgh_msm_years_in_state()], [wgh_msm_gap_check()]
#' @examples
#' \donttest{
#' if (requireNamespace("msm", quietly = TRUE)) {
#'   ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Male", ])
#'   md <- wgh_msm_data(ws)
#'   m0 <- wgh_msm_age(md, age_cuts = c(9, 12))
#'   m0
#'   wgh_weight_rates(m0, B = 50)
#' }
#' }
#' @export
wgh_msm_age <- function(data, age_cuts = NULL, misclassification = FALSE, absorbing = NULL,
                        covariates = NULL, constraint = c("direction", "none"), misclass = 0.03,
                        labels = NULL, maxit = 20000) {
  .need("msm")
  constraint <- match.arg(constraint)
  d <- as.data.frame(.gd(data, c("id", "age", "state")))
  if (is.null(labels) && "weight_state" %in% names(d) && is.factor(d$weight_state)) labels <- levels(d$weight_state)
  keep <- !is.na(d$state) & !is.na(d$age)
  for (v in covariates) keep <- keep & !is.na(d[[v]])
  d <- d[keep, ]
  d <- d[order(d$id, d$age), ]
  d <- d[!duplicated(paste(d$id, d$age)), ]
  if (length(absorbing)) {
    ## follow-up stops at the first visit in an absorbing state, and children
    ## who start in one are not at risk
    hit <- d$state %in% absorbing
    first_hit <- stats::ave(ifelse(hit, seq_along(hit), Inf), d$id, FUN = min)
    d <- d[seq_len(nrow(d)) <= first_hit, ]
    starts_abs <- d$id[!duplicated(d$id) & d$state %in% absorbing]
    d <- d[!d$id %in% starts_abs, ]
  }
  nv <- table(d$id); d <- d[d$id %in% names(nv)[nv >= 2], ]
  if (!nrow(d)) .stop("No child has two or more visits with a state.")
  K <- max(length(labels), max(d$state))
  labels <- labels %||% paste("State", seq_len(K))
  Q <- matrix(0, K, K)
  for (i in seq_len(K - 1)) { Q[i, i + 1] <- 0.1; Q[i + 1, i] <- 0.1 }
  for (a in absorbing) Q[a, ] <- 0
  diag(Q) <- -rowSums(Q)
  Qi <- msm::crudeinits.msm(state ~ age, subject = id, data = d, qmatrix = Q)
  off <- Q > 0
  Qi[off] <- pmax(Qi[off], 0.01); diag(Qi) <- 0; diag(Qi) <- -rowSums(Qi)
  rng <- range(d$age)
  pci <- sort(age_cuts[age_cuts > rng[1] + 0.1 & age_cuts < rng[2] - 0.1])
  if (!length(pci)) pci <- NULL
  cf <- if (length(covariates)) stats::as.formula(paste("~", paste(covariates, collapse = " + "))) else NULL
  cons <- NULL
  if (!is.null(cf) && constraint == "direction") {
    tr <- .msm_trans(Q)
    pat <- ifelse(tr$to > tr$from, 1L, 2L)
    mm <- colnames(stats::model.matrix(cf, d))[-1]
    cons <- stats::setNames(rep(list(pat), length(mm)), mm)
  }
  E <- ip <- NULL
  if (misclassification) {
    E <- matrix(0, K, K)
    for (i in seq_len(K - 1)) { E[i, i + 1] <- misclass; E[i + 1, i] <- misclass }
    first <- d$state[!duplicated(d$id)]
    ip <- as.numeric(table(factor(first, levels = seq_len(K)))) + 1
    ip <- ip / sum(ip)
  }
  call_msm <- function(...) msm::msm(state ~ age, subject = id, data = d, qmatrix = Qi, pci = pci, covariates = cf,
                                     constraint = cons, ematrix = E, initprobs = ip, est.initprobs = misclassification,
                                     center = FALSE, ...)
  f0 <- tryCatch(call_msm(fixedpars = TRUE), error = function(e) NULL)
  fns <- if (!is.null(f0) && is.finite(f0$minus2loglik)) f0$minus2loglik else 2 * nrow(d)
  rm(f0)
  warns <- character()
  t0 <- Sys.time()
  fit <- withCallingHandlers(call_msm(method = "BFGS", control = list(fnscale = fns, maxit = maxit)),
                             warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") })
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  obj <- structure(list(fit = fit, data = tibble::as_tibble(d[, unique(c("id", "age", "state", covariates, intersect(c("sex", "site"), names(d))))]),
                        K = K, labels = labels, age_cuts = pci, age_range = rng, absorbing = absorbing,
                        misclassification_model = misclassification, covariates = covariates, constraint = constraint,
                        transitions = "adjacent", age_origin = 0,
                        n_children = length(unique(d$id)), n_obs = nrow(d)),
                   class = c("wgh_msm_age", "wgh_msm"))
  qs <- .msm_qmats(obj)
  max_q <- max(vapply(qs$point, function(q) max(q[row(q) != col(q)]), numeric(1)))
  obj$diagnostics <- tibble::tibble(children = obj$n_children, visits = obj$n_obs, converged = fit$opt$convergence == 0,
                                    hessian_ok = isTRUE(fit$foundse), minus2loglik = fit$minus2loglik,
                                    n_par = length(fit$opt$par), aic = fit$minus2loglik + 2 * length(fit$opt$par),
                                    max_intensity = max_q, seconds = round(secs, 1),
                                    warnings = if (length(warns)) paste(unique(warns), collapse = " | ") else "")
  if (misclassification) {
    em <- tryCatch(msm::ematrix.msm(fit), error = function(e) NULL)
    if (!is.null(em)) {
      est <- unclass(if (is.list(em) && !is.null(em$estimates)) em$estimates else em)
      lo <- if (is.list(em) && !is.null(em$L)) unclass(em$L) else matrix(NA_real_, K, K)
      hi <- if (is.list(em) && !is.null(em$U)) unclass(em$U) else matrix(NA_real_, K, K)
      g <- expand.grid(true = seq_len(K), observed = seq_len(K))
      obj$misclassification <- tibble::tibble(true = factor(labels[g$true], levels = labels),
                                              observed = factor(labels[g$observed], levels = labels),
                                              est = est[cbind(g$true, g$observed)], lower = lo[cbind(g$true, g$observed)],
                                              upper = hi[cbind(g$true, g$observed)])
    }
  }
  if (!obj$diagnostics$converged) .warn("The multistate model did not converge. Inspect {.code $diagnostics}.")
  if (!obj$diagnostics$hessian_ok) .warn("Hessian not positive definite: confidence intervals are unavailable.")
  obj
}

#' @export
print.wgh_msm_age <- function(x, ...) {
  type <- if (isTRUE(x$misclassification_model)) "hidden Markov (misclassification)" else "observed states"
  cli::cli_text("{.cls wgh_msm_age}: {x$K} states, {type}, {x$n_obs} visits from {x$n_children} children")
  cli::cli_text("  Age cuts: {if (length(x$age_cuts)) paste(x$age_cuts, collapse = ', ') else 'none'}; absorbing: {if (length(x$absorbing)) paste(x$labels[x$absorbing], collapse = ', ') else 'none'}")
  dg <- x$diagnostics
  cli::cli_text("  Converged: {dg$converged}; Hessian: {dg$hessian_ok}; largest rate {round(dg$max_intensity, 2)} per year; {dg$seconds} s")
  invisible(x)
}

## allowed transitions in msm's (row-wise) order
.msm_trans <- function(Q) {
  idx <- which(Q > 0 & row(Q) != col(Q), arr.ind = TRUE)
  idx <- idx[order(idx[, 1], idx[, 2]), , drop = FALSE]
  data.frame(from = idx[, 1], to = idx[, 2])
}

## Baseline transition-intensity matrices for each age band, at the point
## estimate and for B draws from the asymptotic normal distribution of the
## estimates (the method of msm's pmatrix.msm intervals). Other covariates
## are held at zero.
.msm_qmats <- function(object, B = 0) {
  f <- object$fit
  pd <- f$paramdata
  imat <- f$qmodel$imatrix
  tr <- .msm_trans(imat)
  nq <- nrow(tr)
  covl <- f$qcmodel$covlabels %||% character()
  tp <- grep("^timeperiod", covl)
  nper <- length(tp) + 1
  build <- function(par) {
    base <- exp(par[pd$plabs == "qbase"])
    qc <- par[pd$plabs == "qcov"]
    beta <- if (length(qc)) matrix(qc, nrow = length(covl), ncol = nq, byrow = TRUE) else NULL
    lapply(seq_len(nper), function(k) {
      rate <- base
      if (k > 1) rate <- rate * exp(beta[tp[k - 1], ])
      Q <- matrix(0, nrow(imat), ncol(imat))
      Q[cbind(tr$from, tr$to)] <- rate
      diag(Q) <- -rowSums(Q)
      Q
    })
  }
  point <- build(pd$params)
  draws <- NULL
  if (B > 0 && isTRUE(f$foundse)) {
    sim <- .rmvn(B, pd$opt$par, f$covmat[pd$optpars, pd$optpars, drop = FALSE])
    full <- matrix(NA_real_, B, pd$npars)
    full[, pd$optpars] <- sim
    if (length(pd$fixedpars)) full[, pd$fixedpars] <- rep(pd$params[pd$fixedpars], each = B)
    if (length(pd$hmmpars)) full[, pd$hmmpars] <- 0
    full <- full[, !duplicated(abs(pd$constr)), drop = FALSE][, abs(pd$constr), drop = FALSE] *
      rep(sign(pd$constr), each = B)
    draws <- lapply(seq_len(B), function(b) build(full[b, ]))
  }
  list(point = point, draws = draws, cuts = object$age_cuts %||% numeric())
}

## multivariate normal draws via the eigen decomposition (semi-definite safe)
.rmvn <- function(n, mu, Sigma) {
  e <- eigen((Sigma + t(Sigma)) / 2, symmetric = TRUE)
  A <- e$vectors %*% diag(sqrt(pmax(e$values, 0)), length(mu))
  z <- matrix(stats::rnorm(n * length(mu)), n)
  sweep(z %*% t(A), 2, mu, "+")
}

## transition probability matrix from age t1 to t1 + t with piecewise-constant Q
.pw_pmatrix <- function(Qs, cuts, t1, t) {
  K <- nrow(Qs[[1]])
  P <- diag(K)
  a <- t1; end <- t1 + t
  while (a < end - 1e-10) {
    k <- findInterval(a + 1e-10, cuts) + 1
    nxt <- if (k <= length(cuts)) min(cuts[k], end) else end
    P <- P %*% msm::MatrixExp(Qs[[k]] * (nxt - a))
    a <- nxt
  }
  P
}

## point estimate and percentile interval of a statistic of the Q matrices
.msm_stat_ci <- function(object, stat, B, level = 0.95, seed = 2026) {
  .local_seed(seed)
  qs <- .msm_qmats(object, B = B)
  est <- stat(qs$point, qs$cuts)
  lo <- hi <- rep(NA_real_, length(est))
  if (!is.null(qs$draws)) {
    m <- vapply(qs$draws, function(q) stat(q, qs$cuts), numeric(length(est)))
    m <- matrix(m, nrow = length(est))
    a <- (1 - level) / 2
    lo <- apply(m, 1, stats::quantile, a, na.rm = TRUE)
    hi <- apply(m, 1, stats::quantile, 1 - a, na.rm = TRUE)
  }
  list(est = est, lower = unname(lo), upper = unname(hi))
}

#' Transition probabilities, rates and years in state from an age-scale model
#'
#' Summaries of a [wgh_msm_age()] model with intervals from `B` draws of the
#' parameter estimates from their asymptotic normal distribution, the method
#' that `msm` uses for [msm::pmatrix.msm()] intervals, extended here to sums
#' of probabilities and to time spent in each state:
#'
#' * `wgh_msm_probs()`: probability of each state `t` years after age `t1`,
#'   given the state at `t1`.
#' * `wgh_weight_rates()`: one-year probabilities of moving up from each
#'   state (incidence) and of moving down (remission) at the start of every
#'   age band.
#' * `wgh_msm_years_in_state()`: expected years spent in each state between
#'   two ages, by state at the first age.
#'
#' @param object A [wgh_msm_age()] model.
#' @param t1 Starting ages.
#' @param t Horizons (years).
#' @param B Number of draws for the intervals (default from the run mode,
#'   see [wgh_config()]). `B = 0` gives point estimates only.
#' @param level Interval level.
#' @param seed Random seed for the draws (the caller's state is restored).
#' @return Tibbles with `est`, `lower` and `upper`.
#' @examples
#' \donttest{
#' if (requireNamespace("msm", quietly = TRUE)) {
#'   ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Female", ])
#'   m0 <- wgh_msm_age(wgh_msm_data(ws), age_cuts = 10)
#'   wgh_msm_probs(m0, t1 = 7, t = 3, B = 50)
#'   wgh_msm_years_in_state(m0, from_age = 6, to_age = 12, B = 50)
#' }
#' }
#' @export
wgh_msm_probs <- function(object, t1, t = 1, B = NULL, level = 0.95, seed = 2026) {
  .check_msm_age(object)
  B <- B %||% wgh_opt("B")
  K <- object$K
  grid <- expand.grid(from = seq_len(K), to = seq_len(K), t = t, t1 = t1)
  stat <- function(Qs, cuts) {
    unlist(lapply(t1, function(a) unlist(lapply(t, function(h) as.vector(.pw_pmatrix(Qs, cuts, a, h))))))
  }
  ci <- .msm_stat_ci(object, stat, B, level, seed)
  tibble::tibble(t1 = grid$t1, t = grid$t, from = factor(object$labels[grid$from], levels = object$labels),
                 to = factor(object$labels[grid$to], levels = object$labels),
                 est = ci$est, lower = ci$lower, upper = ci$upper)
}

#' @rdname wgh_msm_probs
#' @export
wgh_weight_rates <- function(object, B = NULL, level = 0.95, seed = 2026) {
  .check_msm_age(object)
  B <- B %||% wgh_opt("B")
  K <- object$K; lab <- object$labels
  lo <- floor(object$age_range[1]); hi <- ceiling(object$age_range[2])
  starts <- c(lo, object$age_cuts)
  bands <- .band_labels_cuts(object$age_cuts, lo, hi)
  up <- seq_len(K - 1); up <- up[!up %in% object$absorbing]
  dn <- 2:K; dn <- dn[!dn %in% object$absorbing]
  qn <- c(paste("Incident", tolower(lab[up + 1])), paste("Remission from", tolower(lab[dn])))
  from <- c(up, dn)
  stat <- function(Qs, cuts) unlist(lapply(starts, function(a) {
    P <- .pw_pmatrix(Qs, cuts, a, 1)
    c(vapply(up, function(i) sum(P[i, (i + 1):K]), numeric(1)),
      vapply(dn, function(i) sum(P[i, 1:(i - 1)]), numeric(1)))
  }))
  ci <- .msm_stat_ci(object, stat, B, level, seed)
  tibble::tibble(band = factor(rep(bands, each = length(qn)), levels = bands), age_start = rep(starts, each = length(qn)),
                 quantity = factor(rep(qn, length(starts)), levels = qn),
                 from_state = factor(rep(lab[from], length(starts)), levels = lab),
                 est = ci$est, lower = ci$lower, upper = ci$upper)
}

#' @rdname wgh_msm_probs
#' @param from_age,to_age Window for the years in each state.
#' @param step Integration step (years).
#' @export
wgh_msm_years_in_state <- function(object, from_age, to_age, B = NULL, level = 0.95, seed = 2026, step = 0.05) {
  .check_msm_age(object)
  B <- B %||% wgh_opt("B")
  K <- object$K; lab <- object$labels
  u <- seq(from_age, to_age, by = step)
  if (u[length(u)] < to_age) u <- c(u, to_age)
  stat <- function(Qs, cuts) {
    P <- diag(K)
    tot <- matrix(0, K, K)
    prev <- P
    for (j in seq_along(u)[-1]) {
      P <- P %*% .pw_pmatrix(Qs, cuts, u[j - 1], u[j] - u[j - 1])
      tot <- tot + (prev + P) / 2 * (u[j] - u[j - 1])
      prev <- P
    }
    as.vector(tot)
  }
  ci <- .msm_stat_ci(object, stat, B, level, seed)
  g <- expand.grid(start = seq_len(K), state = seq_len(K))
  tibble::tibble(start_state = factor(lab[g$start], levels = lab), state = factor(lab[g$state], levels = lab),
                 from_age = from_age, to_age = to_age, years = ci$est, lower = ci$lower, upper = ci$upper)
}

.check_msm_age <- function(object) {
  if (!inherits(object, "wgh_msm_age")) .stop("{.arg object} must come from {.fn wgh_msm_age}.")
  .need("msm")
}

#' Check a multistate model against observed persistence by interval length
#'
#' A Markov model predicts that the share of intervals ending in the same
#' state falls as intervals lengthen. When single visits are misclassified,
#' observed persistence is lower than predicted over short intervals and
#' falls much less with a longer gap. This check compares observed and
#' expected persistence for intervals of about 1 year and about 2 years, by
#' age band and starting state (the fit check of the weight-status
#' transitions study).
#'
#' @param object A [wgh_msm_age()] model of observed states.
#' @param data Data with `id`, `age` and `state` (default: the model data).
#' @param split Intervals up to `split` years are "about 1 y", longer ones
#'   "about 2 y".
#' @param max_gap Longest interval used.
#' @return A tibble with `band`, `from_state`, `gap_group`, `pairs`,
#'   `observed`, `expected` and `difference`.
#' @examples
#' \donttest{
#' if (requireNamespace("msm", quietly = TRUE)) {
#'   ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Male", ])
#'   m0 <- wgh_msm_age(wgh_msm_data(ws), age_cuts = c(9, 12))
#'   wgh_msm_gap_check(m0)
#' }
#' }
#' @export
wgh_msm_gap_check <- function(object, data = NULL, split = 1.5, max_gap = 2.5) {
  .check_msm_age(object)
  d <- as.data.frame(.gd(data %||% object$data, c("id", "age", "state")))
  p <- .visit_pairs(d, max_gap = max_gap)
  qs <- .msm_qmats(object)
  p$a_r <- round(p$age0 * 4) / 4; p$g_r <- pmax(0.25, round(p$gap * 4) / 4)
  key <- paste(p$a_r, p$g_r)
  u <- !duplicated(key)
  pm <- lapply(which(u), function(i) .pw_pmatrix(qs$point, qs$cuts, p$a_r[i], p$g_r[i]))
  names(pm) <- key[u]
  p$expected <- vapply(seq_len(nrow(p)), function(i) pm[[key[i]]][p$s0[i], p$s0[i]], numeric(1))
  p$observed <- as.numeric(p$s1 == p$s0)
  lo <- floor(object$age_range[1]); hi <- ceiling(object$age_range[2])
  bl <- .band_labels_cuts(object$age_cuts, lo, hi)
  p$band <- factor(bl[findInterval(p$age0, object$age_cuts %||% numeric()) + 1], levels = bl)
  p$gap_group <- factor(ifelse(p$gap <= split, "about 1 y", "about 2 y"), levels = c("about 1 y", "about 2 y"))
  p$from_state <- factor(object$labels[p$s0], levels = object$labels)
  out <- .bind(lapply(split(p, list(p$band, p$from_state, p$gap_group), drop = TRUE), function(z)
    tibble::tibble(band = z$band[1], from_state = z$from_state[1], gap_group = z$gap_group[1], pairs = nrow(z),
                   observed = mean(z$observed), expected = mean(z$expected))))
  out$difference <- out$observed - out$expected
  out[order(out$from_state, out$band, out$gap_group), ]
}

## rank-based area under the ROC curve
.auc <- function(y, p) {
  ok <- !is.na(y) & !is.na(p); y <- y[ok]; p <- p[ok]
  n1 <- sum(y == 1); n0 <- sum(y == 0)
  if (!n1 || !n0) return(NA_real_)
  r <- rank(p)
  (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}

#' Landmark risk chart: risk of a state some years ahead
#'
#' For each child, takes the earliest visit in `age_range` that has a
#' follow-up visit `horizon` years later (within `tol`) and models the
#' outcome at follow-up (z-score above `cut`) by logistic regression on
#' natural splines of current age (3 df) and current z-score (4 df), their
#' interaction and the interval length (van Houwelingen 2007). If that
#' model does not converge (complete separation, which happens when the
#' current z-score almost determines the outcome), an additive model and
#' then a linear model are used, and `performance$model` says which. Performance
#' comes from cross-validation by child (AUC, calibration intercept and
#' slope, Brier score) and is compared with a model on the current state
#' only. The fitted risk over a grid of age and z-score is a chart that
#' school health staff can read directly.
#'
#' @param x Growth data with `id`, `sex`, `age` and `var`.
#' @param var Z-score variable.
#' @param cut Outcome: `var` above `cut` at follow-up.
#' @param state_cuts Cut points of the current state used by the
#'   state-only comparison model.
#' @param horizon,tol Follow-up interval (years) and accepted tolerance.
#' @param age_range Ages of the baseline visit.
#' @param folds Number of cross-validation folds.
#' @param z_grid Z-score values of the chart.
#' @param seed Random seed for the folds.
#' @return An object of class `wgh_landmark`: `performance`, `grid` and the
#'   fitted `models` by sex.
#' @references van Houwelingen HC (2007) <doi:10.1111/j.1467-9469.2006.00529.x>.
#' @examples
#' lm3 <- wgh_landmark_risk(growdat, horizon = 3)
#' lm3$performance
#' plot(lm3)
#' @export
wgh_landmark_risk <- function(x, var = "baz", cut = 2, state_cuts = c(1, 2), horizon = 3, tol = 0.5,
                              age_range = c(6, 14), folds = 5, z_grid = seq(-2, 3.5, by = 0.05), seed = 2026) {
  d <- as.data.frame(.gd(x, c("id", "sex", "age", var)))
  d <- d[!is.na(d[[var]]), c("id", "sex", "age", var)]
  names(d)[4] <- "z"
  p <- merge(d, stats::setNames(d[, c("id", "age", "z")], c("id", "age_f", "z_f")), by = "id")
  p$gap <- p$age_f - p$age
  p <- p[p$age >= age_range[1] & p$age <= age_range[2] & abs(p$gap - horizon) <= tol, ]
  p <- p[order(p$id, p$age, abs(p$gap - horizon)), ]
  p <- p[!duplicated(p$id), ]
  p$outcome <- as.integer(p$z_f > cut)
  p$state <- factor(1L + rowSums(outer(p$z, state_cuts, ">")))
  .local_seed(seed)
  res <- lapply(.sexes, function(sx) {
    z <- p[p$sex == sx, ]
    if (nrow(z) < 200 || sum(z$outcome) < 30 || sum(1 - z$outcome) < 30) {
      .skip(paste("Landmark model,", sx), "fewer than 200 children or 30 events")
      return(NULL)
    }
    f_state <- outcome ~ state * splines::ns(age, 3) + gap
    ## the flexible model separates when the z-score almost determines the
    ## outcome, so simpler forms are tried in turn
    forms <- list(interaction = outcome ~ splines::ns(age, 3) * splines::ns(z, 4) + gap,
                  additive = outcome ~ splines::ns(age, 3) + splines::ns(z, 4) + gap,
                  linear = outcome ~ age * z + gap)
    fit_ok <- function(m) isTRUE(m$converged) && !isTRUE(m$boundary) && all(abs(stats::coef(m)) < 30, na.rm = TRUE)
    chosen <- NULL
    for (nm in names(forms)) {
      m <- suppressWarnings(stats::glm(forms[[nm]], stats::binomial(), data = z))
      if (fit_ok(m)) { chosen <- nm; break }
    }
    if (is.null(chosen)) {
      .skip(paste("Landmark model,", sx), "no logistic model converged (complete separation)")
      return(NULL)
    }
    f_full <- forms[[chosen]]
    fold <- sample(rep(seq_len(folds), length.out = nrow(z)))
    z$p <- z$p_state <- NA_real_
    for (k in seq_len(folds)) {
      tr <- z[fold != k, ]; te <- fold == k
      m <- suppressWarnings(stats::glm(f_full, stats::binomial(), data = tr))
      ms <- suppressWarnings(stats::glm(f_state, stats::binomial(), data = droplevels(tr)))
      z$p[te] <- stats::predict(m, z[te, ], type = "response")
      z$p_state[te] <- tryCatch(stats::predict(ms, z[te, ], type = "response"), error = function(e) NA_real_)
    }
    lp <- stats::qlogis(pmin(pmax(z$p, 1e-6), 1 - 1e-6))
    perf <- tibble::tibble(sex = sx, children = nrow(z), events = sum(z$outcome), model = chosen, auc_cv = .auc(z$outcome, z$p),
                           auc_cv_state_only = .auc(z$outcome, z$p_state),
                           calibration_intercept = unname(stats::coef(stats::glm(z$outcome ~ offset(lp), stats::binomial()))[1]),
                           calibration_slope = unname(stats::coef(stats::glm(z$outcome ~ lp, stats::binomial()))[2]),
                           brier = mean((z$outcome - z$p)^2))
    m_all <- suppressWarnings(stats::glm(f_full, stats::binomial(), data = z))
    g <- expand.grid(age = seq(age_range[1], age_range[2], by = 0.25), z = z_grid, gap = horizon)
    g$risk <- stats::predict(m_all, g, type = "response")
    g$sex <- sx
    list(perf = perf, grid = tibble::as_tibble(g), model = m_all)
  })
  names(res) <- .sexes
  res <- Filter(Negate(is.null), res)
  if (!length(res)) .stop("Too few children with a visit {horizon} years later to fit the risk chart.")
  structure(list(performance = .bind(lapply(res, `[[`, "perf")), grid = .bind(lapply(res, `[[`, "grid")),
                 models = lapply(res, `[[`, "model"),
                 settings = list(var = var, cut = cut, horizon = horizon, tol = tol, age_range = age_range,
                                 state_cuts = state_cuts, folds = folds)),
            class = "wgh_landmark")
}

#' @export
print.wgh_landmark <- function(x, ...) {
  s <- x$settings
  cli::cli_text("{.cls wgh_landmark}: risk of {s$var} above {s$cut} about {s$horizon} years ahead, baseline ages {s$age_range[1]} to {s$age_range[2]}")
  print(x$performance)
  invisible(x)
}

#' @rdname wgh_landmark_risk
#' @param ... Ignored.
#' @export
plot.wgh_landmark <- function(x, ...) {
  s <- x$settings
  g <- x$grid
  g$sex <- factor(g$sex, levels = .sexes)
  ggplot2::ggplot(g, ggplot2::aes(.data$age, .data$z, fill = .data$risk)) +
    ggplot2::geom_raster(interpolate = TRUE) +
    ggplot2::geom_contour(ggplot2::aes(x = .data$age, y = .data$z, z = .data$risk), inherit.aes = FALSE,
                          breaks = c(0.10, 0.25, 0.50, 0.75), colour = "white", linewidth = 0.3) +
    ggplot2::geom_hline(yintercept = s$state_cuts, linetype = "dashed", colour = "grey20", linewidth = 0.3) +
    ggplot2::facet_wrap(~sex) +
    ggplot2::scale_fill_viridis_c(option = "magma", limits = c(0, 1), labels = function(v) paste0(round(100 * v), "%"),
                                  name = paste0("Risk ", s$horizon, " y later")) +
    theme_wgh(legend = "bottom") +
    ggplot2::labs(x = "Current age (years)", y = paste("Current", .axis_label(s$var)))
}
