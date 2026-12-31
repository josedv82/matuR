#' Growth rate between visits
#'
#' Calculates how fast each athlete is growing, in cms and kgs per year, from repeated measurements. To see it over time use **`plot_growth_rate()`**
#'
#' @details
#' Each visit is compared with the most recent earlier visit that is at least `min_days` before. Short gaps are unreliable: with 3 months between visits, an error of 0.5 cms in height changes the growth rate by 2 cms per year. Longer gaps are more reliable but can hide a short spurt.
#'
#' `Growth Status` is `"Fast"` above 7.2 cms per year, `"Slow"` below 3.5, and `"Moderate"` in between. These cut-offs come from injuries in male football academy players (Monasterio et al., 2024), so take care with other groups.
#'
#' @param data A data frame with one row per athlete and visit. See data_visits for formatting reference.
#' @param min_days The minimum number of days between the two visits compared.
#' @return A data frame with one row per athlete and visit, and the following columns:
#'  \describe{
#'          \item{Athlete}{The name of the athlete}
#'          \item{Gender}{The gender of the athlete}
#'          \item{`Testing Date`}{The date of the visit}
#'          \item{Age}{Age in years at the visit}
#'          \item{`Height (CM)`, `Weight (KG)`}{The measurements at the visit}
#'          \item{Days}{Days since the visit it is compared with. `NA` when there is none.}
#'          \item{`Height Change (CM)`, `Weight Change (KG)`}{The change since that visit}
#'          \item{`Growth Rate (CM/year)`, `Weight Gain (KG/year)`}{The same changes per year}
#'          \item{`Growth Status`}{Slow, Moderate or Fast}
#'     }
#'
#' @references
#'     - Monasterio, X., et al., 2024. The combined effects of growth and maturity status on injury risk in an elite football academy. Biology of Sport, 41(1), 235-244.
#'
#' @export
#' @examples
#' growth_rate(data_visits)
#'

growth_rate <- function(data, min_days = 90) {

  if (!is.numeric(min_days) || length(min_days) != 1 || is.na(min_days) || min_days < 1) {
    stop("`min_days` must be a single number of days, 1 or more.", call. = FALSE)
  }
  data <- check_visits(data)
  m <- measurements(data)
  day <- as.numeric(data$`Testing Date`)

  # The row each visit is compared with
  before <- vapply(seq_along(day), function(i) {
    earlier <- which(data$Athlete == data$Athlete[i] & day <= day[i] - min_days & !is.na(m$height))
    if (length(earlier) == 0) NA_integer_ else max(earlier)
  }, integer(1))

  days <- day - day[before]
  height <- m$height - m$height[before]
  weight <- m$weight - m$weight[before]
  rate <- round(height / days * 365.25, 1)

  out <- data[c("Athlete", "Gender", "Testing Date")]
  out$Age <- round(m$age, 1)
  out$`Height (CM)` <- round(m$height, 1)
  out$`Weight (KG)` <- round(m$weight, 1)
  out$Days <- days
  out$`Height Change (CM)` <- round(height, 1)
  out$`Growth Rate (CM/year)` <- rate
  out$`Weight Change (KG)` <- round(weight, 1)
  out$`Weight Gain (KG/year)` <- round(weight / days * 365.25, 1)
  out$`Growth Status` <- factor(ifelse(rate > 7.2, "Fast", ifelse(rate < 3.5, "Slow", "Moderate")),
                                c("Slow", "Moderate", "Fast"))
  rownames(out) <- NULL

  out
}
