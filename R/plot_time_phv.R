#' Time to PHV Dumbell Plot
#'
#' This function returns a dumbell plot showing the difference (in years) between current age and estimated age at PHV for each athlete in the dataset.
#'
#' Athletes are ordered by the difference between current and estimated age at PHV, as shown on the right of the plot, from highest to lowest.
#'
#' Check the references cited on this package for further details on how these metrics are calculated.
#'
#'
#' @param data A data frame. The object containing the raw data we wish to analize.
#' @return A dumbell plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_time_phv(data_sample)
#'

plot_time_phv <- function(data) {

  dat <- maturation_cm(data) %>%
    dplyr::filter(!is.na(`Maturity Offset (years)`)) %>%
    dplyr::mutate(Diff = -`Maturity Offset (years)`,
                  Label = ifelse(Diff == 0, "0", sprintf("%+.1f", Diff)),
                  Athlete = stats::reorder(Athlete, Diff))

  # The column of differences sits to the right of the oldest age shown
  column <- max(17, dat$Age + 0.6, dat$`Age @ PHV` + 0.6)

  ggplot2::ggplot(dat, ggplot2::aes(y = Athlete)) +
    ggplot2::annotate("rect", xmin = column - 0.2, xmax = Inf, ymin = -Inf, ymax = Inf, fill = "gray") +
    ggplot2::geom_segment(ggplot2::aes(x = Age, xend = `Age @ PHV`, yend = Athlete), color = "gray", linewidth = 1) +
    ggplot2::geom_point(ggplot2::aes(x = Age, color = "Current Age"), size = 3) +
    ggplot2::geom_point(ggplot2::aes(x = `Age @ PHV`, color = "Age @ PHV"), size = 3) +
    ggplot2::geom_text(ggplot2::aes(x = column, label = Label), fontface = "bold", size = 3, color = "black") +
    ggplot2::annotate("text", x = column, y = -0.2, label = "Diff", color = "white", size = 3) +
    ggplot2::annotate("text", x = column, y = -1, label = "") +
    ggplot2::scale_color_manual(name = "Time", values = c("Current Age" = "deepskyblue4", "Age @ PHV" = "deepskyblue3")) +
    ggplot2::ylab("Athlete \n") + ggplot2::xlab("\n Years") +
    ggplot2::labs(title = "Time to PHV", subtitle = "Length of time (in years) between Current Age and Age at PHV \n") +
    ggplot2::theme_light() +
    ggplot2::theme(axis.title.x = ggplot2::element_text(color = "grey", hjust = 0.9),
          axis.title.y = ggplot2::element_text(color = "grey", hjust = 1),
          plot.subtitle = ggplot2::element_text(color = "darkgray"),
          panel.grid.minor = ggplot2::element_blank(),
          panel.grid.major = ggplot2::element_line(linetype = 2),
          legend.title = ggplot2::element_text(face = "bold"))

}
