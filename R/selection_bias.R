# When in the selection year each athlete was born: `Birth Quarter`, and
# `Position` from 0 (first day, the oldest) to 1 (last day, the youngest)
birth_position <- function(born, season_start) {
  if (!is.numeric(season_start) || length(season_start) != 1 || !season_start %in% 1:12) {
    stop("`season_start` must be the number of a month, from 1 to 12.", call. = FALSE)
  }
  months <- (lubridate::month(born) - season_start) %% 12
  day <- (lubridate::day(born) - 1) / lubridate::days_in_month(born)
  data.frame(Quarter = months %/% 3 + 1, Position = as.numeric(months + day) / 12)
}

#' Relative age and maturity bias in a squad
#'
#' Shows whether a squad has more athletes born early in the selection year, and more early maturers, than expected. These are two separate biases, so a squad can have one without the other. To see both use **`plot_selection_bias()`**
#'
#' @details
#' **Relative age.** Without bias, about 25% of athletes would be born in each quarter. Small squads vary a lot by chance, so `Lower %` and `Upper %` give the range expected 95% of the time. A squad outside that range probably has a bias.
#'
#' **Maturity.** `Biological - Chronological Age` is the average from `maturity_timing()`. Without bias it would be near 0 for males. For females it would be about -0.2 to -0.5, because of a difference between the methods explained in `maturity_timing()`, so values near 0 already suggest a bias. Averages come from children in the United States, so a small difference may also reflect the population.
#'
#' Look at one age group at a time if you can. A bias in one group can be hidden by the others.
#'
#' @param data A data frame with one row per athlete. See data_academy for formatting reference.
#' @param season_start The month when the selection year starts. 1 for January, 9 for September.
#' @return A data frame with one row per gender and birth quarter, plus one for all athletes of that gender, and the following columns:
#'  \describe{
#'          \item{Gender}{The gender of the athletes}
#'          \item{`Birth Quarter`}{From Q1, the oldest, to Q4, the youngest}
#'          \item{Athletes}{The number of athletes}
#'          \item{`% Athletes`}{As % of the athletes of that gender}
#'          \item{`Lower %`, `Upper %`}{The range expected without bias}
#'          \item{Early, `On time`, Late, Mature}{The number of athletes by maturity timing}
#'          \item{`Biological - Chronological Age`}{The average, in years. Athletes above 99% of adult height are not included.}
#'     }
#'
#' @references
#'     - Hill, M., Scott, S., Malina, R.M., McGee, D., & Cumming, S.P., 2020. Relative age and maturation selection biases in academy football. Journal of Sports Sciences, 38(11-12), 1359-1367.
#'     - Fitzgerald, F., Campbell, M., Kearney, P.E., & Cumming, S., 2024. Exploring the existence, strength, and independence of relative age and maturation selection biases: a case study in Gaelic football talent development programmes. Annals of Human Biology, 51(1), 2349040.
#'
#' @export
#' @examples
#' selection_bias(data_academy)
#' selection_bias(data_academy, season_start = 9)
#'

selection_bias <- function(data, season_start = 1) {

  dat <- squad_timing(data, season_start)

  summarise <- function(rows, gender, quarter, total) {
    n <- sum(rows)
    expected <- if (quarter == "All") c(NA, NA) else stats::qbinom(c(0.025, 0.975), total, 0.25) / total * 100
    count <- function(timing) sum(dat$Timing[rows] %in% timing)
    ahead <- dat$Ahead[rows & !is.na(dat$Ahead)]
    data.frame(Gender = gender, `Birth Quarter` = quarter, Athletes = n,
               `% Athletes` = round(n / total * 100, 1),
               `Lower %` = round(expected[1], 1), `Upper %` = round(expected[2], 1),
               Early = count("Early"), `On time` = count("On time"),
               Late = count("Late"), Mature = count("Mature"),
               `Biological - Chronological Age` = if (length(ahead) > 0) round(mean(ahead), 1) else NA_real_,
               check.names = FALSE)
  }

  do.call(rbind, lapply(sort(unique(dat$Gender)), function(gender) {
    own <- dat$Gender == gender
    quarters <- lapply(1:4, function(q) summarise(own & dat$Quarter == q, gender, paste0("Q", q), sum(own)))
    do.call(rbind, c(quarters, list(summarise(own, gender, "All", sum(own)))))
  }))
}

# One row per athlete with birth position, timing and years ahead of average
squad_timing <- function(data, season_start) {
  data <- check_data(data)
  check_one_row(data)
  born <- data$`Date of Birth`
  usable <- !is.na(born) & !is.na(data$Gender)
  warn_athletes(data$Athlete, !usable, "Left out, because date of birth or gender is missing")
  data <- data[usable, ]
  if (nrow(data) == 0) stop("No athletes with a date of birth and gender.", call. = FALSE)

  timing <- maturity_timing(data)
  cbind(data.frame(Athlete = data$Athlete, Gender = data$Gender, Timing = timing$Timing,
                   Ahead = timing$`Biological - Chronological Age`),
        birth_position(data$`Date of Birth`, season_start))
}
