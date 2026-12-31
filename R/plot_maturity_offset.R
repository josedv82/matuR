#' Maturity Offset Plot
#'
#' This function returns a lollipop ggplot object showing the offset in years from current age to estimated age at PHV for each athlete in the dataset.
#'
#' Refer to references cited on this package for further details on how these metrics are calculated.
#'
#'
#' @param data A data frame. The object containing the raw data we wish to analize.
#' @return A lolliplot plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_maturity_offset(data_sample)
#'

plot_maturity_offset <- function(data) {

  dat <- maturation_cm(data) %>%
    dplyr::filter(!is.na(`Maturity Offset (years)`)) %>%
    dplyr::mutate(Type = ifelse(`Maturity Offset (years)` > 0, "After PHV", "Before PHV"),
                  Label = ifelse(`Maturity Offset (years)` == 0, "0", sprintf("%+.1f", `Maturity Offset (years)`)),
                  Side = ifelse(`Maturity Offset (years)` > 0, 1, -1),
                  Athlete = stats::reorder(Athlete, `Maturity Offset (years)`))

  # Symmetric around PHV, and wide enough for every athlete
  limit <- max(3, ceiling(abs(dat$`Maturity Offset (years)`) + 0.4))

  ggplot2::ggplot(dat, ggplot2::aes(x = `Maturity Offset (years)`, y = Athlete)) +
    ggplot2::geom_segment(ggplot2::aes(xend = 0, yend = Athlete, color = Type), linewidth = 1.3, show.legend = FALSE) +
    ggplot2::geom_vline(xintercept = 0, color = ink_soft, linewidth = 0.5) +
    ring_point(ggplot2::aes(fill = Type), shape = 21) +
    ggplot2::geom_text(ggplot2::aes(x = `Maturity Offset (years)` + 0.16 * Side, label = Label, hjust = (1 - Side) / 2), size = 3, color = ink) +
    ggplot2::scale_color_manual(values = c("Before PHV" = blue, "After PHV" = orange)) +
    ggplot2::scale_fill_manual(values = c("Before PHV" = blue, "After PHV" = orange), breaks = c("Before PHV", "After PHV")) +
    ggplot2::scale_x_continuous(limits = c(-limit, limit), breaks = seq(-limit, limit, by = 1),
                                labels = function(x) ifelse(x == 0, "PHV", sprintf("%+d", as.integer(x)))) +
    ggplot2::labs(title = "Maturity offset", subtitle = "Years before or after the growth spurt", x = "Years from PHV", y = NULL) +
    ggplot2::guides(fill = ring_legend()) +
    theme_matur()

}
