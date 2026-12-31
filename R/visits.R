# Checks data with several visits per athlete, and sorts it by athlete and date.
# Athletes keep the order in which they first appear.
check_visits <- function(data) {
  data <- check_data(data)

  unusable <- is.na(data$Athlete) | is.na(data$`Testing Date`)
  if (any(unusable)) {
    warning("Left out ", sum(unusable), " row(s) without an athlete or a testing date.", call. = FALSE)
    data <- data[!unusable, ]
  }

  key <- function(...) unique(data[c("Athlete", ...)])$Athlete
  mixed <- key("Date of Birth", "Gender")
  mixed <- unique(mixed[duplicated(mixed)])
  if (length(mixed) > 0) {
    stop("Date of Birth or Gender changes between visits for: ",
         paste(mixed, collapse = ", "), ".", call. = FALSE)
  }
  repeated <- unique(data$Athlete[duplicated(data[c("Athlete", "Testing Date")])])
  if (length(repeated) > 0) {
    stop("More than one row for the same testing date for: ",
         paste(repeated, collapse = ", "), ".", call. = FALSE)
  }

  data[order(match(data$Athlete, unique(data$Athlete)), data$`Testing Date`), ]
}

#' Keep each athlete's latest visit
#'
#' Most functions in this package expect one row per athlete. Use this first if your data has several visits for each.
#'
#' @param data A data frame with one row per athlete and visit. See data_visits for formatting reference.
#' @return A data frame with the same format as data_sample and one row per athlete.
#'
#' @export
#' @examples
#' maturation_cm(latest_visit(data_visits))
#'

latest_visit <- function(data) {
  data <- check_visits(data)
  data[!duplicated(data$Athlete, fromLast = TRUE), ]
}

check_one_row <- function(data) {
  repeated <- unique(data$Athlete[duplicated(data$Athlete) & !is.na(data$Athlete)])
  if (length(repeated) > 0) {
    stop("More than one row for: ", paste(repeated, collapse = ", "),
         ". Use latest_visit() first to keep one row per athlete.", call. = FALSE)
  }
}
