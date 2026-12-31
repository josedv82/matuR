#' Biological vs chronological age plot
#'
#' This function returns a ggplot object comparing biological and chronological age. Athletes above the line are ahead of the average child of their age, and those below are behind. The shaded area is within 1 year. See **`maturity_timing()`** for how biological age is calculated.
#'
#' Athletes above 99% of adult height are not shown, because their growth is almost finished and biological age can't be estimated. The caption says how many.
#'
#' @param data A data frame. The object containing the raw data we wish to analyze.
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_biological_age(data_sample)
#'

plot_biological_age <- function(data) {

  all <- maturity_timing(data)
  grown <- sum(all$`% Adult Height` > 99 & is.na(all$`Biological Age`), na.rm = TRUE)
  dat <- all %>% dplyr::filter(!is.na(`Biological Age`))

  range <- if (nrow(dat) > 0) range(dat$Age, dat$`Biological Age`) + c(-0.5, 0.5) else c(8, 18)
  area <- data.frame(Age = range + c(-2, 2))

  ggplot2::ggplot(dat, ggplot2::aes(x = Age, y = `Biological Age`)) +
    ggplot2::geom_ribbon(data = area, ggplot2::aes(x = Age, ymin = Age - 1, ymax = Age + 1), inherit.aes = FALSE, fill = "grey90") +
    ggplot2::geom_abline(slope = 1, intercept = 0, color = "grey50", linetype = 2) +
    ggplot2::geom_point(ggplot2::aes(color = Timing, shape = Gender), size = 3) +
    ggrepel::geom_text_repel(ggplot2::aes(label = Athlete), size = 3, seed = 1, max.overlaps = Inf, segment.color = "grey60") +
    # ggplot2 4 warns about named colours when there are no points
    (if (nrow(dat) > 0) ggplot2::scale_color_manual(values = c("Early" = "darkorange2", "On time" = "deepskyblue4", "Late" = "purple4"))) +
    ggplot2::coord_fixed(xlim = range, ylim = range) +
    ggplot2::ylab("Biological Age (Years) \n") + ggplot2::xlab("\n Chronological Age (Years)") +
    ggplot2::labs(title = "Biological vs Chronological Age",
                  subtitle = "Compared with the average child in the United States \n",
                  caption = if (grown > 0) paste("Not shown, above 99% of adult height:", grown)) +
    ggplot2::theme_light() +
    ggplot2::theme(axis.title = ggplot2::element_text(color = "grey50", hjust = 1),
          plot.subtitle = ggplot2::element_text(color = "grey50"),
          plot.caption = ggplot2::element_text(color = "grey50"),
          panel.grid.minor = ggplot2::element_blank(),
          panel.grid.major = ggplot2::element_line(linetype = 2))

}
