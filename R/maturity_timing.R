# Height-for-age z-score from the CDC growth charts (LMS method)
height_z <- function(age, male, height) {
  z <- rep(NA_real_, length(age))
  for (gender in c("Male", "Female")) {
    chart <- matuR::curves[matuR::curves$Gender == gender, ]
    i <- which(male == (gender == "Male") & !is.na(age))
    at <- function(column) stats::approx(chart$Agemos, chart[[column]], age[i] * 12)$y
    l <- at("Power")
    z[i] <- ((height[i] / at("Median"))^l - 1) / (l * at("CV"))
  }
  z
}

# The age at which the median child in the CDC charts has reached `percent` of
# adult height (the median at 20). Not defined above 99%, where the curve is
# too flat; `mature` holds the age at which 99% is reached.
biological_age <- function(male, percent) {
  age <- mature <- rep(NA_real_, length(percent))
  for (gender in c("Male", "Female")) {
    chart <- matuR::curves[matuR::curves$Gender == gender, ]
    reference <- chart$P50 / max(chart$P50) * 100
    i <- which(male == (gender == "Male"))
    age[i] <- stats::approx(reference, chart$Agemos / 12, percent[i])$y
    mature[i] <- stats::approx(reference, chart$Agemos / 12, 99)$y
  }
  age[which(percent > 99)] <- NA
  data.frame(age = age, mature = mature)
}

#' Biological age, maturity timing and height percentile
#'
#' Compares each athlete with the average child of the same age. Biological age is the age at which the average child has reached the same % of adult height. To see it against chronological age use **`plot_biological_age()`**
#'
#' @details
#' Averages come from the CDC growth charts for the United States (see `curves`), so other populations may not be well represented. The % of adult height uses the Khamis-Roche prediction.
#'
#' **Girls come out slightly behind.** The two sources don't match exactly: Khamis-Roche predicts an average girl to be about 1 cm taller than in the growth charts. A completely average girl therefore gets a biological age 0.2 to 0.5 years below her real age, most of all from age 13. For boys the difference is under 0.2 years.
#'
#' Timing is `"Early"` when biological age is more than 1 year ahead of chronological age, `"Late"` when it is more than 1 year behind, and `"On time"` otherwise.
#'
#' Above 99% of adult height, biological age is `NA` because growth is almost finished. Timing is then `"Early"` if the athlete got there more than 1 year before the average child, and `"Mature"` otherwise.
#'
#' @param data A data frame. See data_sample for formatting reference.
#' @return A data frame with the following columns:
#'  \describe{
#'          \item{Athlete}{The name of the athlete}
#'          \item{Gender}{The gender of the athlete}
#'          \item{Age}{Age in years at the time of testing}
#'          \item{`Height (CM)`}{The height in cms at the time of testing}
#'          \item{`Height Percentile`}{Height compared with the same age and gender, from 0 to 100}
#'          \item{`Height Z-Score`}{The same comparison in standard deviations from the average}
#'          \item{`% Adult Height`}{Current height as % of predicted adult height}
#'          \item{`Biological Age`}{In years}
#'          \item{`Biological - Chronological Age`}{In years. Positive when ahead of the average child.}
#'          \item{Timing}{Early, On time, Late or Mature}
#'     }
#'
#' @export
#' @examples
#' maturity_timing(data_sample)
#'

maturity_timing <- function(data) {

  data <- check_data(data)
  m <- measurements(data)
  adult <- adult_height(m)
  percent <- m$height / adult * 100
  biological <- biological_age(m$male, percent)
  ahead <- biological$age - m$age
  z <- height_z(m$age, m$male, m$height)

  warn_adult_height(data, adult)

  nearly_adult <- !is.na(percent) & percent > 99
  timing <- ifelse(ahead > 1, "Early", ifelse(ahead < -1, "Late", "On time"))
  timing[nearly_adult] <- ifelse(biological$mature - m$age > 1, "Early", "Mature")[nearly_adult]

  out <- data[c("Athlete", "Gender")]
  out$Age <- round(m$age, 1)
  out$`Height (CM)` <- round(m$height, 1)
  out$`Height Percentile` <- round(stats::pnorm(z) * 100)
  out$`Height Z-Score` <- round(z, 2)
  out$`% Adult Height` <- round(percent, 1)
  out$`Biological Age` <- round(biological$age, 1)
  out$`Biological - Chronological Age` <- round(ahead, 1)
  out$Timing <- timing

  out
}
