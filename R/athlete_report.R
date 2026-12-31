#' One-page athlete report
#'
#' Draws a one-page summary for one athlete: the main results, their height on the growth chart, their bio-band, and their age at PHV by every method. With several visits it also shows their growth rate. Save it as a PDF to print or share.
#'
#' @details
#' Results are from the athlete's latest visit. The report shows ranges as well as single values, because every method has an error:
#'  - The predicted adult height range is the reported error of the Khamis-Roche method, 5.3 cms either side for males and 4.3 for females.
#'  - The age at PHV range goes from the lowest to the highest of the methods in `maturity_offset()`, and `sitar_phv()` if there are enough visits. The main value is the one in the middle. The real error can be larger.
#'
#' @param data A data frame with one or more rows for the athlete. See data_sample or data_visits for formatting reference.
#' @param athlete The name of the athlete.
#' @param file Optional name of a PDF file to save the report, such as `"report.pdf"`. An existing file is replaced. If not given, the report is drawn in the plots window, which should be tall.
#' @inheritParams bio_bands
#' @return Nothing. The report is drawn or saved.
#'
#' @export
#' @examples
#' \donttest{
#' athlete_report(data_visits, "Athlete 05")
#' athlete_report(data_sample, "Athlete 16", file = tempfile(fileext = ".pdf"))
#' }
#'

athlete_report <- function(data, athlete, file = NULL, bands = "pubertal", labels = NULL) {

  if (!is.character(athlete) || length(athlete) != 1 || is.na(athlete)) {
    stop("`athlete` must be the name of one athlete.", call. = FALSE)
  }
  if (!is.null(file) && !(is.character(file) && length(file) == 1 && grepl("\\.pdf$", file, ignore.case = TRUE))) {
    stop("`file` must be a name ending in .pdf.", call. = FALSE)
  }
  get_bands(bands, labels)
  data <- check_data(data)
  if (!athlete %in% data$Athlete) {
    stop("Athlete not found in `data`: ", athlete, ".", call. = FALSE)
  }
  visits <- check_visits(data[data$Athlete %in% athlete, ])
  if (nrow(visits) == 0 || is.na(visits$Gender[1]) || is.na(visits$`Date of Birth`[1])) {
    stop("Gender, date of birth and testing date are needed for: ", athlete, ".", call. = FALSE)
  }

  # Everything is calculated before drawing, so an error leaves no half-made file
  r <- report_results(visits, bands, labels)
  panels <- report_panels(visits, r, bands, labels)

  if (!is.null(file)) {
    grDevices::pdf(file, width = 8.27, height = 11.69, title = paste("Maturity report:", athlete))
    on.exit(grDevices::dev.off())
  }
  draw_report(athlete, r, panels)
  invisible(NULL)
}

report_results <- function(visits, bands, labels) {
  last <- latest_visit(visits)
  # These functions repeat the same warnings, so only the first one gives them
  basic <- maturation_cm(last)
  quiet <- suppressWarnings
  timing <- quiet(maturity_timing(last))
  band <- quiet(bio_bands(last, bands, labels))
  methods <- quiet(maturity_offset(last))
  sitar <- quiet(sitar_phv(visits))
  phv <- data.frame(Method = c(methods$Method, "SITAR"), Age = c(methods$`Age @ PHV`, sitar$`Age @ PHV`))
  phv <- phv[!is.na(phv$Age), ]
  rates <- growth_rate(visits)
  enough <- sum(!is.na(rates$`Growth Rate (CM/year)`)) > 0

  list(basic = basic, timing = timing, band = band, phv = phv, age = methods$Age[1],
       rate = if (enough) utils::tail(rates, 1), date = last$`Testing Date`,
       error = if (last$Gender == "Male") 2.1 * cm_per_in else 1.7 * cm_per_in)
}

# The numbers at the top: a title, the value, and a note under it
report_tiles <- function(r) {
  show <- function(x, unit = "", digits = 1) if (is.na(x)) "-" else paste0(formatC(x, digits, format = "f"), unit)
  adult <- r$basic$`Estimated Adult Height (CM)`
  percentile <- r$timing$`Height Percentile`
  band <- as.character(r$band$Band)
  phv <- r$phv$Age
  rate <- r$rate$`Growth Rate (CM/year)`

  list(
    c("Height", show(r$basic$`Height (CM)`, " cm"),
      if (is.na(percentile)) "" else paste("Taller than", min(max(percentile, 1), 99), "of 100 the same age")),
    c("Predicted adult height", show(adult, " cm"),
      if (is.na(adult)) "" else paste("Likely", round(adult - r$error), "to", round(adult + r$error), "cm")),
    c("% of adult height", show(r$band$`% Adult Height`, "%"),
      if (is.na(band)) "" else paste0(band, if (r$band$Borderline) " (borderline)")),
    c("Age at PHV", show(if (length(phv) > 0) stats::median(phv) else NA, " years"),
      if (length(phv) == 0) "" else paste("Methods give", show(min(phv)), "to", show(max(phv)))),
    c("Biological age", if (r$timing$Timing %in% "Mature" || (r$timing$Timing %in% "Early" && is.na(r$timing$`Biological Age`)))
        "Nearly adult" else show(r$timing$`Biological Age`, " years"),
      if (is.na(r$timing$Timing)) "" else paste("Maturity timing:", tolower(r$timing$Timing))),
    if (is.null(r$rate)) {
      c("Remaining growth", show(r$basic$`Remaining Growth (CM)`, " cm"), "To predicted adult height")
    } else {
      c("Growth rate", if (is.na(rate)) "-" else show(rate, " cm/year"),
        if (is.na(rate)) "" else paste0(r$rate$`Growth Status`, ", over ", r$rate$Days, " days"))
    })
}

report_panels <- function(visits, r, bands, labels) {
  style <- ggplot2::theme_light(base_size = 9) +
    ggplot2::theme(axis.title = ggplot2::element_text(color = "grey50"),
          plot.subtitle = ggplot2::element_text(color = "grey50"),
          panel.grid.minor = ggplot2::element_blank(),
          panel.grid.major = ggplot2::element_line(linetype = 2),
          legend.position = "bottom", legend.title = ggplot2::element_blank())

  # 1. Heights on the growth chart
  chart <- matuR::curves[matuR::curves$Gender == visits$Gender[1], ]
  chart$Years <- chart$Agemos / 12
  m <- measurements(visits)
  heights <- data.frame(Age = m$age, Height = m$height)
  heights <- heights[!is.na(heights$Height), ]
  adult <- r$basic$`Estimated Adult Height (CM)`
  from <- min(8, floor(m$age))
  chart <- chart[chart$Years >= from, ]
  growth <- ggplot2::ggplot(heights, ggplot2::aes(x = Age, y = Height)) +
    ggplot2::geom_ribbon(data = chart, ggplot2::aes(x = Years, ymin = P3, ymax = P97), inherit.aes = FALSE, fill = "skyblue1", alpha = 0.6) +
    ggplot2::geom_ribbon(data = chart, ggplot2::aes(x = Years, ymin = P25, ymax = P75), inherit.aes = FALSE, fill = "skyblue3", alpha = 0.7) +
    ggplot2::geom_line(data = chart, ggplot2::aes(x = Years, y = P50), color = "white", linetype = 2) +
    ggplot2::geom_point(color = "deeppink", size = 1.8) +
    ggplot2::labs(title = "Height", subtitle = "Bands: middle 50% and 94% of children in the United States", x = "Age (Years)", y = "Height (CM)") +
    style
  if (!is.na(adult)) {
    growth <- growth +
      ggplot2::annotate("pointrange", x = 20.7, y = adult, ymin = adult - r$error, ymax = adult + r$error, color = "deeppink", size = 0.3) +
      ggplot2::annotate("text", x = 20.7, y = adult + r$error, label = "Adult", color = "deeppink", size = 2.8, vjust = -0.6)
  }

  # 2. Age at PHV by method
  methods <- if (nrow(r$phv) > 0) {
    dat <- r$phv
    dat$Method <- factor(dat$Method, rev(c(unname(offset_methods), "SITAR")))
    # At least 3 years wide, so small differences don't look large
    middle <- mean(range(dat$Age, r$age))
    half <- max(1.5, diff(range(dat$Age, r$age)) / 2 + 0.3)
    ggplot2::ggplot(dat, ggplot2::aes(x = Age, y = Method)) +
      ggplot2::geom_vline(xintercept = r$age, color = "grey40") +
      ggplot2::geom_point(color = "deepskyblue4", size = 2.5) +
      ggplot2::geom_text(ggplot2::aes(label = formatC(Age, 1, format = "f")), size = 2.8, vjust = -1) +
      ggplot2::xlim(middle - half, middle + half) +
      ggplot2::labs(title = "Age at PHV by method", subtitle = "The vertical line is the current age", x = "Age (Years)", y = NULL) +
      style
  }

  # 3. Bio-band
  band <- if (!is.na(r$band$Band)) {
    suppressWarnings(plot_bio_bands(visits[nrow(visits), ], bands, labels)) +
      ggplot2::labs(title = "Bio-band", subtitle = "% of predicted adult height. The line allows for an error of 2 cm", x = "% Adult Height") +
      ggplot2::guides(shape = "none") +
      style + ggplot2::theme(strip.background = ggplot2::element_blank(), strip.text = ggplot2::element_blank(),
                    axis.text.y = ggplot2::element_blank(), axis.ticks.y = ggplot2::element_blank(),
                    panel.grid.major = ggplot2::element_blank())
  }

  # 4. Growth rate, with several visits
  rate <- if (!is.null(r$rate)) {
    suppressWarnings(plot_growth_rate(visits)) +
      ggplot2::labs(title = "Growth rate", subtitle = "Measured between visits (bars). With enough visits, the fitted curve (line) and likely age at PHV (shaded)",
                    x = "Age (Years)", y = "CM per year") +
      style + ggplot2::theme(strip.background = ggplot2::element_blank(), strip.text = ggplot2::element_blank())
  }

  list(growth = growth, methods = methods, band = band, rate = rate)
}

draw_report <- function(athlete, r, panels) {
  grid::grid.newpage()
  # Positions are fractions of the page, from the bottom left
  area <- function(x, y, width, height) {
    grid::viewport(x = x, y = y, width = width, height = height, just = c("left", "bottom"))
  }
  text <- function(label, x, y, size, color = "black", face = "plain") {
    grid::grid.text(label, x = x, y = y, just = c("left", "center"),
                    gp = grid::gpar(fontsize = size, col = color, fontface = face))
  }
  panel <- function(plot, where, missing) {
    if (is.null(plot)) {
      grid::pushViewport(where)
      text(missing, 0.05, 0.5, 9, "grey50")
      grid::popViewport()
    } else {
      print(plot, vp = where, newpage = FALSE)
    }
  }

  grid::pushViewport(area(0, 0.93, 1, 0.07))
  grid::grid.rect(gp = grid::gpar(fill = "black", col = NA))
  text(athlete, 0.05, 0.62, 18, "white", "bold")
  text(paste0(r$basic$Gender, ", ", formatC(r$timing$Age, 1, format = "f"), " years. Tested on ", format(r$date), "."),
       0.05, 0.25, 10, "grey85")
  grid::popViewport()

  tiles <- report_tiles(r)
  for (i in seq_along(tiles)) {
    column <- (i - 1) %% 3
    row <- (i - 1) %/% 3
    grid::pushViewport(area(0.05 + column * 0.305, 0.845 - row * 0.085, 0.29, 0.075))
    grid::grid.rect(gp = grid::gpar(fill = "grey95", col = NA))
    text(tiles[[i]][1], 0.05, 0.82, 9, "grey40")
    text(tiles[[i]][2], 0.05, 0.50, 15, "black", "bold")
    text(tiles[[i]][3], 0.05, 0.18, 8, "grey40")
    grid::popViewport()
  }

  several <- !is.null(panels$rate)
  height <- if (several) 0.27 else 0.40
  top <- 0.745 - height
  panel(panels$growth, area(0.04, top, 0.47, height))
  panel(panels$methods, area(0.52, top, 0.44, height), "Not enough measurements to estimate age at PHV.")
  strip <- if (several) 0.165 else 0.24
  panel(panels$band, area(0.04, top - strip - 0.01, 0.92, strip), "Not enough measurements to predict adult height.")
  if (several) panel(panels$rate, area(0.04, 0.05, 0.92, top - strip - 0.07))

  text("PHV is peak height velocity, the fastest point of the growth spurt. All results are estimates and can be wrong for one athlete.",
       0.05, 0.03, 7.5, "grey50")
  text("Use them with other information, and measure again every 3 to 6 months. Made with matuR.", 0.05, 0.017, 7.5, "grey50")
}
