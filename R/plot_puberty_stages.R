#' % Adult Height vs Maturity Offset in Years
#'
#' This function returns a scatterplot showing the % of adult height vs the maturity offset `(in years)`. The shaded areas are the `"phv"` bands from `bio_bands()`: below 88%, 88 to 95% and above 95%.
#'
#' @param data A data frame. The object containing the raw data we wish to analize.
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_puberty_stages(data_sample)
#'

plot_puberty_stages <- function(data) {

  dat <- maturation_cm(data) %>%
    dplyr::filter(!is.na(`Maturity Offset (years)`), !is.na(`% Adult Height`))

  # Widen the default ranges when an athlete falls outside them
  left <- min(-4, floor(dat$`Maturity Offset (years)`))
  right <- max(4.5, dat$`Maturity Offset (years)` + 0.5)
  bottom <- min(83, floor(dat$`% Adult Height`) - 1)
  top <- max(102, dat$`% Adult Height` + 1)
  names_at <- right + 0.4

  band <- function(ymin, ymax, ...) {
    ggplot2::annotate("rect", xmin = -Inf, xmax = right, ymin = ymin, ymax = ymax, ...)
  }

  ggplot2::ggplot(dat, ggplot2::aes(x = `Maturity Offset (years)`, y = `% Adult Height`, label = Athlete)) +
    band(100, top, fill = "black") +
    band(-Inf, 88, fill = "gray", alpha = 0.4) +
    band(88, 95, fill = "gray", alpha = 0.6) +
    band(95, 100, fill = "gray", alpha = 0.8) +
    ggplot2::annotate("text", x = 0, y = 101, label = "Growth Spurt", size = 3, color = "white") +
    ggplot2::annotate("text", x = (left - 1) / 2, y = 101, label = "Pre-Puberty", size = 3, color = "white") +
    ggplot2::annotate("text", x = (right + 1) / 2, y = 101, label = "Post-Puberty", size = 3, color = "white") +
    ggplot2::annotate("text", x = left, y = 85, label = "< 88%", size = 3, color = "black") +
    ggplot2::annotate("text", x = left, y = 91.5, label = "88-95%", size = 3, color = "black") +
    ggplot2::annotate("text", x = left, y = 97.5, label = "> 95%", size = 3, color = "black") +
    ggplot2::geom_vline(xintercept = c(-1, 1), color = "white") +
    ggrepel::geom_text_repel(nudge_x = names_at - dat$`Maturity Offset (years)`, direction = "y", hjust = 0,
                             segment.size = 0.2, segment.color = "grey50", min.segment.length = 0,
                             box.padding = 0.1, max.overlaps = Inf, seed = 1, size = 3, color = "black") +
    ggplot2::geom_point(size = 2.5, alpha = 0.5, color = "red", shape = 21) +
    ggplot2::scale_y_continuous(limits = c(bottom, top)) +
    ggplot2::scale_x_continuous(limits = c(left, right + 2), breaks = seq(left, floor(right), by = 1)) +
    ggplot2::ylab("% Adult Height \n") + ggplot2::xlab("\n Maturity Offset (Years)") +
    ggplot2::ggtitle("\n % Predicted Adult Height", subtitle = "       Maturity Offset \n") +
    ggplot2::theme_light() +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
          panel.border = ggplot2::element_blank(),
          axis.title.x = ggplot2::element_text(color = "grey", hjust = 0.8),
          axis.title.y = ggplot2::element_text(color = "grey", hjust = 0.8),
          axis.text.y = ggplot2::element_blank(),
          axis.ticks.y = ggplot2::element_blank(),
          plot.subtitle = ggplot2::element_text(color = "darkgray"))

}
