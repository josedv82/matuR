#' Predicted Height Plot (cms)
#'
#' This function returns a ggplot object showing the predicted adult height for each athlete in the dataset. The bars show the error reported for the Khamis-Roche method: 2.1 inches either side for males and 1.7 for females.
#' For the same plot in inches use **`plot_predicted_height_in()`**
#'
#' @param data A data frame. The object containing the raw data we wish to analize.
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_predicted_height_cm(data_sample)
#'

plot_predicted_height_cm <- function(data) {

  dat <- maturation_cm(data) %>%
    dplyr::filter(!is.na(`Estimated Adult Height (CM)`)) %>%
    dplyr::mutate(Error = ifelse(Gender == "Male", 2.1 * cm_per_in, 1.7 * cm_per_in))

  draw_predicted_height(dat, "Estimated Adult Height (CM)", "cm")

}

# Shared by the two units
draw_predicted_height <- function(dat, column, unit) {
  dat$Adult <- dat[[column]]
  dat$Athlete <- stats::reorder(dat$Athlete, dat$Adult)

  ggplot2::ggplot(dat, ggplot2::aes(x = Adult, y = Athlete)) +
    ggplot2::geom_segment(ggplot2::aes(x = Adult - Error, xend = Adult + Error, yend = Athlete),
                          color = "#b6d5f8", linewidth = 2.2, lineend = "round") +
    ring_point(shape = 21, fill = blue) +
    ggplot2::geom_text(ggplot2::aes(x = Adult + Error, label = formatC(Adult, 1, format = "f")),
                       hjust = 0, nudge_x = if (unit == "cm") 1 else 0.4, size = 3, color = ink) +
    ggplot2::facet_wrap(~Gender, scales = "free_y") +
    ggplot2::scale_x_continuous(breaks = seq(0, 300, by = if (unit == "cm") 10 else 4),
                                expand = ggplot2::expansion(mult = c(0.04, 0.16))) +
    ggplot2::labs(title = "Predicted adult height", subtitle = "Bars show the likely range for each athlete",
                  x = paste0("Adult height (", unit, ")"), y = NULL) +
    theme_matur()
}
