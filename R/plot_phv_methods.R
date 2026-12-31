#' Compare age at PHV across methods
#'
#' This function returns a ggplot object with each athlete's estimated age at PHV by every method, next to their current age. A long grey bar means that the methods disagree, so the estimate is less certain. Methods agreeing does not make them right: they share the same limitations. See **`maturity_offset()`**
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

  # Each method has its own height within the row, so points don't hide each other
  used <- unname(offset_methods)[unname(offset_methods) %in% dat$Method]
  heights <- if (length(used) > 1) seq(0.27, -0.27, length.out = length(used)) else 0
  points <- Map(function(method, height) {
    ring_point(data = dat[dat$Method == method, ], ggplot2::aes(fill = Method, shape = Method), size = 2.7,
               position = ggplot2::position_nudge(y = height))
  }, used, heights)

  ggplot2::ggplot(dat, ggplot2::aes(x = `Age @ PHV`, y = Athlete)) +
    ggplot2::geom_segment(ggplot2::aes(x = Lowest, xend = Highest, yend = Athlete), color = "#ececec", linewidth = 5) +
    ggplot2::geom_point(ggplot2::aes(x = Age), shape = 124, size = 4.5, color = neutral) +
    unname(points) +
    ggplot2::facet_wrap(~Gender, scales = "free_y") +
    ggplot2::scale_fill_manual(values = c("Mirwald" = ink, "Moore 1" = blue, "Moore 2" = aqua, "Fransen" = orange)) +
    ggplot2::scale_shape_manual(values = c("Mirwald" = 21, "Moore 1" = 24, "Moore 2" = 22, "Fransen" = 23)) +
    ggplot2::scale_x_continuous(breaks = seq(0, 30, by = 1)) +
    ggplot2::labs(title = "Age at PHV by method", subtitle = "The grey vertical mark is the athlete's age now", x = "Age (years)", y = NULL) +
    theme_matur()

}
