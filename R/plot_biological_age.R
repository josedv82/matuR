#' Biological vs chronological age plot
#'
#' This function returns a ggplot object comparing biological and chronological age. Athletes above the line are ahead of the average child of their age, and those below are behind. The shaded area is within 1 year. See **`maturity_timing()`** for how biological age is calculated.
#'
#' Athletes above 99% of adult height are not shown, because their growth is almost finished and biological age can't be estimated. The caption says how many. With more than 30 athletes, only the early and late ones are named.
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

  many <- nrow(dat) > many_athletes
  named <- !many | dat$Timing != "On time"
  notes <- c(if (many) "Only early and late athletes are named",
             if (grown > 0) paste("Not shown, above 99% of adult height:", grown))

  range <- if (nrow(dat) > 0) range(dat$Age, dat$`Biological Age`) + c(-0.5, 0.5) else c(8, 18)
  area <- data.frame(Age = range + c(-2, 2))

  ggplot2::ggplot(dat, ggplot2::aes(x = Age, y = `Biological Age`)) +
    ggplot2::geom_ribbon(data = area, ggplot2::aes(x = Age, ymin = Age - 1, ymax = Age + 1), inherit.aes = FALSE, fill = "#f3f3f3") +
    ggplot2::geom_abline(slope = 1, intercept = 0, color = neutral, linewidth = 0.4) +
    point_names(dat, named, ink_soft) +
    ring_point(ggplot2::aes(fill = Timing, shape = Gender)) +
    ggplot2::annotate("text", x = range[1] + 0.03 * diff(range), y = range[2] - 0.02 * diff(range), label = "Ahead of their age",
                      hjust = 0, vjust = 1, size = 3.2, fontface = "bold", color = ink_soft) +
    ggplot2::annotate("text", x = range[2] - 0.03 * diff(range), y = range[1] + 0.02 * diff(range), label = "Behind their age",
                      hjust = 1, vjust = 0, size = 3.2, fontface = "bold", color = ink_soft) +
    # ggplot2 4 warns about named colours and shapes when there are no points
    (if (nrow(dat) > 0) list(ggplot2::scale_fill_manual(values = timing_colors, breaks = names(timing_colors)),
                             ggplot2::scale_shape_manual(values = c("Female" = 21, "Male" = 24)))) +
    ggplot2::scale_x_continuous(breaks = seq(0, 30, by = 1)) +
    ggplot2::scale_y_continuous(breaks = seq(0, 30, by = 1)) +
    ggplot2::coord_fixed(xlim = range, ylim = range, expand = FALSE) +
    ggplot2::labs(title = "Biological and chronological age",
                  subtitle = "Compared with the average child in the United States.\nThe grey area is within 1 year",
                  x = "Chronological age (years)", y = "Biological age (years)",
                  caption = if (length(notes) > 0) paste(notes, collapse = ". ")) +
    ggplot2::guides(fill = ring_legend(order = 1), shape = ggplot2::guide_legend(override.aes = list(fill = ink_soft))) +
    theme_matur(grid = "xy")

}
