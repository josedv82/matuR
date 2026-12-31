#' Correct parents' heights that were not measured
#'
#' People tend to say they are taller than they are. This function corrects parents' heights that were reported by the parents instead of measured, with the equations from Epstein et al. (1995). Use the result with any other function in the package.
#'
#' @details
#' Heights are corrected in inches and returned in cms. The correction usually takes off about 1.5 to 2.5 cms for fathers and up to 1.5 cms for mothers. The paper doesn't state the unit: we use inches because, in cms, it would take off about 5 cms from everyone.
#'
#' The equations come from over 1000 measured and reported heights of people taking part in weight control programmes in the United States, so they may not suit every group. Measuring parents is always better. Don't use this function with measured heights.
#'
#' @param data A data frame. See data_sample for formatting reference.
#' @param parents Which parents' heights were reported: `"mother"`, `"father"` or both.
#' @return The same data frame with corrected parents' heights.
#'
#' @references
#'     - Epstein, L.H., Valoski, A.M., Kalarchian, M.A., & McCurley, J., 1995. Do children lose and maintain weight easier than adults: a comparison of child and parent weight changes from six months to ten years. Obesity Research, 3(5), 411-417.
#'
#' @export
#' @examples
#' maturation_cm(adjust_parent_heights(data_sample))
#' adjust_parent_heights(data_sample, parents = "father")
#'

adjust_parent_heights <- function(data, parents = c("mother", "father")) {

  parents <- match.arg(parents, several.ok = TRUE)
  check_data(data)

  if ("mother" %in% parents) {
    data$`Mothers Height (CM)` <- 2.803 * cm_per_in + 0.953 * data$`Mothers Height (CM)`
  }
  if ("father" %in% parents) {
    data$`Fathers Height (CM)` <- 2.316 * cm_per_in + 0.955 * data$`Fathers Height (CM)`
  }

  data
}
