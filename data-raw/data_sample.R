# Sample data for demo purposes. None of these athletes are real.
#
# Heights follow the growth curves in R/sysdata.rda (run growth_reference.R
# first). Parents' heights, sitting height and weight use typical values for age
# and gender, so results look like those of a real squad. The first hand-made
# sample is still in the "maturation" sheet of maturation.xlsx.

load("R/sysdata.rda")
set.seed(2025)

n <- 20
gender <- rep(c("Male", "Female"), c(12, 8))
male <- gender == "Male"
test_day <- as.Date("2025-09-15")
age <- c(11.3, 12.1, 12.6, 13.0, 13.4, 13.7, 14.1, 14.4, 14.8, 15.2, 15.6, 15.9,
         10.4, 11.2, 11.8, 12.3, 12.9, 13.5, 14.2, 15.0)
# Years earlier (-) or later (+) than average in reaching PHV
timing <- c(0.4, -2.2, 0.2, 1.3, -0.3, -1.1, 0.7, 1.6, 0.1, -0.6, 0.9, -0.2,
            -0.4, 0.5, -2.1, 0.1, 1.2, -0.7, 0.6, -0.1)
intensity <- -0.08 * timing + rnorm(n, 0, 0.07)

mother <- round(rnorm(n, 164, 5.5))
father <- round(rnorm(n, 177.5, 6))
father[2] <- 174  # an early maturer, already tall for their age
adult <- (mother + father) / 2 + ifelse(male, 6.5, -6.5) + rnorm(n, 0, 3.5)
trunk <- rnorm(n, 0, 0.007)
build <- exp(rnorm(n, 0, 0.07))

typical <- function(age, boys, girls) {
  ifelse(male, approx(c(8, 10, 12, 14, 16, 18), boys, age, rule = 2)$y,
         approx(c(8, 10, 12, 14, 16, 18), girls, age, rule = 2)$y)
}

# One visit for everyone, `years` before the test day
visit <- function(years) {
  day <- test_day - round(years * 365.25)
  born <- test_day - round(age * 365.25)
  now <- as.numeric(day - born) / 365.25
  height <- maturity <- numeric(n)
  for (g in c("Male", "Female")) {
    i <- gender == g
    ref <- growth_reference[[g]]
    maturity[i] <- (now[i] - ref$centre - timing[i]) * exp(intensity[i]) + ref$centre
    curve <- splinefun(ref$age, ref$height, method = "natural")
    height[i] <- curve(maturity[i]) + adult[i] - max(ref$height)
  }
  sitting <- height * (typical(maturity, c(.535, .524, .515, .512, .520, .523),
                               c(.535, .525, .517, .523, .530, .532)) + trunk)
  weight <- (height / 100)^2 * build *
    typical(maturity, c(15.8, 16.6, 17.8, 19.2, 20.6, 21.8), c(15.8, 16.8, 18.1, 19.5, 20.5, 21.2))
  measure <- function(x, sd) round(x + rnorm(n, 0, sd), 1)
  tibble::tibble(
    Athlete = sprintf("Athlete %02d", 1:n),
    `Date of Birth` = as.POSIXct(format(born), tz = "UTC"),
    `Testing Date` = as.POSIXct(format(day), tz = "UTC"),
    Gender = gender,
    `Weight1 (KG)` = measure(weight, 0.1), `Weight2 (KG)` = measure(weight, 0.1),
    `Height1 (CM)` = measure(height, 0.2), `Height2 (CM)` = measure(height, 0.2),
    `Sitting Height1 (CM)` = measure(sitting + 40, 0.3),
    `Sitting Height2 (CM)` = measure(sitting + 40, 0.3),
    `Bench Height (CM)` = 40,
    `Mothers Height (CM)` = mother, `Fathers Height (CM)` = father)
}

data_sample <- visit(0)

# Earlier visits for six of the same athletes, ending with the one above
followed <- sprintf("Athlete %02d", c(5, 6, 8, 10, 15, 18))
data_visits <- do.call(rbind, c(lapply(c(2.5, 2, 1.5, 1, 0.5), visit), list(data_sample)))
data_visits <- data_visits[data_visits$Athlete %in% followed, ]
data_visits <- data_visits[order(data_visits$Athlete, data_visits$`Testing Date`), ]

usethis::use_data(data_sample, data_visits, overwrite = TRUE)

# A larger squad for selection_bias() and adjusted_scores(). As in many
# academies, more athletes are born early in the year and most are ahead of
# average in maturity. Test results improve with age and maturity.
n <- 90
gender <- rep(c("Male", "Female"), c(60, 30))
male <- gender == "Male"
quarter <- sample(1:4, n, replace = TRUE, prob = c(0.45, 0.28, 0.17, 0.10))
born <- as.Date(sprintf("%d-01-01", sample(2010:2013, n, replace = TRUE))) +
  round((quarter - 1 + runif(n)) * 91)
age <- as.numeric(test_day - born) / 365.25
timing <- rnorm(n, ifelse(male, -0.8, -0.6), 0.9)
intensity <- -0.08 * timing + rnorm(n, 0, 0.07)

mother <- round(rnorm(n, 164, 5.5))
father <- round(rnorm(n, 177.5, 6))
adult <- (mother + father) / 2 + ifelse(male, 6.5, -6.5) + rnorm(n, 0, 3.5)
trunk <- rnorm(n, 0, 0.007)
build <- exp(rnorm(n, 0, 0.07))

data_academy <- visit(0)
grown <- age - 13.5 - timing
data_academy$`Jump (CM)` <- round(ifelse(male, 30 + 2.6 * grown, 27 + 1.1 * grown) + rnorm(n, 0, 2.5), 1)
data_academy$`Sprint 30 M (S)` <- round(ifelse(male, 4.75 - 0.13 * grown, 4.95 - 0.06 * grown) + rnorm(n, 0, 0.12), 2)

usethis::use_data(data_academy, overwrite = TRUE)
