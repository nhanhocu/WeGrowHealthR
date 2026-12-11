## Individual monitoring: cohort z-scores, correlation model, conditional
## gain, thrive lines, adaptive chart, curve matching (version 1.1.0)

test_that("cohort z-scores have mean 0 and SD 1 within sex", {
  czm <- wgh_cohort_z_model(growdat)
  expect_s3_class(czm, "wgh_cz_model")
  g <- wgh_cohort_z(growdat, czm)
  for (s in c("Male", "Female")) {
    expect_lt(abs(mean(g$cz[g$sex == s])), 0.02)
    expect_lt(abs(stats::sd(g$cz[g$sex == s]) - 1), 0.08)
  }
  expect_identical(attr(g, "cz_model"), czm)
  ## the transformation is invertible
  back <- WeGrowHealthR:::.cz_mean(czm, g$age, g$sex) + WeGrowHealthR:::.cz_sd(czm, g$age, g$sex) * g$cz
  expect_equal(back, g$haz, tolerance = 1e-8)
})

test_that("the correlation model gives values in [0, 1] that fall with the interval", {
  g <- wgh_cohort_z(growdat)
  rm <- wgh_age_correlation(g)
  expect_s3_class(rm, "wgh_r_model")
  r <- wgh_r_between(rm, 6, c(6, 7, 9, 12))
  expect_equal(r[1], 1)
  expect_true(all(r >= 0 & r <= 1))
  expect_true(all(diff(r) < 0))
  expect_error(wgh_r_between(list(), 1, 2), "wgh_age_correlation")
})

test_that("conditional gain removes regression to the mean", {
  set.seed(11)
  z1 <- rnorm(5000); z2 <- 0.8 * z1 + 0.6 * rnorm(5000)
  cg <- wgh_conditional_gain(z1, z2, 0.8)
  expect_lt(abs(stats::cor(z1, cg)), 0.05)
  expect_lt(stats::cor(z1, z2 - z1), -0.3)
  expect_equal(mean(cg), 0, tolerance = 0.05)
  expect_equal(stats::sd(cg), 1, tolerance = 0.05)
  expect_error(wgh_conditional_gain(0, 0, 1), "\\[0, 1\\)")
})

test_that("wgh_monitor pairs visits and flags about 5% in growdat", {
  m <- wgh_monitor(growdat)
  expect_true(all(m$interval >= 0.5 & m$interval <= 1.5))
  cal <- attr(m, "calibration")
  expect_lt(abs(cal$cor_start_gain), abs(cal$cor_start_change))
  expect_gt(cal$pct_flag_slow, 1); expect_lt(cal$pct_flag_slow, 10)
  ## the reference z-score can be used directly
  m2 <- wgh_monitor(growdat, cz_model = FALSE)
  expect_null(attr(m2, "cz_model"))
})

test_that("thrive lines start at the child's value and widen with time", {
  g <- wgh_cohort_z(growdat)
  rm <- wgh_age_correlation(g)
  czm <- attr(g, "cz_model")
  tl <- wgh_thrive_lines(7, 0.5, "Female", seq(7, 10, by = 0.5), rm, czm, p = c(0.05, 0.95))
  lo <- tl[tl$p == 0.05, ]; hi <- tl[tl$p == 0.95, ]
  expect_equal(lo$z_limit[1], 0.5); expect_equal(hi$z_limit[1], 0.5)
  expect_true(all(diff(hi$z_limit - lo$z_limit) > 0))
  ## the value is the WHO height at the reference z-score
  ref <- wgh_reference("hfa", lo$age, "Female")
  expect_equal(lo$value, wgh_lms_value(lo$reference_z, ref$L, ref$M, ref$S))
  expect_error(wgh_thrive_lines(c(6, 7), 0, "Male", 8, rm), "single values")
})

test_that("the adaptive chart narrows with more history and reduces to the conditional gain with one visit", {
  g <- wgh_cohort_z(growdat)
  rm <- wgh_age_correlation(g)
  czm <- attr(g, "cz_model")
  ids <- names(which(table(g$pid) >= 6))
  kid <- g[g$pid == ids[1], ]
  kid <- kid[order(kid$age), ]
  ta <- max(kid$age) + 1
  one <- wgh_adaptive_chart(kid, ta, rm, czm, max_visits = 1)
  all <- wgh_adaptive_chart(kid, ta, rm, czm)
  expect_lt(all$conditional_sd[1], one$conditional_sd[1])
  ## with one earlier visit the median is r * z and the SD sqrt(1 - r^2)
  last <- kid[nrow(kid), ]
  r <- wgh_r_between(rm, last$age, ta)
  expect_equal(one$z[one$tau == 0.5], r * last$cz, tolerance = 1e-4)
  expect_equal(one$conditional_sd[1], sqrt(1 - r^2), tolerance = 1e-4)
  expect_error(wgh_adaptive_chart(g[g$pid %in% ids[1:2], ], ta, rm, czm), "one child")
})

test_that("curve matching returns quantiles of the nearest children within groups", {
  set.seed(3)
  tr <- data.frame(sex = rep(c("Male", "Female"), each = 300), x = rnorm(600))
  tr$y <- tr$x + ifelse(tr$sex == "Male", 10, -10)
  te <- data.frame(sex = c("Male", "Female"), x = c(0, 0))
  q <- wgh_curve_match(tr, te, "y", "x", k = 20, by = "sex")
  expect_equal(dim(q), c(2L, 5L))
  expect_equal(colnames(q)[3], "q0.500")
  expect_gt(q[1, 3], 9); expect_lt(q[2, 3], -9)
  expect_true(all(apply(q, 1, function(v) !is.unsorted(v))))
  ## an unmatched group gives NA
  q2 <- wgh_curve_match(tr[tr$sex == "Male", ], te, "y", "x", by = "sex")
  expect_true(all(is.na(q2[2, ])))
})

test_that("the conditional rule flags p in every group, the crossing rule does not", {
  fr <- wgh_flag_rates(r = 0.6, n = 40000)
  expect_true(all(abs(fr$conditional_rule_pct - 5) < 1))
  expect_gt(fr$crossing_rule_pct[4], 5 * fr$crossing_rule_pct[1])
  ## the caller's random stream is untouched
  set.seed(9); a <- runif(1); set.seed(9); invisible(wgh_flag_rates(0.9, n = 100)); b <- runif(1)
  expect_equal(a, b)
})
