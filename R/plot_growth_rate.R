#' Growth rate over time plot
#'
#' This function returns a ggplot object with each athlete's growth rate over time. Each bar is the measured rate between two visits, coloured by growth status. The line is the growth curve fitted by SITAR, and the shaded area is the likely age at PHV. See **`growth_rate()`** and **`sitar_phv()`**
#'
#' Athletes without enough visits to fit a curve only show measured rates.
#'
#' @param data A data frame with one row per athlete and visit. See data_visits for formatting reference.
#' @param athletes Optional names of the athletes to show. All of them by default.
#' @inheritParams growth_rate
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_growth_rate(data_visits)
#' plot_growth_rate(data_visits, "Athlete 05")
#'

plot_growth_rate <- function(data, athletes = NULL, min_days = 90) {

  data <- check_visits(data)
  if (!is.null(athletes)) {
    unknown <- setdiff(athletes, data$Athlete)
    if (length(unknown) > 0) {
      stop("Athletes not found in the data: ", paste(unknown, collapse = ", "), ".", call. = FALSE)
    }
    data <- data[data$Athlete %in% athletes, ]
  }

  rates <- growth_rate(data, min_days = min_days)
  age <- measurements(data)$age
  rates <- rates %>%
    dplyr::mutate(End = age, Start = age - Days / 365.25) %>%
    dplyr::filter(!is.na(`Growth Rate (CM/year)`))
  if (nrow(rates) == 0) {
    stop("No athlete has two heights at least ", min_days, " days apart.", call. = FALSE)
  }

  fits <- fit_visits(data)
  warn_not_fitted(fits)
  fits <- fits[vapply(fits, function(f) !is.null(f$phv), logical(1))]
  curves <- do.call(rbind, lapply(names(fits), function(name) {
    f <- fits[[name]]
    # From the first visit to the last, or to the end of the spurt if later
    x <- seq(min(f$age), max(f$age, min(f$phv + 1, 18)), length.out = 100)
    data.frame(Athlete = name, Age = x, Rate = f$velocity(x))
  }))
  peaks <- do.call(rbind, lapply(names(fits), function(name) {
    f <- fits[[name]]
    data.frame(Athlete = name, Lower = f$phv - 2 * f$se, Upper = f$phv + 2 * f$se, PHV = f$phv)
  }))

  plot <- ggplot2::ggplot(rates)
  if (!is.null(peaks)) {
    plot <- plot +
      ggplot2::geom_rect(data = peaks, ggplot2::aes(xmin = Lower, xmax = Upper, ymin = -Inf, ymax = Inf), fill = "grey90") +
      ggplot2::geom_vline(data = peaks, ggplot2::aes(xintercept = PHV), color = "grey50", linetype = 2) +
      ggplot2::geom_line(data = curves, ggplot2::aes(x = Age, y = Rate), color = "grey40")
  }

  plot +
    ggplot2::geom_segment(ggplot2::aes(x = Start, xend = End, y = `Growth Rate (CM/year)`, yend = `Growth Rate (CM/year)`,
                                       color = `Growth Status`), linewidth = 1.8) +
    ggplot2::facet_wrap(~Athlete) +
    ggplot2::scale_color_manual(values = c("Slow" = "#56B4E9", "Moderate" = "#0072B2", "Fast" = "#D55E00")) +
    ggplot2::ylab("Growth Rate (CM/year) \n") + ggplot2::xlab("\n Age (Years)") +
    ggplot2::labs(title = "Growth Rate", subtitle = "Measured between visits (bars) and fitted by SITAR (line). Shaded: likely age at PHV \n") +
    ggplot2::theme_light() +
    ggplot2::theme(axis.title = ggplot2::element_text(color = "grey50", hjust = 1),
          plot.subtitle = ggplot2::element_text(color = "grey50"),
          panel.grid.minor = ggplot2::element_blank(),
          panel.grid.major = ggplot2::element_line(linetype = 2),
          strip.background = ggplot2::element_rect(fill = "black"),
          legend.position = "bottom")

}
