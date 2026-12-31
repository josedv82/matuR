all_plots <- list(plot_maturity_offset, plot_puberty_stages, plot_time_phv,
                  plot_predicted_height_cm, plot_predicted_height_in,
                  function(x) plot_growth_male(x, "Athlete 02"),
                  function(x) plot_growth_female(x, "Athlete 18"))

# Draws the plot. ggplot2 warns here when it removes points or labels.
draw <- function(plot) {
  pdf(NULL)
  on.exit(dev.off())
  print(plot)
}

test_that("plots draw every athlete in the sample data without warnings", {
  for (f in all_plots) expect_silent(draw(f(data_sample)))
})

test_that("plots leave out athletes whose results can't be calculated", {
  d <- data_sample
  d$`Fathers Height (CM)`[2] <- NA
  for (f in all_plots[1:6]) {
    expect_warning(p <- f(d), "Missing measurements.*Athlete 02")
    expect_silent(draw(p))
  }
})

test_that("athletes outside the usual ranges are still shown", {
  d <- data_sample[c(1, 2, 15), ]
  d$`Date of Birth`[1:2] <- as.POSIXct(c("2021-03-15", "2008-04-01"), tz = "UTC")
  small <- c("Height1 (CM)", "Height2 (CM)")
  d[1, small] <- 104
  d[1, c("Sitting Height1 (CM)", "Sitting Height2 (CM)")] <- 98
  d[1, c("Weight1 (KG)", "Weight2 (KG)")] <- 17
  out <- maturation_cm(d)
  expect_lt(out$`Maturity Offset (years)`[1], -4)
  expect_lt(out$`% Adult Height`[1], 83)
  expect_gt(out$Age[2], 16.8)
  for (f in all_plots[1:5]) expect_silent(draw(f(d)))
})

test_that("plots draw for one athlete and for a large squad", {
  for (f in c(all_plots[1:5], plot_bio_bands, plot_biological_age, plot_phv_methods)) {
    expect_silent(draw(f(data_sample[2, ])))
    expect_silent(draw(f(data_academy)))
  }
  expect_match(plot_puberty_stages(data_academy)$labels$caption, "up to 30")
  expect_match(plot_biological_age(data_academy)$labels$caption, "early and late")
  expect_null(plot_puberty_stages(data_sample)$labels$caption)
})

test_that("points have the name of the right athlete", {
  names_shown <- function(plot) {
    layers <- ggplot2::ggplot_build(plot)$data
    shown <- Filter(function(x) "point.size" %in% names(x) || any(grepl("^Athlete", x$label)), layers)[[1]]
    shown[shown$label != "", c("x", "y", "label")]
  }
  results <- maturation_cm(data_sample)
  shown <- names_shown(plot_puberty_stages(data_sample))
  expect_setequal(shown$label, data_sample$Athlete)
  expect_equal(shown$x, results$`Maturity Offset (years)`[match(shown$label, results$Athlete)])

  timing <- maturity_timing(data_academy)
  timing <- timing[!is.na(timing$`Biological Age`) & timing$Timing != "On time", ]
  shown <- names_shown(plot_biological_age(data_academy))
  expect_setequal(shown$label, timing$Athlete)
  expect_equal(shown$y, timing$`Biological Age`[match(shown$label, timing$Athlete)])
})

test_that("growth charts check the athlete", {
  expect_error(plot_growth_male(data_sample, "Nobody"), "not found.*Nobody")
  expect_error(plot_growth_male(data_sample, "Athlete 18"), "male athletes.*Athlete 18")
  expect_error(plot_growth_female(data_sample, "Athlete 08"), "female athletes.*Athlete 08")
  expect_silent(draw(plot_growth_male(data_sample, c("Athlete 07", "Athlete 08"))))
})

test_that("new plots draw without warnings for every option", {
  for (b in names(matuR:::band_schemes)) expect_silent(draw(plot_bio_bands(data_sample, b)))
  expect_silent(draw(plot_bio_bands(data_sample, c(80, 85, 90, 95, 98))))
  expect_silent(draw(plot_biological_age(data_sample)))
  expect_silent(draw(plot_phv_methods(data_sample)))
  expect_silent(draw(plot_phv_methods(data_sample, "moore2")))
})

test_that("new plots leave out athletes whose results can't be calculated", {
  d <- data_sample
  d$`Height1 (CM)`[2] <- NA
  for (f in list(plot_bio_bands, plot_biological_age, plot_phv_methods)) {
    expect_warning(p <- f(d), "Missing measurements.*Athlete 02")
    expect_silent(draw(p))
  }
})
