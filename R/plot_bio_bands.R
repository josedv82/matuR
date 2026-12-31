#' Bio-bands plot
#'
#' This function returns a ggplot object with each athlete's % of predicted adult height over the bio-bands. Lines show the range given the error in predicted adult height. Hollow points are borderline: the athlete could belong to another band.
#'
#' @param data A data frame. The object containing the raw data we wish to analyze.
#' @inheritParams bio_bands
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_bio_bands(data_sample)
#' plot_bio_bands(data_sample, bands = "phv")
#'

plot_bio_bands <- function(data, bands = "pubertal", labels = NULL, error = 2) {

  scheme <- get_bands(bands, labels)
  dat <- bio_bands(data, bands = bands, labels = labels, error = error) %>%
    dplyr::filter(!is.na(Band)) %>%
    dplyr::mutate(Athlete = stats::reorder(Athlete, `% Adult Height`),
                  Certainty = factor(ifelse(Borderline, "Borderline", "Clear"), c("Clear", "Borderline")))

  # Shaded areas, one per band and gender
  left <- min(dat$`Lower %`, scheme$Male, scheme$Female) - 3
  right <- max(dat$`Upper %`, 101)
  areas <- do.call(rbind, lapply(unique(dat$Gender), function(gender) {
    cuts <- scheme[[gender]]
    data.frame(Gender = gender,
               Band = factor(scheme$labels, scheme$labels),
               Start = c(left, cuts), End = c(cuts, right))
  }))
  ggplot2::ggplot(dat) +
    ggplot2::geom_rect(data = areas, ggplot2::aes(xmin = Start, xmax = End, ymin = -Inf, ymax = Inf, fill = Band), color = "white", linewidth = 0.7) +
    ggplot2::geom_segment(ggplot2::aes(x = `Lower %`, xend = `Upper %`, y = Athlete, yend = Athlete), color = blue_dark, linewidth = 0.6) +
    ggplot2::geom_point(ggplot2::aes(x = `% Adult Height`, y = Athlete, shape = Certainty), size = 2.8, stroke = 0.9, color = blue_dark, fill = "white") +
    ggplot2::facet_wrap(~Gender, scales = "free_y") +
    ggplot2::scale_fill_manual(values = blue_shades(length(scheme$labels))) +
    ggplot2::scale_shape_manual(values = c("Clear" = 19, "Borderline" = 21), drop = FALSE) +
    ggplot2::scale_x_continuous(expand = c(0, 0), breaks = seq(0, 100, by = 5)) +
    ggplot2::labs(title = "Bio-bands", subtitle = paste0("Lines allow for an error of ", error, " cm in the predicted adult height"),
                  x = "% of predicted adult height", y = NULL) +
    ggplot2::guides(fill = ggplot2::guide_legend(order = 1), shape = ggplot2::guide_legend(order = 2)) +
    theme_matur(grid = "none") +
    ggplot2::theme(legend.box = "vertical", legend.spacing.y = ggplot2::unit(0, "pt"))

}
