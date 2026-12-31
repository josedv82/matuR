#' Compare age at PHV across methods
#'
#' This function returns a ggplot object with each athlete's estimated age at PHV by every method, next to their current age. A long line means that the methods disagree, so the estimate is less certain. Methods agreeing does not make them right: they share the same limitations. See **`maturity_offset()`**
#'
#' @param data A data frame. The object containing the raw data we wish to analyze.
#' @inheritParams maturity_offset
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_phv_methods(data_sample)
#'

plot_phv_methods <- function(data, methods = c("mirwald", "moore1", "moore2", "fransen")) {

  dat <- maturity_offset(data, methods = methods) %>%
    dplyr::filter(!is.na(`Age @ PHV`)) %>%
    dplyr::mutate(Method = factor(Method, unname(offset_methods)),
                  Lowest = stats::ave(`Age @ PHV`, Athlete, FUN = min),
                  Highest = stats::ave(`Age @ PHV`, Athlete, FUN = max),
                  Athlete = stats::reorder(Athlete, `Age @ PHV`))

  ggplot2::ggplot(dat, ggplot2::aes(x = `Age @ PHV`, y = Athlete)) +
    ggplot2::geom_segment(ggplot2::aes(x = Lowest, xend = Highest, yend = Athlete), color = "grey70") +
    ggplot2::geom_point(ggplot2::aes(x = Age), shape = 124, size = 4, color = "grey30") +
    ggplot2::geom_point(ggplot2::aes(color = Method, shape = Method), size = 2.5, alpha = 0.9) +
    ggplot2::facet_wrap(~Gender, scales = "free_y") +
    ggplot2::scale_color_manual(values = c("Mirwald" = "#0072B2", "Moore 1" = "#D55E00", "Moore 2" = "#009E73", "Fransen" = "#CC79A7")) +
    ggplot2::scale_shape_manual(values = c("Mirwald" = 16, "Moore 1" = 17, "Moore 2" = 15, "Fransen" = 18)) +
    ggplot2::ylab("") + ggplot2::xlab("\n Years") +
    ggplot2::labs(title = "Age at PHV by Method", subtitle = "The vertical mark is the athlete's current age \n") +
    ggplot2::theme_light() +
    ggplot2::theme(axis.title.x = ggplot2::element_text(color = "grey50", hjust = 1),
          plot.subtitle = ggplot2::element_text(color = "grey50"),
          panel.grid.minor = ggplot2::element_blank(),
          panel.grid.major = ggplot2::element_line(linetype = 2),
          strip.background = ggplot2::element_rect(fill = "black"),
          panel.spacing = ggplot2::unit(2, "lines"),
          legend.position = "bottom")

}
