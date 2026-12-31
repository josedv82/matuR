row_of <- function(out, method) out[out$Method == method, ]

test_that("Moore equations match hand calculations", {
  # age 13, height 160, sitting height 80
  expect_equal(matuR:::moore1_offset(13, TRUE, 80), -8.128741 + 7.315984)
  expect_equal(matuR:::moore2_offset(13, TRUE, 160), -7.999994 + 7.513792)
  expect_equal(matuR:::moore2_offset(13, FALSE, 160), -7.709133 + 8.784256)
  expect_true(is.na(matuR:::moore1_offset(13, FALSE, 80)))
})

# Average children should reach PHV at about the usual age. This catches wrong
# signs, which have been published for some of these equations.
test_that("average children get a plausible age at PHV from every method", {
  # Median CDC height and weight, with typical sitting height
  boy <- list(age = 14, height = 163.8, sitting = 84, weight = 51.2)
  girl <- list(age = 12, height = 151.2, sitting = 79, weight = 41.8)
  with(boy, {
    aphv <- c(age - matuR:::mirwald_offset(age, TRUE, height, sitting, weight),
              age - matuR:::moore1_offset(age, TRUE, sitting),
              age - matuR:::moore2_offset(age, TRUE, height),
              age / matuR:::fransen_ratio(age, TRUE, height, sitting, weight))
    expect_true(all(abs(aphv - 13.8) < 0.5))
  })
  with(girl, {
    aphv <- c(age - matuR:::mirwald_offset(age, FALSE, height, sitting, weight),
              age - matuR:::moore2_offset(age, FALSE, height))
    expect_true(all(abs(aphv - 11.9) < 0.5))
  })
})

test_that("maturity_offset returns one row per athlete and method", {
  out <- maturity_offset(data_sample)
  expect_equal(nrow(out), 80)
  expect_equal(out$Athlete, rep(data_sample$Athlete, each = 4))
  expect_equal(row_of(out, "Mirwald")$`Maturity Offset (years)`,
               maturation_cm(data_sample)$`Maturity Offset (years)`)
  female <- out[out$Gender == "Female", ]
  expect_equal(unique(female$Method[is.na(female$`Age @ PHV`)]), c("Moore 1", "Fransen"))
  expect_equal(unique(maturity_offset(data_sample, "moore2")$Method), "Moore 2")
  expect_error(maturity_offset(data_sample, "other"))
})

test_that("maturity_offset warns about ages and only the measurements it uses", {
  d <- data_sample[1:2, ]
  d$`Fathers Height (CM)`[1] <- NA
  expect_silent(maturity_offset(d))
  d$`Date of Birth`[1] <- as.POSIXct("2009-01-01", tz = "UTC")
  expect_warning(maturity_offset(d), "8 to 16.*Athlete 01")
  expect_silent(maturity_offset(d, "moore1"))
})

test_that("height percentiles agree with the CDC percentile columns", {
  chart <- as.data.frame(matuR::curves)
  chart <- chart[chart$Agemos %in% c(60.5, 120.5, 180.5), ]
  z <- function(column) matuR:::height_z(chart$Agemos / 12, chart$Gender == "Male", chart[[column]])
  expect_equal(z("P50"), rep(0, 6), tolerance = 1e-6)
  expect_equal(z("P97"), rep(qnorm(0.97), 6), tolerance = 1e-6)
  expect_equal(z("P10"), rep(qnorm(0.10), 6), tolerance = 1e-6)
})

test_that("biological age of an average child is their age", {
  chart <- as.data.frame(matuR::curves)
  for (gender in c("Male", "Female")) {
    one <- chart[chart$Gender == gender, ]
    age <- c(6, 9, 12, 14)
    percent <- approx(one$Agemos, one$P50, age * 12)$y / max(one$P50) * 100
    expect_equal(matuR:::biological_age(rep(gender == "Male", 4), percent)$age, age, tolerance = 1e-3)
  }
  expect_true(is.na(matuR:::biological_age(TRUE, 99.5)$age))
})

test_that("timing follows the difference in age", {
  out <- maturity_timing(data_sample)
  gap <- out$`Biological - Chronological Age`
  expect_equal(out$Timing[out$Athlete %in% c("Athlete 02", "Athlete 14")], c("Early", "Late"))
  expect_true(all(out$Timing[!is.na(gap) & abs(gap) < 1] == "On time"))
  expect_true(all(out$Timing[out$`% Adult Height` > 99.1] %in% c("Early", "Mature")))
})

test_that("bio_bands matches the categories in maturation_cm by default", {
  expect_equal(as.character(bio_bands(data_sample)$Band),
               maturation_cm(data_sample)$`Maturity Category`)
})

test_that("bands include their lower cut-off and can differ by gender", {
  band <- function(p, g, b) as.character(matuR:::assign_band(p, g, matuR:::get_bands(b)))
  expect_equal(band(c(87.9, 88, 94.9, 95), rep("Male", 4), "phv"),
               c("Pre-PHV", "Circa-PHV", "Circa-PHV", "Post-PHV"))
  expect_equal(band(c(93, 93), c("Male", "Female"), "phv_by_gender"), c("Post-PHV", "Circa-PHV"))
})

test_that("custom bands, labels and error are checked", {
  out <- bio_bands(data_sample, c(87, 93), c("A", "B", "C"))
  expect_equal(levels(out$Band), c("A", "B", "C"))
  expect_error(bio_bands(data_sample, c(95, 88)), "increasing")
  expect_error(bio_bands(data_sample, "phv", c("A", "B")), "3 different names")
  expect_error(bio_bands(data_sample, error = -1), "error")
  expect_false(any(bio_bands(data_sample, error = 0)$Borderline))
})

test_that("borderline athletes are those whose range crosses a cut-off", {
  out <- bio_bands(data_sample, "phv")
  crosses <- (out$`Lower %` < 88 & out$`Upper %` >= 88) | (out$`Lower %` < 95 & out$`Upper %` >= 95)
  expect_equal(out$Borderline, crosses)
  expect_true(any(crosses) && !all(crosses))
})

test_that("Fransen gives an earlier PHV for taller boys of the same age", {
  height <- c(148, 158, 164, 169, 179)
  aphv <- 14 / matuR:::fransen_ratio(14, TRUE, height, height * 0.515, 19 * (height / 100)^2)
  expect_true(all(diff(aphv) < 0))
  expect_true(all(aphv > 12.5 & aphv < 15.5))
})
