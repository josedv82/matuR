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
  column <- max(dat$Age, dat$`Age @ PHV`) + 0.9

  ggplot2::ggplot(dat, ggplot2::aes(y = Athlete)) +
    ggplot2::geom_segment(ggplot2::aes(x = Age, xend = `Age @ PHV`, yend = Athlete), color = "#d4d4d4", linewidth = 1.3) +
    ring_point(ggplot2::aes(x = `Age @ PHV`, fill = "Age at PHV"), shape = 21) +
    ring_point(ggplot2::aes(x = Age, fill = "Age now"), shape = 21) +
    ggplot2::geom_text(ggplot2::aes(x = column, label = Label), hjust = 1, size = 3.1, color = ink) +
    ggplot2::annotate("text", x = column, y = nrow(dat) + 1.1, label = "Years to PHV", hjust = 1, size = 3.1, fontface = "bold", color = ink) +
    ggplot2::scale_fill_manual(values = c("Age now" = ink, "Age at PHV" = blue), breaks = c("Age now", "Age at PHV")) +
    ggplot2::scale_y_discrete(expand = ggplot2::expansion(add = c(0.7, 1.7))) +
    ggplot2::scale_x_continuous(breaks = seq(0, 30, by = 1)) +
    ggplot2::labs(title = "Time to PHV", subtitle = "Age now and estimated age at the growth spurt. A minus means that it has passed",
                  x = "Age (years)", y = NULL) +
    ggplot2::guides(fill = ring_legend()) +
    theme_matur()

}
