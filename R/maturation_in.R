#' Maturation and Biobanding Metrics
#'
#' This function returns a dataframe wih computed maturation metrics in inches calculated from the raw data imported by the user. See references for further details about the methodology behind each metric.
#' For the same table in centimeters use `maturation_cm()`
#'
#' @param data A data frame. See data_sample for formatting reference.
#' @details
#' Athletes are never dropped. If a measurement is missing, or the athlete is outside the ages covered by the Khamis-Roche method (4 to 17.5), the metrics that can't be calculated are `NA` and a warning names the athletes affected.
#'
#' `Gender` must be `"Male"` or `"Female"` (`"M"` and `"F"` also work, in any case). Other values are an error.
#'
#' @return A data frame with the following columns:
#'  \describe{
#'          \item{Athlete}{A chracter string. The name of the athlete}
#'          \item{Gender}{A character String. The gender of the athlete}
#'          \item{`Testing Date`}{A date. The data collection date for each athlete}
#'          \item{`Birth Year`}{The year of birth for every athlete}
#'          \item{Quarter}{The yearly quarter in which athletes were born}
#'          \item{Age}{Age in years at the time of testing}
#'          \item{`Height (IN)`}{The height in inches for each athlete at the time of testing}
#'          \item{`Estimated Adult Height (IN)`}{The estimated adult height in inches of the athlete using the Khamis-Roche method. See references for further details.}
#'          \item{`% Adult Height`}{Their current height expressed as %, compared to their predicted adult height}
#'          \item{`Remaining Growth (IN)`}{The difference between their predicted adult height and current height, in inches}
#'          \item{`Maturity Offset (years)`}{Difference between their current age and their estimated age at PHV, espressed in years.}
#'          \item{`Age @ PHV`}{The estimated age of the player at the time of Peak Height Velocity. Calculated using the Mirwald equation. See references for further details.}
#'          \item{`Maturity Category`}{Categries for bio-banding based on the work from Cumming et al, 2017. See references for further details.}
#'     }
#'
#'
#' @references
#'     - Khamis, H. J., & Roche, A. F, 1994. Predicting adult height without using skeletal age: The Khamis-Roche method. Pediatrics, 94, 504–507. Weight coefficients as corrected in the erratum, Pediatrics, 1995, 95(3), 457
#'     - Sean P. Cumming, Rhodri S. Lloyd, John L. Oliver, Joey C. Eisenmann & Robert M. Malina, 2017. Bio-banding in Sport: Applications to competition, talent identification and strength and conditioning of youth athletes, National Strength and Conditioning Association, vol.39, 2
#'     - Mirwald, R.L., Baxter-Jones, A.D.G., Bailey, D.A., & Beunen, G.P., 2002. An assessment of maturity from anthropometric measurements. Medicine and Science Sports Exercise, 34,4, pp. 689–694.
#'     - Johnson DM, Williams S, Bradley B, Sayer S, Fisher JM. Growing pains : Maturity associated variation in injury risk in academy football. Eur J Sport Sci . 2019:1–9.
#'
#' @export
#' @examples
#' maturation_cm(data_sample)
#'

maturation_in <- function(data) {
  compute_maturation(data, "IN")
}
