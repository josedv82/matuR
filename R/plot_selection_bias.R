#' Relative age and maturity bias plot
#'
#' This function returns a ggplot object with every athlete in a squad by date of birth in the selection year and maturity. A squad with no bias is spread evenly from left to right, and evenly above and below 0. Athletes crowded on the left show a relative age bias. Athletes mostly above 0 show a bias towards early maturers. See **`selection_bias()`**
#'
#' The dashed line is the squad average. For females, a squad without bias averages about -0.2 to -0.5, not 0: see `maturity_timing()`. Athletes above 99% of adult height are counted in the percentages but not drawn, because biological age can't be estimated.
#'
#' @param data A data frame. The object containing the raw data we wish to analyze.
#' @inheritParams selection_bias
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_selection_bias(data_academy)
#'

plot_selection_bias <- function(data, season_start = 1) {

  all <- squad_timing(data, season_start)
  shares <- do.call(rbind, lapply(unique(all$Gender), function(gender) {
    quarter <- factor(all$Quarter[all$Gender == gender], 1:4)
    data.frame(Gender = gender, Position = (1:4 - 0.5) / 4,
               Label = paste0("Q", 1:4, "\n", round(as.vector(prop.table(table(quarter))) * 100), "%"))
  }))
  dat <- all[!is.na(all$Ahead), ]
  average <- if (nrow(dat) > 0) stats::aggregate(Ahead ~ Gender, dat, mean)
  limit <- max(2, abs(dat$Ahead)) + 0.2
  hidden <- sum(all$Timing %in% c("Early", "Mature") & is.na(all$Ahead))

  plot <- ggplot2::ggplot(dat, ggplot2::aes(x = Position, y = Ahead)) +
    ggplot2::annotate("rect", xmin = 0, xmax = 1, ymin = -1, ymax = 1, fill = "grey92") +
    ggplot2::geom_vline(xintercept = c(0.25, 0.5, 0.75), color = "grey70") +
    ggplot2::geom_hline(yintercept = 0, color = "grey40") +
    ggplot2::geom_point(ggplot2::aes(color = Timing), size = 2.2, alpha = 0.85) +
    ggplot2::geom_text(data = shares, ggplot2::aes(y = limit + 0.4, label = Label), size = 3.3, lineheight = 0.95)
  if (!is.null(average)) {
    plot <- plot + ggplot2::geom_hline(data = average, ggplot2::aes(yintercept = Ahead), linetype = 2)
  }

  plot +
    ggplot2::facet_wrap(~Gender) +
    # ggplot2 4 warns about named colours when there are no points
    (if (nrow(dat) > 0) ggplot2::scale_color_manual(values = c("Early" = "darkorange2", "On time" = "deepskyblue4", "Late" = "purple4"))) +
    ggplot2::scale_x_continuous(limits = c(0, 1), breaks = c(0.125, 0.875), labels = c("Oldest", "Youngest"), expand = c(0.03, 0)) +
    ggplot2::ylim(-limit, limit + 0.8) +
    ggplot2::ylab("Biological - Chronological Age (Years) \n") + ggplot2::xlab("\n Date of birth in the selection year") +
    ggplot2::labs(title = "Selection Bias", subtitle = "% of athletes born in each quarter, and how far ahead (+) or behind (-) in maturity \n",
                  caption = if (hidden > 0) paste("Not shown, above 99% of adult height:", hidden)) +
    ggplot2::theme_light() +
    ggplot2::theme(axis.title = ggplot2::element_text(color = "grey50", hjust = 1),
          plot.subtitle = ggplot2::element_text(color = "grey50"),
          plot.caption = ggplot2::element_text(color = "grey50"),
          panel.grid = ggplot2::element_blank(), axis.ticks.x = ggplot2::element_blank(),
          strip.background = ggplot2::element_rect(fill = "black"),
          panel.spacing = ggplot2::unit(2, "lines"),
          legend.position = "bottom")

}
