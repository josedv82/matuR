band_schemes <- list(
  pubertal = list(Male = c(85, 90, 95), Female = c(85, 90, 95),
                  labels = c("Pre-Pubertal", "Early Pubertal", "Mid-Pubertal", "Late Pubertal")),
  phv = list(Male = c(88, 95), Female = c(88, 95)),
  phv_wide = list(Male = c(85, 96), Female = c(85, 96)),
  phv_narrow = list(Male = c(90, 96), Female = c(90, 96)),
  phv_by_gender = list(Male = c(89, 92), Female = c(91, 96))
)

# Returns list(Male, Female, labels) from a scheme name or a vector of cut-offs
get_bands <- function(bands, labels = NULL) {
  if (is.character(bands)) {
    scheme <- band_schemes[[match.arg(bands, names(band_schemes))]]
  } else if (is.numeric(bands) && length(bands) > 0 && !anyNA(bands) &&
             !is.unsorted(bands, strictly = TRUE)) {
    scheme <- list(Male = bands, Female = bands)
  } else {
    stop("`bands` must be the name of a scheme or increasing cut-offs such as c(88, 95).", call. = FALSE)
  }

  n <- length(scheme$Male) + 1
  if (!is.null(labels)) scheme$labels <- labels
  if (is.null(scheme$labels)) {
    scheme$labels <- if (n == 3) c("Pre-PHV", "Circa-PHV", "Post-PHV") else paste("Band", seq_len(n))
  }
  if (length(scheme$labels) != n || anyDuplicated(scheme$labels)) {
    stop("`labels` must have ", n, " different names, one per band.", call. = FALSE)
  }
  scheme
}

# Bands include their lower cut-off
assign_band <- function(percent, gender, scheme) {
  index <- rep(NA_integer_, length(percent))
  for (g in c("Male", "Female")) {
    i <- which(gender == g & !is.na(percent))
    index[i] <- findInterval(percent[i], scheme[[g]]) + 1L
  }
  factor(scheme$labels[index], levels = scheme$labels)
}

#' Group athletes into bio-bands
#'
#' Groups athletes by % of predicted adult height. There is no single agreed set of bands, so several published ones are included and you can also use your own. To see the groups use **`plot_bio_bands()`**
#'
#' @details
#' Schemes for `bands`, as % of adult height:
#' \describe{
#'    \item{`"pubertal"`}{Below 85, 85 to 90, 90 to 95, and 95 or above. The same categories as `maturation_cm()`.}
#'    \item{`"phv"`}{Growth spurt from 88 to 95 (Monasterio et al., 2024).}
#'    \item{`"phv_wide"`}{Growth spurt from 85 to 96 (Parr et al., 2020). Less likely to miss the spurt.}
#'    \item{`"phv_narrow"`}{Growth spurt from 90 to 96.}
#'    \item{`"phv_by_gender"`}{Growth spurt from 89 to 92 for males and 91 to 96 for females, as used in youth handball.}
#' }
#' An athlete exactly on a cut-off goes into the higher band.
#'
#' Predicted adult height has an error, so an athlete near a cut-off could belong to the next band. `Borderline` is `TRUE` when changing the predicted adult height by `error` cms either way would change the band. The default, 2 cms, is about the median error of the Khamis-Roche method. Larger errors are common, so use judgement with these athletes.
#'
#' @param data A data frame. See data_sample for formatting reference.
#' @param bands The name of a scheme (see Details), or a vector of increasing cut-offs such as `c(88, 95)`.
#' @param labels Optional names for the bands, from least to most mature.
#' @param error The error in predicted adult height, in cms, used to find borderline athletes.
#' @return A data frame with the following columns:
#'  \describe{
#'          \item{Athlete}{The name of the athlete}
#'          \item{Gender}{The gender of the athlete}
#'          \item{Age}{Age in years at the time of testing}
#'          \item{`% Adult Height`}{Current height as % of predicted adult height}
#'          \item{`Lower %`, `Upper %`}{The range of % of adult height given `error`}
#'          \item{Band}{The bio-band, as an ordered set of levels}
#'          \item{Borderline}{Whether the athlete could belong to another band}
#'     }
#'
#' @references
#'     - Cumming, S.P., Lloyd, R.S., Oliver, J.L., Eisenmann, J.C., & Malina, R.M., 2017. Bio-banding in sport. Strength and Conditioning Journal, 39(2), 34-47.
#'     - Monasterio, X., et al., 2024. The combined effects of growth and maturity status on injury risk in an elite football academy. Biology of Sport, 41(1), 235-244.
#'     - Parr, J., et al., 2020. Predicting the timing of the peak of the pubertal growth spurt in elite youth soccer players: evaluation of methods. Annals of Human Biology, 47(4), 400-408.
#'
#' @export
#' @examples
#' bio_bands(data_sample)
#' bio_bands(data_sample, bands = "phv")
#' bio_bands(data_sample, bands = c(87, 93), labels = c("Before", "During", "After"))
#'

bio_bands <- function(data, bands = "pubertal", labels = NULL, error = 2) {

  scheme <- get_bands(bands, labels)
  if (!is.numeric(error) || length(error) != 1 || is.na(error) || error < 0) {
    stop("`error` must be a single number of cms, 0 or more.", call. = FALSE)
  }

  data <- check_data(data)
  m <- measurements(data)
  adult <- adult_height(m)
  warn_adult_height(data, adult)

  # Rounded first, so bands always agree with the percentages shown
  percent <- round(m$height / adult * 100, 1)
  lower <- round(m$height / (adult + error) * 100, 1)
  upper <- round(m$height / (adult - error) * 100, 1)

  out <- data[c("Athlete", "Gender")]
  out$Age <- round(m$age, 1)
  out$`% Adult Height` <- percent
  out$`Lower %` <- lower
  out$`Upper %` <- upper
  out$Band <- assign_band(percent, data$Gender, scheme)
  out$Borderline <- assign_band(lower, data$Gender, scheme) != assign_band(upper, data$Gender, scheme)

  out
}
