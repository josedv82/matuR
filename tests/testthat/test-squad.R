draw <- function(plot) {
  pdf(NULL)
  on.exit(dev.off())
  print(plot)
}
sprint <- "Sprint 30 M (S)"
jump <- "Jump (CM)"

test_that("birth quarters follow the start of the season", {
  born <- as.Date(c("2012-01-01", "2012-03-31", "2012-08-31", "2012-09-01", "2012-12-31"))
  expect_equal(matuR:::birth_position(born, 1)$Quarter, c(1, 1, 3, 3, 4))
  expect_equal(matuR:::birth_position(born, 9)$Quarter, c(2, 3, 4, 1, 2))
  expect_equal(matuR:::birth_position(born, 9)$Position[4], 0)
  expect_true(all(matuR:::birth_position(born, 1)$Position < 1))
  expect_error(selection_bias(data_academy, 13), "season_start")
})

test_that("selection_bias counts every athlete once", {
  out <- selection_bias(data_academy)
  all <- out[out$`Birth Quarter` == "All", ]
  expect_equal(all$Athletes, c(30, 60))
  quarters <- out[out$`Birth Quarter` != "All", ]
  expect_equal(sum(quarters$Athletes), 90)
  expect_equal(with(out, Early + `On time` + Late + Mature), out$Athletes)
  # calendar quarters agree with maturation_cm()
  male <- maturation_cm(data_academy[data_academy$Gender == "Male", ])
  expect_equal(quarters$Athletes[quarters$Gender == "Male"], as.vector(table(male$Quarter)))
  timing <- maturity_timing(data_academy)
  expect_equal(all$Early, as.vector(tapply(timing$Timing == "Early", timing$Gender, sum)))
  expect_error(selection_bias(data_visits), "Use latest_visit")
})

test_that("adjusted scores match the regressions", {
  out <- adjusted_scores(data_academy, c(jump, sprint), lower_is_better = sprint)
  expect_equal(nrow(out), 180)
  male <- data_academy$Gender == "Male"
  m <- matuR:::measurements(matuR:::check_data(data_academy))
  percent <- m$height / matuR:::adult_height(m) * 100
  for (test in c(jump, sprint)) {
    fit <- lm(data_academy[[test]][male] ~ m$age[male] + percent[male])
    sign <- if (test == sprint) -1 else 1
    got <- out[out$Test == test & out$Gender == "Male", ]
    expect_equal(got$`Score for Age and Maturity`, unname(round(sign * rstandard(fit), 1)))
  }
  # a faster sprint than expected is a positive score
  quick <- out[out$Test == sprint, ]
  expect_true(all(quick$`Score for Age`[quick$Result < quick$`Expected for Age` - 0.02] > 0))
})

test_that("late maturers gain from the adjustment", {
  out <- adjusted_scores(data_academy, jump)
  timing <- maturity_timing(data_academy)
  change <- out$`Score for Age and Maturity` - out$`Score for Age`
  expect_lt(cor(change, timing$`Biological - Chronological Age`, use = "complete.obs"), -0.5)
})

test_that("adjusted_scores checks its input and small groups", {
  expect_error(adjusted_scores(data_academy, "Shuttle"), "missing these tests: Shuttle")
  expect_error(adjusted_scores(data_academy, jump, sprint), "not in `tests`")
  expect_error(adjusted_scores(data_academy, "Athlete"), "must be numeric")
  expect_warning(out <- adjusted_scores(data_academy[1:70, ], jump), "At least 20.*10 female")
  expect_true(all(is.na(out$`Score for Age`[out$Gender == "Female"])))
  d <- data_academy
  d[[jump]][3] <- NA
  expect_silent(out <- adjusted_scores(d, jump))
  expect_equal(which(is.na(out$`Score for Age`)), 3)
})

test_that("squad plots draw without warnings", {
  expect_silent(draw(plot_selection_bias(data_academy)))
  expect_silent(draw(plot_selection_bias(data_sample, season_start = 9)))
  expect_silent(draw(plot_adjusted_scores(data_academy, jump)))
  expect_silent(draw(plot_adjusted_scores(data_academy, c(jump, sprint), sprint, show = 5)))
  grown <- data_sample[16, ]
  grown$`Date of Birth` <- as.POSIXct("2008-06-01", tz = "UTC")
  grown[c("Height1 (CM)", "Height2 (CM)")] <- 172
  expect_true(is.na(maturity_timing(grown)$`Biological Age`))
  expect_silent(draw(plot_selection_bias(grown)))
  expect_silent(draw(plot_biological_age(grown)))
})

test_that("athlete_report saves one page for every kind of athlete", {
  file <- tempfile(fileext = ".pdf")
  for (i in unique(data_visits$Athlete)) expect_silent(athlete_report(data_visits, i, file))
  for (i in data_sample$Athlete) expect_silent(athlete_report(data_sample, i, file, bands = "phv"))
  expect_gt(file.size(file), 4000)
  text <- readLines(file, warn = FALSE, encoding = "latin1")
  expect_equal(sum(grepl("/Type /Page ", text, fixed = TRUE, useBytes = TRUE)), 1)
  # two visits, too few for SITAR
  expect_silent(athlete_report(data_visits[1:2, ], "Athlete 05", file))
})

test_that("athlete_report copes with missing results and checks its input", {
  file <- tempfile(fileext = ".pdf")
  d <- data_sample[1, ]
  d$`Mothers Height (CM)` <- NA
  expect_warning(athlete_report(d, "Athlete 01", file), "Missing measurements")
  expect_true(file.exists(file))
  d$`Sitting Height1 (CM)` <- d$`Height1 (CM)` <- NA
  expect_warning(athlete_report(d, "Athlete 01", file), "Missing measurements")
  expect_error(athlete_report(data_sample, "Nobody"), "not found.*Nobody")
  expect_error(athlete_report(data_sample, c("Athlete 01", "Athlete 02")), "one athlete")
  expect_error(athlete_report(data_sample, "Athlete 01", "report.doc"), "ending in .pdf")
})
