#' Adjusted test scores plot
#'
#' This function returns a ggplot object with the athletes whose test scores change most when maturity is considered. Each arrow goes from the score for age to the score for age and maturity. An arrow to the right means the athlete is doing better than their age group suggests. See **`adjusted_scores()`**
#'
#' @param data A data frame. The object containing the raw data we wish to analyze.
#' @inheritParams adjusted_scores
#' @param show The number of athletes to show for each test and gender.
#' @return A plot `(ggplot)`
#'
#' @export
#' @examples
#' plot_adjusted_scores(data_academy, "Jump (CM)")
#' plot_adjusted_scores(data_academy, "Sprint 30 M (S)", lower_is_better = "Sprint 30 M (S)")
#'

plot_adjusted_scores <- function(data, tests, lower_is_better = NULL, show = 10) {

  dat <- adjusted_scores(data, tests, lower_is_better) %>%
    dplyr::filter(!is.na(`Score for Age and Maturity`)) %>%
    dplyr::mutate(Change = `Score for Age and Maturity` - `Score for Age`,
                  Test = factor(Test, unique(tests)))
  if (nrow(dat) == 0) stop("No adjusted scores to show.", call. = FALSE)

  # The largest changes, sorted from most gained to most lost in each panel.
  # Athletes can be in several panels, so each row is named by its panel too.
  dat <- dat %>%
    dplyr::group_by(Test, Gender) %>%
    dplyr::filter(dplyr::row_number(-abs(Change)) <= show) %>%
    dplyr::ungroup() %>%
    dplyr::arrange(Change) %>%
    dplyr::mutate(Row = paste(Athlete, Test, Gender, sep = "\r"),
                  Row = factor(Row, unique(Row)),
                  Direction = ifelse(Change < 0, "Worse", "Better"))

  ggplot2::ggplot(dat, ggplot2::aes(y = Row)) +
    ggplot2::geom_vline(xintercept = 0, color = "grey60") +
    ggplot2::geom_segment(ggplot2::aes(x = `Score for Age`, xend = `Score for Age and Maturity`, yend = Row, color = Direction),
                          linewidth = 0.9, arrow = ggplot2::arrow(length = ggplot2::unit(0.08, "inches"), type = "closed")) +
    ggplot2::geom_point(ggplot2::aes(x = `Score for Age`), color = "grey50", size = 1.8) +
    ggplot2::facet_wrap(~ Test + Gender, scales = "free_y", ncol = length(unique(dat$Gender)),
                        labeller = ggplot2::label_wrap_gen(multi_line = FALSE)) +
    ggplot2::scale_y_discrete(labels = function(x) sub("\r.*", "", x)) +
    ggplot2::scale_color_manual(name = "With maturity", values = c("Better" = "purple4", "Worse" = "darkorange2")) +
    ggplot2::ylab("") + ggplot2::xlab("\n Standard deviations worse (-) or better (+) than expected") +
    ggplot2::labs(title = "Adjusted Test Scores", subtitle = "From the score for age (point) to the score for age and maturity (arrow). Largest changes only \n") +
    ggplot2::theme_light() +
    ggplot2::theme(axis.title = ggplot2::element_text(color = "grey50", hjust = 1),
          plot.subtitle = ggplot2::element_text(color = "grey50"),
          panel.grid.minor = ggplot2::element_blank(),
          panel.grid.major = ggplot2::element_line(linetype = 2),
          strip.background = ggplot2::element_rect(fill = "black"),
          legend.position = "bottom")

}
