## Weight-status transitions (version 1.1.0)

test_that("weight states follow the WHO cut points", {
  d <- data.frame(id = "a", sex = "Male", age = 6:10, baz = c(-2.5, 1, 1.01, 2, 2.01))
  ws <- wgh_weight_states(d)
  expect_equal(ws$state, c(1L, 1L, 2L, 2L, 3L))
  expect_equal(levels(ws$weight_state), c("Not overweight", "Overweight", "Obesity"))
  ws4 <- wgh_weight_states(d, cuts = c(1, 2, 3))
  expect_equal(nlevels(ws4$weight_state), 4L)
  expect_error(wgh_weight_states(d, cuts = c(2, 1)), "increasing")
  expect_error(wgh_weight_states(d, labels = c("a", "b")), "3 values")
})

test_that("confirmed states reset one-visit changes and drop unconfirmed final changes", {
  d <- data.frame(id = rep(c("A", "B", "C"), c(4, 3, 2)), age = c(6:9, 6:8, 6:7),
                  state = c(1, 2, 1, 1, 1, 1, 2, 1, 3))
  cs <- wgh_confirm_states(d)
  expect_equal(cs$state[cs$id == "A"], c(1, 1, 1, 1))
  expect_equal(cs$state[cs$id == "B"], c(1, 1))
  expect_false("C" %in% cs$id)
  cf <- attr(cs, "confirmation")
  expect_equal(cf$visits_reset, 1L); expect_equal(cf$final_changes_dropped, 2L)
  ## a change confirmed at the next visit is kept
  d2 <- data.frame(id = "D", age = 6:9, state = c(1, 2, 2, 3))
  expect_equal(wgh_confirm_states(d2)$state, c(1, 2, 2))
})

test_that("the age-band rule merges sparse bands and logs every step", {
  ws <- wgh_weight_states(growdat[growdat$age >= 5, ])
  g0 <- wgh_msm_age_bands(ws, cuts = c(7, 9, 11, 13, 15), min_moves = 0)
  expect_equal(g0$cuts, c(7, 9, 11, 13, 15))
  g <- suppressWarnings(wgh_msm_age_bands(ws, cuts = c(7, 9, 11, 13, 15), min_moves = 20))
  expect_lt(length(g$cuts), 5)
  expect_equal(nrow(g$log), 6 - length(g$cuts))
  expect_true(all(c("up_from_1", "up_from_2", "down_from_2", "down_from_3") %in% names(g$counts)))
})

test_that("probabilities rebuilt from the parameters match msm, with and without covariates", {
  skip_if_not_installed("msm")
  ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Male", ])
  md <- wgh_msm_data(ws)
  m0 <- wgh_msm_age(md, age_cuts = c(9, 12))
  expect_s3_class(m0, "wgh_msm_age")
  expect_true(m0$diagnostics$converged)
  qs <- WeGrowHealthR:::.msm_qmats(m0)
  for (a in c(5.5, 8.7, 11, 14)) for (h in c(1, 4))
    expect_equal(WeGrowHealthR:::.pw_pmatrix(qs$point, m0$age_cuts, a, h),
                 unclass(msm::pmatrix.msm(m0$fit, t = h, t1 = a, ci = "none")), tolerance = 1e-10, ignore_attr = TRUE)
  md$site <- factor(md$site)
  m1 <- suppressWarnings(wgh_msm_age(md, age_cuts = c(9, 12), covariates = "site"))
  hr <- msm::hazard.msm(m1$fit)$siteSite2
  expect_equal(hr[1, 1], hr[3, 1])   # upward moves share one effect
  expect_equal(hr[2, 1], hr[4, 1])   # downward moves share another
  P1 <- unclass(msm::pmatrix.msm(m1$fit, t = 2, t1 = 10, covariates = list(site = "Site1"), ci = "none"))
  expect_equal(WeGrowHealthR:::.pw_pmatrix(WeGrowHealthR:::.msm_qmats(m1)$point, m1$age_cuts, 10, 2), P1,
               tolerance = 1e-10, ignore_attr = TRUE)
})

test_that("rates, probabilities and years in state are consistent", {
  skip_if_not_installed("msm")
  ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Male", ])
  m0 <- wgh_msm_age(wgh_msm_data(ws), age_cuts = c(9, 12))
  pr <- wgh_msm_probs(m0, t1 = 8, t = 1, B = 40)
  expect_equal(sum(pr$est[pr$from == "Overweight"]), 1, tolerance = 1e-10)
  expect_true(all(pr$lower <= pr$est + 1e-12 & pr$est <= pr$upper + 1e-12))
  rt <- wgh_weight_rates(m0, B = 0)
  expect_equal(levels(rt$quantity), c("Incident overweight", "Incident obesity",
                                      "Remission from overweight", "Remission from obesity"))
  expect_equal(nrow(rt), 12L)
  ## years in state add up to the window and match integration of msm's pmatrix
  ys <- wgh_msm_years_in_state(m0, 6, 12, B = 0)
  tot <- as.numeric(tapply(ys$years, ys$start_state, sum))
  expect_equal(tot, rep(6, 3), tolerance = 1e-6)
  u <- seq(6, 12, by = 0.01)
  P <- vapply(u[-1], function(a) unclass(msm::pmatrix.msm(m0$fit, t = a - 6, t1 = 6, ci = "none"))[3, ], numeric(3))
  brute <- rowSums(cbind(c(0, 0, 1), P[, -ncol(P)]) + P) / 2 * 0.01
  expect_equal(ys$years[ys$start_state == "Obesity"], unname(brute), tolerance = 0.01)
})

test_that("an absorbing state truncates follow-up at the first entry", {
  skip_if_not_installed("msm")
  ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Female", ])
  m3 <- suppressWarnings(wgh_msm_age(wgh_confirm_states(wgh_msm_data(ws)), age_cuts = 10, absorbing = 3))
  d <- m3$data
  first <- d[!duplicated(d$id), ]
  expect_false(any(first$state == 3))
  expect_true(all(tapply(d$state == 3, d$id, function(v) sum(v) <= 1 && (!any(v) || which(v) == length(v)))))
  rt <- wgh_weight_rates(m3, B = 0)
  expect_false(any(grepl("Remission from obesity", rt$quantity)))
})

test_that("the gap check and the landmark risk chart run", {
  skip_if_not_installed("msm")
  ws <- wgh_weight_states(growdat[growdat$age >= 5 & growdat$sex == "Male", ])
  m0 <- wgh_msm_age(wgh_msm_data(ws), age_cuts = c(9, 12))
  gc <- wgh_msm_gap_check(m0)
  expect_true(all(c("observed", "expected", "difference", "gap_group") %in% names(gc)))
  expect_true(all(gc$expected >= 0 & gc$expected <= 1))
  lm3 <- wgh_landmark_risk(growdat, horizon = 3)
  expect_s3_class(lm3, "wgh_landmark")
  expect_true(all(lm3$performance$auc_cv > 0.8))
  expect_true(all(lm3$grid$risk >= 0 & lm3$grid$risk <= 1))
  expect_s3_class(plot(lm3), "ggplot")
})

test_that("the weight transitions flow returns its tables", {
  skip_on_cran()
  skip_if_not_installed("msm")
  v <- wgh_simulate(2000, seed = 4)$visits
  rep <- suppressWarnings(wgh_flow_weight_transitions(v, mode = "dev", misclassification = FALSE,
                                                      covariates = FALSE, min_moves = 10))
  expect_s3_class(rep, "wgh_report")
  expect_true(all(c("table1", "annual_rates", "state_probabilities", "years_in_state", "first_obesity",
                    "gap_check", "band_gate") %in% names(rep$tables)))
  expect_equal(rep$settings$headline_model, "M0")
  expect_true(all(c("fig_annual_rates", "fig_years_in_state") %in% names(rep$figures)))
  expect_true("weight_transitions" %in% wgh_references()$key)
})
