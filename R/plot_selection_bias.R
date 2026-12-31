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
               Label = paste0("Q", 1:4),
               Share = paste0(round(as.vector(prop.table(table(quarter))) * 100), "%"))
  }))
  dat <- all[!is.na(all$Ahead), ]
  average <- if (nrow(dat) > 0) stats::aggregate(Ahead ~ Gender, dat, mean)
  limit <- max(2, abs(dat$Ahead)) + 0.2
  hidden <- sum(all$Timing %in% c("Early", "Mature") & is.na(all$Ahead))

  plot <- ggplot2::ggplot(dat, ggplot2::aes(x = Position, y = Ahead)) +
    ggplot2::annotate("rect", xmin = 0, xmax = 1, ymin = -1, ymax = 1, fill = "#f3f3f3") +
    ggplot2::annotate("segment", x = c(0.25, 0.5, 0.75), xend = c(0.25, 0.5, 0.75), y = -limit, yend = limit + 1.1, color = "#d4d4d4", linewidth = 0.35) +
    ggplot2::geom_hline(yintercept = 0, color = neutral, linewidth = 0.4)
  if (!is.null(average)) {
    plot <- plot +
      ggplot2::geom_hline(data = average, ggplot2::aes(yintercept = Ahead), color = ink_soft, linewidth = 0.6, linetype = "64")
  }

  plot +
    ring_point(ggplot2::aes(fill = Timing), shape = 21, size = 2.9) +
    ggplot2::geom_text(data = shares, ggplot2::aes(y = limit + 0.95, label = Label), size = 3, color = ink_soft) +
    ggplot2::geom_text(data = shares, ggplot2::aes(y = limit + 0.5, label = Share), size = 4, fontface = "bold", color = ink) +
    ggplot2::facet_wrap(~Gender) +
    # ggplot2 4 warns about named colours when there are no points
    (if (nrow(dat) > 0) ggplot2::scale_fill_manual(values = timing_colors, breaks = names(timing_colors))) +
    ggplot2::scale_x_continuous(limits = c(0, 1), breaks = c(0.125, 0.875), labels = c("Oldest", "Youngest"), expand = c(0.01, 0)) +
    ggplot2::scale_y_continuous(limits = c(-limit, limit + 1.2), breaks = seq(-floor(limit), floor(limit), by = 1), expand = c(0, 0),
                                labels = function(x) ifelse(x == 0, "0", sprintf("%+d", as.integer(x)))) +
    ggplot2::labs(title = "Selection bias",
                  subtitle = "% born in each quarter (about 25% if there is no bias), and maturity for their age.\nDashed line: squad average. Grey area: within 1 year",
                  x = "Date of birth in the selection year", y = "Years ahead (+) or behind (-)",
                  caption = if (hidden > 0) paste("Not shown, above 99% of adult height:", hidden)) +
    ggplot2::guides(fill = ring_legend()) +
    theme_matur(grid = "none")

}
