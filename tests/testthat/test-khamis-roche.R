# Average children with average parents should be predicted to reach roughly the
# average adult height. This catches misplaced decimals in the coefficients.
test_that("predictions for average children match average adult height", {
  curves <- matuR::curves
  median_height <- function(gender, age) {
    one <- curves[curves$Gender == gender, ]
    approx(one$Agemos, one$P50, age * 12)$y
  }
  age <- 4:17
  # Approximate CDC 2000 median weights (kg)
  weight <- list(
    Male = c(16.3, 18.5, 20.8, 23.1, 25.6, 28.6, 32.1, 36.1, 40.7, 45.8, 51.2, 56.5, 61.1, 64.7),
    Female = c(15.9, 18.0, 20.3, 22.9, 25.8, 29.1, 33.0, 37.2, 41.8, 46.1, 49.9, 52.7, 54.4, 55.4))
  midparent <- (median_height("Male", 20) + median_height("Female", 20)) / 2

  for (gender in c("Male", "Female")) {
    adult <- 2.54 * matuR:::khamis_roche(
      age, rep(gender == "Male", length(age)), median_height(gender, age) / 2.54,
      weight[[gender]] * 2.20462, midparent / 2.54)
    expect_lt(max(abs(adult - median_height(gender, 20))), 2.5)
  }
})

test_that("coefficients change smoothly with age", {
  coefs <- as.data.frame(matuR::table)
  expect_equal(coefs$Age, seq(4, 17.5, by = 0.5))
  expect_true(all(diff(coefs$`M-Weight`) > 0))
  expect_true(all(diff(coefs$`F-Weight`) > 0))
})

test_that("known coefficients give a hand-calculated result", {
  # Male, 13.5: -7.1348 + 0.59228 * 64 - 0.011624 * 120 + 0.61253 * 66
  expect_equal(matuR:::khamis_roche(13.5, TRUE, 64, 120, 66), 69.80322, tolerance = 1e-6)
  # Female, 10: 0.33468 + 0.82771 * 55 - 0.07397 * 75 + 0.37312 * 66
  expect_equal(matuR:::khamis_roche(10, FALSE, 55, 75, 66), 64.9369, tolerance = 1e-6)
})

test_that("ages are looked up at the nearest half year, within the table", {
  kr <- function(age) matuR:::khamis_roche(age, TRUE, 60, 100, 66)
  expect_equal(kr(12.3), kr(12.5))
  expect_equal(kr(12.2), kr(12))
  expect_equal(kr(3.75), kr(4))
  expect_true(is.na(kr(3.7)))
  expect_true(is.na(kr(17.8)))
})
