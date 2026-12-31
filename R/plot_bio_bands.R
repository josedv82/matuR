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
  shades <- grDevices::colorRampPalette(c("grey95", "skyblue3"))(length(scheme$labels))

  ggplot2::ggplot(dat) +
    ggplot2::geom_rect(data = areas, ggplot2::aes(xmin = Start, xmax = End, ymin = -Inf, ymax = Inf, fill = Band)) +
    ggplot2::geom_segment(ggplot2::aes(x = `Lower %`, xend = `Upper %`, y = Athlete, yend = Athlete), color = "grey30") +
    ggplot2::geom_point(ggplot2::aes(x = `% Adult Height`, y = Athlete, shape = Certainty), size = 2.5, fill = "white") +
    ggplot2::facet_wrap(~Gender, scales = "free_y") +
    ggplot2::scale_fill_manual(values = shades) +
    ggplot2::scale_shape_manual(name = "", values = c("Clear" = 19, "Borderline" = 21), drop = FALSE) +
    ggplot2::scale_x_continuous(expand = c(0, 0)) +
    ggplot2::ylab("") + ggplot2::xlab("\n % Adult Height") +
    ggplot2::labs(title = "Bio-Bands", subtitle = paste0("% of predicted adult height, with an error of ", error, " cm either side \n")) +
    ggplot2::theme_light() +
    ggplot2::theme(axis.title.x = ggplot2::element_text(color = "grey50", hjust = 1),
          plot.subtitle = ggplot2::element_text(color = "grey50"),
          panel.grid = ggplot2::element_blank(),
          strip.background = ggplot2::element_rect(fill = "black"),
          panel.spacing = ggplot2::unit(2, "lines"),
          legend.position = "bottom", legend.box = "vertical")

}
