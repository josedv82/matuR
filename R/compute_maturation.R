# Internal helpers shared by maturation_cm() and maturation_in().

cm_per_in <- 2.54
lb_per_kg <- 2.20462

numeric_columns <- c("Weight1 (KG)", "Weight2 (KG)",
                     "Height1 (CM)", "Height2 (CM)",
                     "Sitting Height1 (CM)", "Sitting Height2 (CM)",
                     "Bench Height (CM)",
                     "Mothers Height (CM)", "Fathers Height (CM)")

required_columns <- c("Athlete", "Date of Birth", "Testing Date", "Gender",
                      numeric_columns)

# Stops on input that can't be interpreted; returns only the required columns,
# with Gender normalised to "Male"/"Female" and dates converted to Date.
check_data <- function(data) {

  if (!is.data.frame(data)) {
    stop("`data` must be a data frame. See `data_sample` for the expected format.", call. = FALSE)
  }

  absent <- setdiff(required_columns, names(data))
  if (length(absent) > 0) {
    stop("`data` is missing these columns: ", paste(absent, collapse = ", "),
         ". See `data_sample` for the expected format.", call. = FALSE)
  }

  data <- data[required_columns]

  # A column with no values at all is read as logical, so allow that.
  not_numeric <- numeric_columns[!vapply(numeric_columns, function(col) {
    is.numeric(data[[col]]) || all(is.na(data[[col]]))
  }, logical(1))]
  if (length(not_numeric) > 0) {
    stop("These columns must be numeric: ", paste(not_numeric, collapse = ", "), ".", call. = FALSE)
  }
  data[numeric_columns] <- lapply(data[numeric_columns], as.numeric)

  gender <- tolower(trimws(as.character(data$Gender)))
  gender[gender %in% ""] <- NA
  clean <- rep(NA_character_, length(gender))
  clean[gender %in% c("male", "m")] <- "Male"
  clean[gender %in% c("female", "f")] <- "Female"
  unknown <- !is.na(gender) & is.na(clean)
  if (any(unknown)) {
    stop("Unrecognised Gender: ",
         paste0("\"", unique(data$Gender[unknown]), "\"", collapse = ", "),
         ". Use \"Male\" or \"Female\".", call. = FALSE)
  }
  data$Gender <- clean

  data$`Date of Birth` <- as.Date(data$`Date of Birth`)
  data$`Testing Date` <- as.Date(data$`Testing Date`)
  reversed <- which(data$`Testing Date` < data$`Date of Birth`)
  if (length(reversed) > 0) {
    stop("Testing Date is before Date of Birth for: ",
         paste(data$Athlete[reversed], collapse = ", "), ".", call. = FALSE)
  }

  data
}

# Khamis-Roche predicted adult height, in inches. Coefficients are tabulated
# every 6 months, so age is rounded to the nearest half year for the lookup
# only. Ages that round outside the table (4 to 17.5) give NA.
khamis_roche <- function(age, male, height_in, weight_lb, midparent_in) {
  coefs <- matuR::table
  row <- match(floor(age * 2 + 0.5) / 2, coefs$Age)
  pick <- function(m, f) ifelse(male, coefs[[m]][row], coefs[[f]][row])

  pick("B1", "B2") +
    pick("M-Height", "F-Height") * height_in +
    pick("M-Weight", "F-Weight") * weight_lb +
    pick("M-Midparent Stature", "F-Midparent Stature") * midparent_in
}

# Mirwald et al. (2002) maturity offset, in years from peak height velocity.
mirwald_offset <- function(age, male, height, sitting, weight) {
  leg <- height - sitting
  weight_height <- weight / height * 100

  ifelse(male,
         -9.236 + 0.0002708 * leg * sitting - 0.001663 * age * leg +
           0.007216 * age * sitting + 0.02292 * weight_height,
         -9.376 + 0.0001882 * leg * sitting + 0.0022 * age * leg +
           0.005841 * age * sitting - 0.002658 * age * weight +
           0.07693 * weight_height)
}

warn_athletes <- function(athletes, affected, text) {
  if (any(affected)) {
    warning(text, ": ", paste(athletes[affected], collapse = ", "), ".", call. = FALSE)
  }
}

# The values every method starts from, unrounded, one per row of `data`.
measurements <- function(data) {
  height <- (data$`Height1 (CM)` + data$`Height2 (CM)`) / 2
  list(
    male = data$Gender == "Male",
    age = as.numeric(data$`Testing Date` - data$`Date of Birth`) / 365.25,
    height = height,
    weight = (data$`Weight1 (KG)` + data$`Weight2 (KG)`) / 2,
    sitting = (data$`Sitting Height1 (CM)` + data$`Sitting Height2 (CM)`) / 2 -
      data$`Bench Height (CM)`,
    midparent = (data$`Mothers Height (CM)` + data$`Fathers Height (CM)`) / 2
  )
}

# Khamis-Roche predicted adult height in cm, from the output of measurements()
adult_height <- function(m) {
  cm_per_in * khamis_roche(m$age, m$male, m$height / cm_per_in,
                           m$weight * lb_per_kg, m$midparent / cm_per_in)
}

warn_adult_height <- function(data, adult) {
  incomplete <- !stats::complete.cases(data)
  warn_athletes(data$Athlete, incomplete,
                "Missing measurements, so some results are NA for")
  warn_athletes(data$Athlete, !incomplete & is.na(adult),
                "Adult height can only be predicted from age 4 to 17.5, so it is NA for")
}

# One row per row of `data`, in the same order. `unit` is "CM" or "IN".
# Values are only rounded once, for the output.
compute_maturation <- function(data, unit) {

  data <- check_data(data)

  m <- measurements(data)
  age <- m$age
  height <- m$height
  adult <- adult_height(m)
  offset <- mirwald_offset(age, m$male, height, m$sitting, m$weight)
  percent <- height / adult * 100

  warn_adult_height(data, adult)

  in_unit <- function(x) round(if (unit == "IN") x / cm_per_in else x, 1)

  out <- data[c("Athlete", "Gender", "Testing Date")]
  out$`Birth Year` <- lubridate::year(data$`Date of Birth`)
  out$Quarter <- ifelse(is.na(data$`Date of Birth`), NA,
                        paste0("Q", lubridate::quarter(data$`Date of Birth`)))
  out$Age <- round(age, 1)
  out[[paste0("Height (", unit, ")")]] <- in_unit(height)
  out[[paste0("Estimated Adult Height (", unit, ")")]] <- in_unit(adult)
  out$`% Adult Height` <- round(percent, 1)
  out[[paste0("Remaining Growth (", unit, ")")]] <- in_unit(adult - height)
  out$`Maturity Offset (years)` <- round(offset, 1)
  out$`Age @ PHV` <- round(age - offset, 1)
  # Bands use the rounded percentage, so they always agree with the column shown.
  out$`Maturity Category` <- as.character(
    cut(out$`% Adult Height`, c(-Inf, 85, 90, 95, Inf), right = FALSE,
        labels = c("Pre-Pubertal", "Early Pubertal", "Mid-Pubertal", "Late Pubertal")))

  out
}
