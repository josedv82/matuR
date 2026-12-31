# The look shared by every plot. Colours keep the same meaning throughout:
# orange is more mature or fast growth, and blue is less mature. Plots without
# these groups use blue, and the growth chart uses orange to pick out the athlete.
ink <- "#191919"
ink_soft <- "#666666"
line_soft <- "#e7e7e7"
blue <- "#257de0"
blue_dark <- "#0f4a96"
orange <- "#f47230"
aqua <- "#00b894"
neutral <- "#9a9a9a"

timing_colors <- c("Early" = orange, "On time" = neutral, "Late" = blue)

# Pale to medium blue, for areas behind the data
blue_shades <- function(n) grDevices::colorRampPalette(c("#eff6fe", "#9dc8f7"))(n)

theme_matur <- function(base_size = 11, grid = "x") {
  hairline <- ggplot2::element_line(color = line_soft, linewidth = 0.35)
  none <- ggplot2::element_blank()
  text <- function(...) ggplot2::element_text(color = ink_soft, ...)

  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = "white", color = NA),
      plot.margin = ggplot2::margin(12, 14, 10, 12),
      plot.title = ggplot2::element_text(color = ink, face = "bold", size = ggplot2::rel(1.3), margin = ggplot2::margin(b = 4)),
      plot.subtitle = text(size = ggplot2::rel(0.95), lineheight = 1.1, margin = ggplot2::margin(b = 10)),
      plot.caption = text(size = ggplot2::rel(0.75), hjust = 0, margin = ggplot2::margin(t = 10)),
      axis.title.x = text(size = ggplot2::rel(0.9), margin = ggplot2::margin(t = 8)),
      axis.title.y = text(size = ggplot2::rel(0.9), angle = 90, margin = ggplot2::margin(r = 8)),
      axis.text = text(size = ggplot2::rel(0.82)),
      panel.grid.minor = none,
      panel.grid.major.x = if (grid %in% c("x", "xy")) hairline else none,
      panel.grid.major.y = if (grid %in% c("y", "xy")) hairline else none,
      panel.spacing = ggplot2::unit(1.6, "lines"),
      strip.text = ggplot2::element_text(color = ink, face = "bold", hjust = 0, size = ggplot2::rel(0.95), margin = ggplot2::margin(b = 6, t = 2)),
      legend.position = "top", legend.justification = "left",
      legend.box = "horizontal", legend.box.just = "left",
      legend.margin = ggplot2::margin(0, 14, 0, 0),
      legend.title = none,
      legend.text = text(size = ggplot2::rel(0.85)),
      legend.key.size = ggplot2::unit(1, "lines"))
}

# Above this many athletes, scatter plots don't name everyone
many_athletes <- 30

# Names next to points, kept clear of every point, named or not, and of each other
point_names <- function(dat, named = rep(TRUE, nrow(dat)), color = ink) {
  dat$Label <- ifelse(named, dat$Athlete, "")
  ggrepel::geom_text_repel(data = dat, ggplot2::aes(label = Label), size = 2.9, seed = 1, max.overlaps = Inf, color = color,
                           segment.color = neutral, segment.size = 0.3, min.segment.length = 0.2,
                           point.size = 4.5, box.padding = 0.35, max.time = 3, max.iter = 30000)
}

# A point with a white ring, so it stays clear over lines and other points
ring_point <- function(..., size = 3.2) {
  ggplot2::geom_point(..., size = size, color = "white", stroke = 0.7)
}

# Legends for ring_point(), which need a shape that has a fill
ring_legend <- function(...) {
  ggplot2::guide_legend(override.aes = list(shape = 21, size = 3.4, color = "white"), ...)
}
