# A child with known size, timing and intensity
child <- function(gender, age, size = 0, timing = 0, intensity = 0) {
  r <- matuR:::growth_reference[[gender]]
  size + matuR:::sitar_curve(r)((age - r$centre - timing) * exp(intensity) + r$centre)
}

visits_of <- function(gender, ages, heights) {
  d <- data_visits[rep(1, length(ages)), ]
  d$Gender <- gender
  d$`Testing Date` <- d$`Date of Birth` + round(ages * 365.25) * 86400
  d$`Height1 (CM)` <- d$`Height2 (CM)` <- heights
  d
}

test_that("sample visits end with the visit in data_sample", {
  same <- data_sample[data_sample$Athlete %in% data_visits$Athlete, ]
  expect_equal(as.data.frame(maturation_cm(latest_visit(data_visits))), as.data.frame(maturation_cm(same)))
  # and the order of rows doesn't matter
  expect_equal(sitar_phv(data_visits[36:1, ])[6:1, -1], sitar_phv(data_visits)[, -1], ignore_attr = TRUE)
})

test_that("growth rate uses the last visit that is far enough back", {
  d <- visits_of("Male", c(12, 12.5, 12.6, 13), c(150, 153, 154, 158))
  out <- growth_rate(d)
  expect_equal(out$Days, c(NA, 183, 219, 146), tolerance = 0.01)
  expect_equal(out$`Height Change (CM)`, c(NA, 3, 4, 4))
  expect_equal(out$`Growth Rate (CM/year)`, c(NA, 6, 6.7, 10), tolerance = 0.02)
  expect_equal(as.character(out$`Growth Status`), c(NA, "Moderate", "Moderate", "Fast"))
  expect_equal(growth_rate(d, min_days = 30)$`Height Change (CM)`, c(NA, 3, 1, 4))
  expect_error(growth_rate(d, min_days = 0), "min_days")
  d$`Height1 (CM)`[2] <- NA
  expect_equal(growth_rate(d)$`Height Change (CM)`, c(NA, NA, 4, 4))
})

test_that("reference curves peak at the usual ages", {
  r <- matuR:::growth_reference
  expect_equal(r$Male$phv, 13.6, tolerance = 0.02)
  expect_equal(r$Female$phv, 11.7, tolerance = 0.02)
})

test_that("SITAR recovers a known age at PHV from a full growth record", {
  ages <- seq(9, 17.5, 0.5)
  for (gender in c("Male", "Female")) for (timing in c(-1.2, 0, 1.2)) {
    phv <- matuR:::growth_reference[[gender]]$phv + timing
    out <- sitar_phv(visits_of(gender, ages, child(gender, ages, 5, timing)))
    expect_lt(abs(out$`Age @ PHV` - phv), 0.2)
  }
})

test_that("SITAR range narrows with more visits", {
  width <- function(ages) {
    out <- sitar_phv(visits_of("Male", ages, child("Male", ages, 3, 0.5)))
    out$`Upper Age @ PHV` - out$`Lower Age @ PHV`
  }
  expect_gt(width(c(11, 11.5, 12)), width(seq(11, 16, 0.5)))
})

test_that("SITAR needs three heights over a year, from 8 to 18", {
  expect_warning(out <- sitar_phv(visits_of("Male", c(12, 13), c(150, 157))), "At least 3 heights.*Athlete 05")
  expect_true(is.na(out$`Age @ PHV`))
  expect_equal(out$Visits, 2)
  expect_warning(sitar_phv(visits_of("Male", c(12, 12.3, 12.6), c(150, 152, 154))), "At least 3 heights")
  expect_warning(out <- sitar_phv(visits_of("Male", c(6, 7, 7.5), c(115, 120, 123))), "At least 3 heights")
  expect_equal(out$Visits, 0)
})

test_that("inconsistent visits are an error", {
  d <- data_visits
  d$`Date of Birth`[2] <- d$`Date of Birth`[2] + 86400
  expect_error(growth_rate(d), "changes between visits for: Athlete 05")
  expect_error(sitar_phv(data_visits[c(1, 1:6), ]), "same testing date for: Athlete 05")
  d <- data_visits
  d$`Testing Date`[1] <- NA
  expect_warning(expect_equal(nrow(growth_rate(d)), 35), "Left out 1 row")
})

test_that("reported parents' heights are corrected in inches", {
  d <- data_sample[1, ]
  d$`Mothers Height (CM)` <- 65 * 2.54
  d$`Fathers Height (CM)` <- 70 * 2.54
  out <- adjust_parent_heights(d)
  expect_equal(out$`Mothers Height (CM)` / 2.54, 2.803 + 0.953 * 65)
  expect_equal(out$`Fathers Height (CM)` / 2.54, 2.316 + 0.955 * 70)
  expect_equal(adjust_parent_heights(d, "father")$`Mothers Height (CM)`, 65 * 2.54)
  expect_lt(maturation_cm(out)$`Estimated Adult Height (CM)`, maturation_cm(d)$`Estimated Adult Height (CM)`)
})

test_that("growth rate plot draws with and without fitted curves", {
  draw <- function(plot) {
    pdf(NULL)
    on.exit(dev.off())
    print(plot)
  }
  expect_silent(draw(plot_growth_rate(data_visits)))
  expect_silent(draw(plot_growth_rate(data_visits, "Athlete 05")))
  expect_error(plot_growth_rate(data_visits, "Nobody"), "not found.*Nobody")
  expect_error(plot_growth_rate(data_sample), "No athlete has two heights")
  expect_warning(p <- plot_growth_rate(data_visits[c(1:6, 7:8), ]), "At least 3 heights.*Athlete 06")
  expect_silent(draw(p))
  expect_warning(p <- plot_growth_rate(data_visits[1:2, ]), "At least 3 heights")
  expect_silent(draw(p))
})
