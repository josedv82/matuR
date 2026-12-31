test_that("Mirwald offset matches the published equations", {
  # height 160, sitting 80, leg 80, weight 50, age 13
  expect_equal(matuR:::mirwald_offset(13, TRUE, 160, 80, 50),
               -9.236 + 1.73312 - 1.72952 + 7.50464 + 0.71625)
  expect_equal(matuR:::mirwald_offset(13, FALSE, 160, 80, 50),
               -9.376 + 1.20448 + 2.288 + 6.07464 - 1.7277 + 2.4040625)
})

test_that("cm and inch tables agree", {
  cm <- maturation_cm(data_sample)
  inch <- maturation_in(data_sample)
  same <- c("Athlete", "Age", "% Adult Height", "Maturity Offset (years)",
            "Age @ PHV", "Maturity Category")
  expect_equal(cm[same], inch[same])
  expect_lt(max(abs(cm$`Estimated Adult Height (CM)` / 2.54 -
                      inch$`Estimated Adult Height (IN)`)), 0.08)
  expect_equal(cm$Athlete, data_sample$Athlete)
})

test_that("PHV uses exact age, not the nearest half year", {
  d <- data_sample[1, ]
  later <- d
  later$`Testing Date` <- later$`Testing Date` + 80 * 86400
  expect_gt(maturation_cm(later)$Age, maturation_cm(d)$Age)
  expect_gt(maturation_cm(later)$`Maturity Offset (years)`,
            maturation_cm(d)$`Maturity Offset (years)`)
})

test_that("gender spellings are equivalent and unknown ones are an error", {
  d <- data_sample[c(1, 1, 1, 1), ]
  d$Gender <- c("Male", "male", "M", " MALE ")
  out <- maturation_cm(d)
  expect_equal(out$Gender, rep("Male", 4))
  expect_length(unique(out$`Maturity Offset (years)`), 1)
  d$Gender[2] <- "boy"
  expect_error(maturation_cm(d), "Unrecognised Gender: \"boy\"")
})

test_that("athletes are kept, with a warning, when something can't be calculated", {
  d <- data_sample[1:3, ]
  d$`Fathers Height (CM)`[2] <- NA
  expect_warning(out <- maturation_cm(d), "Missing measurements.*Athlete 02")
  expect_equal(nrow(out), 3)
  expect_true(is.na(out$`Estimated Adult Height (CM)`[2]))
  expect_false(is.na(out$`Age @ PHV`[2]))

  d <- data_sample[1:3, ]
  d$`Date of Birth`[1] <- as.POSIXct("2001-01-01", tz = "UTC")
  expect_warning(out <- maturation_cm(d), "4 to 17.5.*Athlete 1")
  expect_equal(is.na(out$`Estimated Adult Height (CM)`), c(TRUE, FALSE, FALSE))
})

test_that("extra columns are ignored", {
  d <- data_sample
  d$Notes <- NA
  expect_equal(maturation_cm(d), maturation_cm(data_sample))
})

test_that("unusable input is an error", {
  expect_error(maturation_cm(1), "data frame")
  expect_error(maturation_cm(data_sample[, -1]), "missing these columns: Athlete")
  d <- data_sample
  d$`Height1 (CM)` <- as.character(d$`Height1 (CM)`)
  expect_error(maturation_cm(d), "must be numeric: Height1")
  d <- data_sample
  d$`Date of Birth`[1] <- d$`Testing Date`[1] + 86400
  expect_error(maturation_cm(d), "before Date of Birth for: Athlete 1")
})

test_that("every plot builds, including with incomplete athletes", {
  d <- data_sample
  d$`Fathers Height (CM)`[2] <- NA
  pdf(NULL)
  on.exit(dev.off())
  for (data in list(data_sample, d)) {
    for (f in list(plot_maturity_offset, plot_puberty_stages, plot_time_phv,
                   plot_predicted_height_cm, plot_predicted_height_in,
                   function(x) plot_growth_male(x, "Athlete 02"),
                   function(x) plot_growth_female(x, "Athlete 18"))) {
      expect_error(suppressWarnings(print(f(data))), NA)
    }
  }
})
