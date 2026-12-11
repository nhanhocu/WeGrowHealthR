## Flow for the weight-status transitions study (Ho 2026, manuscript under review)

#' Flow: incidence, persistence and remission of overweight and obesity (Ho 2026, manuscript under review)
#'
#' Reproduces the structure of the weight-status transitions study: three
#' WHO 2007 BMI-for-age states (not overweight, overweight, obesity),
#' sex-specific continuous-time multistate models on the age scale with
#' rates that change between age bands, with and without misclassification
#' between adjacent states, and the quantities a school health program
#' needs:
#'
#' * cohort description (`table1`), observed state pairs and crude rates,
#' * the age-band rule ([wgh_msm_age_bands()]) and its log,
#' * annual incidence and remission by age band from the observed-state
#'   model and the hidden Markov model ([wgh_weight_rates()]),
#' * probabilities of each state 3 and 5 years after ages 7, 10 and 13
#'   ([wgh_msm_probs()]) and expected years in each state from 6 to 15
#'   years ([wgh_msm_years_in_state()]) from the headline model,
#' * the cumulative risk of first obesity from confirmed states with obesity
#'   absorbing ([wgh_confirm_states()]),
#' * hazard ratios for moving up and down, shared within each direction,
#'   for site, height-for-age, position within the weight band and calendar
#'   year,
#' * the estimated misclassification matrix and the fit check by interval
#'   length ([wgh_msm_gap_check()]),
#' * a landmark risk chart for obesity about 3 years ahead
#'   ([wgh_landmark_risk()]),
#' * optionally, the effect of pubertal phase (time from each child's own
#'   APHV) on moving up and down within the same age bands.
#'
#' The hidden Markov model is the slowest step. It is fitted to at most
#' `subsample` children per sex (see [wgh_config()]), which is 500 per sex
#' in `"dev"` mode. The headline model is the hidden Markov model when it
#' converged with standard errors, otherwise the observed-state model. A
#' hidden Markov model without standard errors is not summarised in the
#' tables and figures, and the model status says why.
#'
#' @param x Growth data with `id`, `sex`, `age` and `baz` (or `bmi`), and
#'   optionally `site`, `year` and `haz`. When `NULL`, a simulated
#'   `wgh_like` cohort is generated.
#' @param mode Run mode (see [wgh_config()]). `NULL` keeps the current mode.
#' @param age_cuts Pre-specified cut points of the age bands.
#' @param min_moves Moves of each type needed per band and sex.
#' @param misclassification Fit the hidden Markov model.
#' @param covariates Fit the covariate model.
#' @param aphv Optional individual ages at peak height velocity: a data
#'   frame with `id` and `aphv`, or a report from
#'   [wgh_flow_pubertal_spurt()].
#' @param horizon Years ahead for the risk chart.
#' @return A [wgh_report].
#' @examplesIf rlang::is_installed("msm")
#' \donttest{
#' # Two thousand simulated children and no hidden Markov model keep the
#' # example to about a minute
#' v <- wgh_simulate(2000, seed = 4)$visits
#' rep <- wgh_flow_weight_transitions(v, mode = "dev", misclassification = FALSE,
#'                                    covariates = FALSE, min_moves = 10)
#' rep
#' rep$tables$annual_rates
#' plot(rep, "fig_annual_rates")
#' }
#' @export
wgh_flow_weight_transitions <- function(x = NULL, mode = NULL, age_cuts = c(7, 9, 11, 13, 15), min_moves = 30,
                                        misclassification = TRUE, covariates = TRUE, aphv = NULL, horizon = 3) {
  .need("msm")
  old <- .with_mode(mode); on.exit(.restore_mode(old), add = TRUE)
  fd <- .flow_data(x); d <- fd$data
  if (!"baz" %in% names(d)) d <- .gd(wgh_add_zscores(d))
  if (!"site" %in% names(d)) d$site <- "All"
  d$site <- factor(d$site)
  if ("haz" %in% names(d)) d$haz[!is.na(d$haz) & abs(d$haz) >= 6] <- NA
  fl <- wgh_sample_flow(d,
                        "Age above 5 to 18 years" = ~ age > 5 & age <= 18,
                        "Plausible BAZ (-5 to 5)" = ~ !is.na(baz) & baz >= -5 & baz <= 5,
                        "Visits at least 0.25 years apart" = function(z) wgh_dedup_visits(z, min_gap = 0.25),
                        "At least 2 visits" = wgh_min_visits(2))
  st <- wgh_weight_states(fl$data)
  st <- as.data.frame(st[order(st$id, st$age), ])
  lab <- levels(st$weight_state)
  B <- wgh_opt("B")

  ## covariates of the covariate model
  if ("haz" %in% names(st)) st$haz_std <- stats::ave(st$haz, st$sex, FUN = function(v) (v - mean(v, na.rm = TRUE)) / stats::sd(v, na.rm = TRUE))
  st$baz_c <- stats::ave(st$baz, st$sex, st$state, FUN = function(v) if (length(v) > 1 && stats::sd(v) > 0) (v - mean(v)) / stats::sd(v) else 0)
  if ("year" %in% names(st)) st$year_c <- as.numeric(st$year) - 2022

  ## ---- description ----------------------------------------------------------
  tabs <- list()
  pairs <- .visit_pairs(st)
  tabs$table1 <- .weight_table1(st, pairs, lab)
  pt <- as.data.frame(table(sex = pairs$sex, from = factor(lab[pairs$s0], levels = lab), to = factor(lab[pairs$s1], levels = lab)))
  pt$row_pct <- 100 * pt$Freq / stats::ave(pt$Freq, pt$sex, pt$from, FUN = sum)
  tabs$observed_pairs <- tibble::as_tibble(pt)
  cp <- pairs[pairs$gap <= 2.5, ]
  cp$band <- findInterval(cp$age0, age_cuts) + 1
  tabs$crude_rates <- .bind(lapply(split(cp, list(cp$sex, cp$band, cp$s0), drop = TRUE), function(z) tibble::tibble(
    sex = as.character(z$sex[1]), band = .band_labels_cuts(age_cuts, 5, 18)[z$band[1]], from_state = lab[z$s0[1]],
    intervals = nrow(z), child_years = sum(z$gap), up_per_100cy = 100 * sum(z$s1 > z$s0) / sum(z$gap),
    down_per_100cy = 100 * sum(z$s1 < z$s0) / sum(z$gap))))

  ## ---- age bands ------------------------------------------------------------
  gate <- wgh_msm_age_bands(st, cuts = age_cuts, min_moves = min_moves)
  cuts <- gate$cuts
  tabs$band_gate <- gate$counts; tabs$band_gate_log <- gate$log
  .status_add("Age-band rule", "ok", paste0("final cuts: ", if (length(cuts)) paste(cuts, collapse = ", ") else "none"))

  ## ---- model specifications and fits ---------------------------------------
  cov_terms <- intersect(c(if (nlevels(droplevels(st$site)) > 1) "site", "haz_std", "baz_c", "year_c"), names(st))
  n_hmm <- ceiling(wgh_opt("subsample") / 2)
  specs <- list()
  for (sx in .sexes) {
    ds <- st[st$sex == sx, ]
    if (length(unique(ds$id)) < 50) { .skip(paste("Models,", sx), "fewer than 50 children"); next }
    specs[[paste0("M0_", sx)]] <- list(data = ds, age_cuts = cuts, labels = lab)
    specs[[paste0("M3c_", sx)]] <- list(data = wgh_confirm_states(ds), age_cuts = cuts, labels = lab, absorbing = length(lab))
    if (covariates && length(cov_terms)) {
      dc <- ds; dc$site <- droplevels(dc$site)
      ct <- cov_terms[vapply(cov_terms, function(v) length(unique(stats::na.omit(dc[[v]]))) > 1, logical(1))]
      if (length(ct)) specs[[paste0("M1_", sx)]] <- list(data = dc, age_cuts = cuts, labels = lab, covariates = ct)
    }
    if (misclassification) {
      ids <- unique(ds$id)
      dh <- if (is.finite(n_hmm) && length(ids) > n_hmm) ds[ds$id %in% .sample_ids(ids, n_hmm, 2026), ] else ds
      specs[[paste0("M2_", sx)]] <- list(data = dh, age_cuts = cuts, labels = lab, misclassification = TRUE)
    }
    if (!is.null(aphv)) {
      dp <- .add_pubertal_phase(ds, aphv)
      if (!is.null(dp) && length(unique(dp$phase)) == 3 && length(unique(dp$id)) >= 100)
        specs[[paste0("P0_", sx)]] <- list(data = dp, age_cuts = cuts, labels = lab, covariates = "phase")
      else .skip(paste("Pubertal phase model,", sx), "too few children with APHV in all three phases")
    }
  }
  if (!length(specs)) .stop("Too few children to fit any model.")
  ## slowest first, so a parallel plan balances the work
  specs <- specs[order(-match(sub("_.*", "", names(specs)), c("M2", "M1", "P0", "M3c", "M0")))]
  fits <- .wgh_map(specs, function(sp) tryCatch(suppressWarnings(do.call(wgh_msm_age, sp)),
                                                error = function(e) structure(list(message = conditionMessage(e)), class = "wgh_error")),
                   seed = 2026, packages = "msm")
  names(fits) <- names(specs)
  for (nm in names(fits)) {
    f <- fits[[nm]]
    if (.is_err(f)) .status_add(paste("Multistate model", nm), "failed", f$message)
    else .status_add(paste("Multistate model", nm), if (isTRUE(f$diagnostics$converged)) "ok" else "failed",
                     paste0(if (!isTRUE(f$diagnostics$hessian_ok)) "no standard errors; " else "",
                            if (nzchar(f$diagnostics$warnings)) paste("warning:", f$diagnostics$warnings) else ""))
  }
  ok <- function(nm) !is.null(fits[[nm]]) && !.is_err(fits[[nm]])
  okse <- function(nm) ok(nm) && isTRUE(fits[[nm]]$diagnostics$hessian_ok)
  tabs$model_diagnostics <- .bind(lapply(names(fits)[vapply(names(fits), ok, logical(1))], function(nm)
    dplyr::bind_cols(tibble::tibble(model = sub("_.*", "", nm), sex = sub("^[^_]*_", "", nm)), fits[[nm]]$diagnostics)))

  ## ---- derived quantities ---------------------------------------------------
  head_model <- if (misclassification && all(vapply(paste0("M2_", .sexes), okse, logical(1)))) "M2" else "M0"
  if (misclassification && head_model == "M0") .status_add("Headline model", "skipped", "hidden Markov model unavailable, observed-state model used")
  per_sex <- function(model, f) .bind(lapply(.sexes, function(sx) {
    nm <- paste0(model, "_", sx)
    ## a hidden Markov model without standard errors is not identified well
    ## enough to report, so it is left out of the tables and figures
    if (!ok(nm) || (model == "M2" && !okse(nm))) return(NULL)
    r <- .try(f(fits[[nm]]), label = paste(model, sx, "summary"))
    if (.is_err(r)) return(NULL)
    dplyr::bind_cols(tibble::tibble(model = rep(model, nrow(r)), sex = rep(sx, nrow(r))), r)
  }))
  tabs$annual_rates <- .bind(list(per_sex("M0", function(m) wgh_weight_rates(m, B = B)),
                                  if (misclassification) per_sex("M2", function(m) wgh_weight_rates(m, B = B))))
  rng <- range(st$age)
  t1 <- c(7, 10, 13); t1 <- t1[t1 + 3 <= rng[2]]
  tabs$state_probabilities <- per_sex(head_model, function(m) wgh_msm_probs(m, t1 = t1, t = c(3, 5), B = B))
  tl_from <- max(6, ceiling(rng[1])); tl_to <- min(15, floor(rng[2]))
  tabs$years_in_state <- per_sex(head_model, function(m) wgh_msm_years_in_state(m, tl_from, tl_to, B = B))
  first_to <- min(15, floor(rng[2]))
  tabs$first_obesity <- per_sex("M3c", function(m) {
    pr <- wgh_msm_probs(m, t1 = c(6, 10)[c(6, 10) < first_to], t = seq_len(first_to - 6), B = B)
    pr <- pr[pr$to == lab[length(lab)] & pr$from != lab[length(lab)] & pr$t1 + pr$t <= first_to, ]
    pr$age <- pr$t1 + pr$t
    z0 <- pr[pr$t == 1, ]
    z0$t <- 0; z0$age <- z0$t1; z0$est <- 0; z0$lower <- 0; z0$upper <- 0
    pr <- rbind(z0, pr)
    pr[order(pr$t1, pr$from, pr$age), ]
  })
  if (covariates) tabs$hazard_ratios <- .bind(list(.msm_hr_table(fits, "M1", lab), if (!is.null(aphv)) .msm_hr_table(fits, "P0", lab)))
  if (misclassification) tabs$misclassification <- per_sex("M2", function(m) m$misclassification %||% tibble::tibble())
  tabs$gap_check <- per_sex("M0", function(m) wgh_msm_gap_check(m))

  ## ---- risk chart -----------------------------------------------------------
  lmk <- .try(wgh_landmark_risk(st, var = "baz", cut = 2, horizon = horizon), label = "Landmark risk chart")
  if (!.is_err(lmk)) tabs$risk_chart_performance <- lmk$performance

  ## ---- figures --------------------------------------------------------------
  figs <- list()
  ar <- tabs$annual_rates
  if (nrow(ar)) {
    b <- c(floor(rng[1]), cuts, ceiling(rng[2]))
    ar$x <- (b[-length(b)] + b[-1])[as.integer(ar$band)] / 2
    ar$model_lab <- factor(c(M0 = "Observed states", M2 = "Corrected for misclassification")[ar$model],
                           levels = c("Observed states", "Corrected for misclassification"))
    ar$grp <- paste(ar$sex, ar$model)
    pd <- ggplot2::position_dodge(width = if (length(cuts)) 0.4 else 0.3)
    p <- ggplot2::ggplot(ar, ggplot2::aes(.data$x, .data$est, colour = .data$sex, shape = .data$model_lab, group = .data$grp)) +
      ggplot2::geom_pointrange(ggplot2::aes(ymin = .data$lower, ymax = .data$upper), position = pd, size = 0.3, na.rm = TRUE)
    if (length(cuts)) p <- p + ggplot2::geom_line(ggplot2::aes(linetype = .data$model_lab), position = pd, linewidth = 0.5)
    figs$fig_annual_rates <- p +
      ggplot2::facet_wrap(~quantity, scales = "free_y") +
      ggplot2::scale_x_continuous(breaks = sort(unique(ar$x)), labels = levels(droplevels(ar$band))) +
      ggplot2::scale_y_continuous(labels = function(v) paste0(round(100 * v), "%"), limits = c(0, NA)) +
      ggplot2::scale_colour_manual(values = wgh_palette("sex"), name = NULL) +
      ggplot2::scale_shape_manual(values = c("Observed states" = 1, "Corrected for misclassification" = 16), name = NULL) +
      ggplot2::scale_linetype_manual(values = c("Observed states" = "22", "Corrected for misclassification" = "solid"), name = NULL) +
      theme_wgh() + ggplot2::labs(x = "Age band", y = "Probability within one year")
  }
  ys <- tabs$years_in_state
  if (!is.null(ys) && nrow(ys)) {
    ys$start_lab <- factor(paste("At", tl_from, "y:", tolower(ys$start_state)), levels = paste("At", tl_from, "y:", tolower(lab)))
    ys$state <- factor(ys$state, levels = rev(lab))
    figs$fig_years_in_state <- ggplot2::ggplot(ys, ggplot2::aes(.data$sex, .data$years, fill = .data$state)) +
      ggplot2::geom_col(width = 0.7) + ggplot2::facet_wrap(~start_lab) +
      ggplot2::scale_fill_manual(values = stats::setNames(c("#009E73", "#E69F00", "#D55E00", "#CC79A7")[seq_along(lab)], lab), breaks = lab, name = NULL) +
      theme_wgh() + ggplot2::labs(x = NULL, y = paste0("Expected years, ", tl_from, " to ", tl_to, " y"),
                                  caption = paste0("Model: ", if (head_model == "M2") "corrected for misclassification" else "observed states"))
  }
  fo <- tabs$first_obesity
  if (!is.null(fo) && nrow(fo)) {
    fo <- fo[fo$t1 == min(fo$t1), ]
    fo$start_lab <- paste("At", fo$t1, "y:", tolower(fo$from))
    figs$fig_first_obesity <- ggplot2::ggplot(fo, ggplot2::aes(.data$age, .data$est, colour = .data$sex, fill = .data$sex)) +
      ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$lower, ymax = .data$upper), alpha = 0.15, colour = NA) +
      ggplot2::geom_line(linewidth = 0.6) + ggplot2::facet_wrap(~start_lab) +
      ggplot2::scale_y_continuous(labels = function(v) paste0(round(100 * v), "%")) +
      ggplot2::scale_colour_manual(values = wgh_palette("sex"), name = NULL) +
      ggplot2::scale_fill_manual(values = wgh_palette("sex"), name = NULL) +
      theme_wgh() + ggplot2::labs(x = "Age (years)", y = "Cumulative risk of first obesity (confirmed states)")
  }
  if (!.is_err(lmk)) figs$fig_risk_chart <- plot(lmk)
  gc <- tabs$gap_check
  if (!is.null(gc) && nrow(gc)) {
    g_obs <- gc; g_obs$value <- gc$observed; g_obs$type <- "Observed"
    g_exp <- gc; g_exp$value <- gc$expected; g_exp$type <- "Expected (observed-state model)"
    gl <- rbind(g_obs, g_exp)
    figs$fig_gap_check <- ggplot2::ggplot(gl, ggplot2::aes(.data$gap_group, .data$value, colour = .data$type,
                                                          group = interaction(.data$band, .data$type))) +
      ggplot2::geom_line(linewidth = 0.4) + ggplot2::geom_point(size = 1.4) +
      ggplot2::facet_grid(from_state ~ sex) +
      ggplot2::scale_colour_manual(values = c("Observed" = "#D55E00", "Expected (observed-state model)" = "#0072B2"), name = NULL) +
      ggplot2::scale_y_continuous(labels = function(v) paste0(round(100 * v), "%")) +
      theme_wgh() +
      ggplot2::labs(x = "Interval between visits", y = "Intervals ending in the same state",
                    caption = "One line per age band. Observed persistence that falls less than expected with a longer interval points to misclassification.")
  }
  mods <- fits[vapply(names(fits), ok, logical(1))]
  wgh_report("Incidence, persistence and remission of overweight and obesity (Ho 2026, manuscript under review)",
             tabs, figs, models = mods, sample_flow = fl,
             settings = list(mode = wgh_mode(), age_cuts = if (length(cuts)) cuts else "none", min_moves = min_moves,
                             B = B, headline_model = head_model, hmm_children_per_sex = n_hmm),
             note = if (fd$simulated) .sim_note else NULL)
}

## sample ids reproducibly without touching the caller's random state
.sample_ids <- function(ids, n, seed) {
  .local_seed(seed)
  sample(ids, n)
}

## Table 1 of the weight-status transitions study, by sex and overall
.weight_table1 <- function(st, pairs, lab) {
  med_iqr <- function(v, k = 1) { q <- stats::quantile(v, c(0.5, 0.25, 0.75)); sprintf(paste0("%.", k, "f (%.", k, "f to %.", k, "f)"), q[1], q[2], q[3]) }
  npct <- function(n, d) sprintf("%s (%.1f)", format(n, big.mark = ","), 100 * n / d)
  one <- function(z, pr) {
    ch <- split(z, z$id)
    nv <- vapply(ch, nrow, 1L); fu <- vapply(ch, function(k) diff(range(k$age)), 1)
    a0 <- vapply(ch, function(k) min(k$age), 1); s0 <- vapply(ch, function(k) k$state[which.min(k$age)], 1L)
    ever <- vapply(ch, function(k) any(k$state == length(lab)), TRUE)
    n <- length(ch)
    v <- c(Children = format(n, big.mark = ","), Visits = format(nrow(z), big.mark = ","),
           `Visits per child, median (IQR)` = med_iqr(nv, 0), `Follow-up, years, median (IQR)` = med_iqr(fu),
           `Age at first visit, median (IQR)` = med_iqr(a0))
    for (s in levels(z$site)) if (nlevels(z$site) > 1) v[paste0(s, ", n (%)")] <- npct(sum(vapply(ch, function(k) as.character(k$site[1]), "") == s), n)
    for (i in seq_along(lab)) v[paste0(lab[i], " at first visit, n (%)")] <- npct(sum(s0 == i), n)
    v[paste0(lab[length(lab)], " at any visit, n (%)")] <- npct(sum(ever), n)
    v["Visit intervals"] <- format(nrow(pr), big.mark = ",")
    v["Intervals with a change of state, n (%)"] <- npct(sum(pr$s0 != pr$s1), nrow(pr))
    v
  }
  cols <- list(All = one(st, pairs))
  for (sx in .sexes) if (any(st$sex == sx)) cols[[sx]] <- one(st[st$sex == sx, ], pairs[pairs$sex == sx, ])
  tibble::as_tibble(c(list(characteristic = names(cols$All)), lapply(cols, unname)))
}

## pubertal phase from each child's own APHV: pre (more than 1 y before),
## peri (within 1 y) and post (more than 1 y after)
.add_pubertal_phase <- function(d, aphv) {
  a <- if (inherits(aphv, "wgh_report")) aphv$tables$individual_effects else aphv
  a <- as.data.frame(a)
  if (!all(c("id", "aphv") %in% names(a))) {
    if ("pid" %in% names(a)) a$id <- a$pid
    if (!all(c("id", "aphv") %in% names(a))) .stop("{.arg aphv} needs columns {.field id} and {.field aphv}.")
  }
  a$id <- as.character(a$id)
  m <- merge(d, a[!duplicated(a$id), c("id", "aphv")], by = "id")
  if (!nrow(m)) return(NULL)
  ya <- m$age - m$aphv
  m$phase <- factor(ifelse(ya < -1, "pre", ifelse(ya <= 1, "peri", "post")), levels = c("pre", "peri", "post"))
  m <- m[order(m$id, m$age), ]
  nv <- table(m$id)
  m[m$id %in% names(nv)[nv >= 2], ]
}

## hazard ratios of a covariate model, one row per covariate and direction
.msm_hr_table <- function(fits, prefix, lab) {
  .bind(lapply(.sexes, function(sx) {
    f <- fits[[paste0(prefix, "_", sx)]]
    if (is.null(f) || .is_err(f) || !isTRUE(f$fit$foundse)) return(NULL)
    h <- tryCatch(msm::hazard.msm(f$fit), error = function(e) NULL)
    if (is.null(h)) return(NULL)
    h <- h[!grepl("^timeperiod", names(h))]
    .bind(lapply(names(h), function(cv) {
      m <- h[[cv]]
      fr <- as.integer(sub("State (\\d+) - .*", "\\1", rownames(m)))
      to <- as.integer(sub(".* - State (\\d+)", "\\1", rownames(m)))
      dir <- ifelse(to > fr, "Upward", "Downward")
      keep <- !duplicated(dir)
      tibble::tibble(model = prefix, sex = sx, covariate = cv, direction = dir[keep],
                     hr = m[keep, 1], lower = m[keep, 2], upper = m[keep, 3])
    }))
  }))
}
