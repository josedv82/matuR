#' % Adult Height vs Maturity Offset in Years
#'
#' This function returns a scatterplot showing the % of adult height vs the maturity offset `(in years)`. The shaded areas are the `"phv"` bands from `bio_bands()`: below 88%, 88 to 95% and above 95%. Athletes are named if there are 30 or fewer.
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

  many <- nrow(dat) > many_athletes

  # Widen the default ranges when an athlete falls outside them
  left <- min(-3, floor(dat$`Maturity Offset (years)`))
  right <- max(3, ceiling(dat$`Maturity Offset (years)`))
  bottom <- min(80, floor(dat$`% Adult Height`) - 1)
  top <- max(101, dat$`% Adult Height` + 0.5)
  header <- top + (top - bottom) * 0.05
  shades <- blue_shades(3)

  band <- function(ymin, ymax, fill, label) {
    list(ggplot2::annotate("rect", xmin = left, xmax = right, ymin = ymin, ymax = ymax, fill = fill, color = "white", linewidth = 0.7),
         ggplot2::annotate("text", x = left + 0.12, y = ymax - 0.5, label = label, hjust = 0, vjust = 1, size = 3, color = ink_soft))
  }
  stage <- function(x, label) {
    ggplot2::annotate("text", x = x, y = header, label = label, size = 3.3, fontface = "bold", color = ink)
  }

  ggplot2::ggplot(dat, ggplot2::aes(x = `Maturity Offset (years)`, y = `% Adult Height`)) +
    band(bottom, 88, shades[1], "Below 88%") +
    band(88, 95, shades[2], "88 to 95%") +
    band(95, top, shades[3], "Above 95%") +
    ggplot2::annotate("segment", x = c(-1, 1), xend = c(-1, 1), y = bottom, yend = header + 0.4, color = "white", linewidth = 1) +
    stage((left - 1) / 2, "Before growth spurt") + stage(0, "Growth spurt") + stage((right + 1) / 2, "After growth spurt") +
    (if (!many) point_names(dat)) +
    ring_point(shape = 21, fill = blue_dark) +
    ggplot2::scale_x_continuous(limits = c(left, right), breaks = seq(left, right, by = 1), expand = c(0, 0),
                                labels = function(x) ifelse(x == 0, "PHV", sprintf("%+d", as.integer(x)))) +
    ggplot2::scale_y_continuous(limits = c(bottom, header + 0.8), breaks = seq(0, 100, by = 5), expand = c(0, 0)) +
    ggplot2::labs(title = "Puberty stages", subtitle = "% of predicted adult height, and years from the growth spurt",
                  x = "Years from PHV", y = "% of predicted adult height",
                  caption = if (many) paste("Names are only shown for up to", many_athletes, "athletes")) +
    theme_matur(grid = "none")

}
