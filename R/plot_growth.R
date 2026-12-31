# Shared by plot_growth_male() and plot_growth_female(). `gender` picks the
# growth curves, and the athletes must match it.
plot_growth <- function(data, athlete, gender) {

  data <- check_data(data)
  unknown <- setdiff(athlete, data$Athlete)
  if (length(unknown) > 0) {
    stop("Athlete not found in `data`: ", paste(unknown, collapse = ", "), ".", call. = FALSE)
  }

  data <- data[data$Athlete %in% athlete, ]
  other <- unique(data$Athlete[!data$Gender %in% gender])
  if (length(other) > 0) {
    stop("These growth curves are for ", tolower(gender), " athletes, but Gender is different or missing for: ",
         paste(other, collapse = ", "), ".", call. = FALSE)
  }

  athlete <- maturation_cm(data) %>% dplyr::filter(!is.na(Age), !is.na(`Height (CM)`))
  predicted <- athlete %>% dplyr::filter(!is.na(`Estimated Adult Height (CM)`))
  error <- if (gender == "Male") 2.1 * cm_per_in else 1.7 * cm_per_in

  # Start a little before the youngest athlete, so the curves aren't squashed
  from <- max(2, min(8, floor(athlete$Age) - 1))
  curve <- matuR::curves %>%
    dplyr::filter(Gender == gender) %>%
    dplyr::mutate(Years = Agemos / 12) %>%
    dplyr::filter(Years >= from)
  bottom <- min(curve$P3, athlete$`Height (CM)`) - 4
  top <- max(curve$P97, athlete$`Height (CM)`, predicted$`Estimated Adult Height (CM)` + error) + 8

  last <- curve[which.max(curve$Years), ]
  percentiles <- data.frame(Height = c(last$P3, last$P50, last$P97), Label = c("3rd", "50th", "97th"))
  adult_at <- 22

  # With one athlete the title has the name
  one <- length(unique(athlete$Athlete)) == 1
  value <- function(height, name) paste0(if (one) "" else paste0(name, "\n"), formatC(height, 1, format = "f"), " cm")
  athlete$Label <- value(athlete$`Height (CM)`, athlete$Athlete)
  predicted$Label <- value(predicted$`Estimated Adult Height (CM)`, predicted$Athlete)

  ribbon <- function(low, high, fill) {
    ggplot2::geom_ribbon(ggplot2::aes(x = Years, ymin = .data[[low]], ymax = .data[[high]], fill = fill))
  }
  shades <- c("3 to 97" = "#e3effd", "10 to 90" = "#cce3fd", "25 to 75" = "#a9cff8")

  ggplot2::ggplot(curve) +
    ribbon("P3", "P97", "3 to 97") + ribbon("P10", "P90", "10 to 90") + ribbon("P25", "P75", "25 to 75") +
    ggplot2::geom_line(ggplot2::aes(x = Years, y = P50), color = "white", linewidth = 0.8) +
    ggplot2::geom_text(data = percentiles, ggplot2::aes(x = 20.1, y = Height, label = Label), hjust = 0, size = 2.8, color = ink_soft) +
    ggplot2::geom_segment(data = predicted, ggplot2::aes(x = Age, y = `Height (CM)`, xend = adult_at, yend = `Estimated Adult Height (CM)`),
                          color = orange, linewidth = 0.6, linetype = "42") +
    ggplot2::geom_segment(data = predicted, ggplot2::aes(x = adult_at, xend = adult_at, y = `Estimated Adult Height (CM)` - error,
                                                         yend = `Estimated Adult Height (CM)` + error), color = "#fac7ab", linewidth = 2.2, lineend = "round") +
    ring_point(data = athlete, ggplot2::aes(x = Age, y = `Height (CM)`), shape = 21, fill = orange, size = 3.8) +
    ring_point(data = predicted, ggplot2::aes(x = adult_at, y = `Estimated Adult Height (CM)`), shape = 21, fill = orange, size = 3.8) +
    ggrepel::geom_text_repel(data = athlete, ggplot2::aes(x = Age, y = `Height (CM)`, label = Label), nudge_x = 0.6, nudge_y = -5, hjust = 0,
                             seed = 1, size = 3.3, fontface = "bold", color = ink, lineheight = 0.95, segment.color = NA) +
    ggrepel::geom_text_repel(data = predicted, ggplot2::aes(x = adult_at, y = `Estimated Adult Height (CM)`, label = Label), nudge_x = 0.4, hjust = 0,
                             direction = "y", xlim = c(adult_at + 0.35, NA), seed = 1, size = 3.3, fontface = "bold", color = ink, lineheight = 0.95, segment.color = NA) +
    ggplot2::scale_fill_manual(values = shades, breaks = names(shades), name = "Percentiles") +
    ggplot2::scale_x_continuous(limits = c(from, adult_at + 2.6), breaks = c(seq(0, 20, by = 2), adult_at), labels = c(seq(0, 20, by = 2), "Adult"), expand = c(0.01, 0)) +
    ggplot2::scale_y_continuous(limits = c(bottom, top), breaks = seq(0, 300, by = 20), expand = c(0, 0)) +
    ggplot2::labs(title = if (one) paste("Height and predicted adult height:", athlete$Athlete[1]) else "Height and predicted adult height",
                  subtitle = paste0("Compared with ", if (gender == "Male") "boys" else "girls", " in the United States. The bar shows the likely adult range"),
                  x = "Age (years)", y = "Height (cm)", caption = "Growth charts: www.cdc.gov/growthcharts") +
    theme_matur(grid = "y") +
    ggplot2::theme(legend.title = ggplot2::element_text(color = ink_soft, size = ggplot2::rel(0.85)))

}
