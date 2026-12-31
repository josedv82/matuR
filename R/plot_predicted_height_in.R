#' Predicted Height Plot (Inches)
#'
#' This function returns a ggplot object showing the predicted adult height in inches for each athlete in the dataset. The bars show the error reported for the Khamis-Roche method: 2.1 inches either side for males and 1.7 for females.
#' For the same plot in centimeters use **`plot_predicted_height_cm()`**
#'
#' @param data A data frame. The object containing the raw data we wish to analize.
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_predicted_height_in(data_sample)
#'

plot_predicted_height_in <- function(data) {

  dat <- maturation_in(data) %>%
    dplyr::filter(!is.na(`Estimated Adult Height (IN)`)) %>%
    dplyr::mutate(Error = ifelse(Gender == "Male", 2.1, 1.7))

  draw_predicted_height(dat, "Estimated Adult Height (IN)", "in")

}
