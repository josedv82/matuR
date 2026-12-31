#' Test scores adjusted for age and maturity
#'
#' Compares each athlete's test scores with what is expected for their age, and for their age and maturity. This shows athletes whose results are held back, or helped, by maturing late or early. To see it use **`plot_adjusted_scores()`**
#'
#' @details
#' Expected scores come from your own squad, with a linear regression for each test and gender. The first uses age only. The second uses age and % of adult height. At least 20 athletes of the same gender with a score are needed, and more is better.
#'
#' Scores are given in standard deviations from the expected result, so 0 is as expected, 1 is clearly better than expected and -1 clearly worse. They are always positive when better, also for tests in `lower_is_better`. An athlete whose score goes up from `Score for Age` to `Score for Age and Maturity` is doing better than their age group suggests, given how mature they are.
#'
#' The adjustment is only as good as the prediction of adult height, and it doesn't consider training history, position or size. Use it to start a conversation, not to select athletes on its own. In a squad already selected for early maturity, late maturers may be unusually good, so the adjustment can be too small.
#'
#' @param data A data frame with one row per athlete, and a column for each test. See data_academy for formatting reference.
#' @param tests The names of the columns with test scores.
#' @param lower_is_better The names of the tests where a lower score is better, such as sprint times.
#' @return A data frame with one row per athlete and test, and the following columns:
#'  \describe{
#'          \item{Athlete}{The name of the athlete}
#'          \item{Gender}{The gender of the athlete}
#'          \item{Age}{Age in years at the time of testing}
#'          \item{`% Adult Height`}{Current height as % of predicted adult height}
#'          \item{Test}{The name of the test}
#'          \item{Result}{The test result}
#'          \item{`Expected for Age`, `Expected for Age and Maturity`}{The expected results, in the units of the test}
#'          \item{`Score for Age`, `Score for Age and Maturity`}{How much better (+) or worse (-) than expected, in standard deviations}
#'     }
#'
#' @references
#'     - Owen, C., Till, K., Phibbs, P., et al., 2023. A multidimensional approach to identifying the physical qualities of male English regional academy rugby union players; considerations of position, chronological age, relative age and maturation. European Journal of Sport Science, 23(2), 178-188.
#'
#' @export
#' @examples
#' adjusted_scores(data_academy, c("Jump (CM)", "Sprint 30 M (S)"),
#'                 lower_is_better = "Sprint 30 M (S)")
#'

adjusted_scores <- function(data, tests, lower_is_better = NULL) {

  clean <- check_data(data)
  check_one_row(clean)
  if (!is.character(tests) || length(tests) == 0) {
    stop("`tests` must be the names of the columns with test scores.", call. = FALSE)
  }
  tests <- unique(tests)
  absent <- setdiff(tests, names(data))
  if (length(absent) > 0) {
    stop("`data` is missing these tests: ", paste(absent, collapse = ", "), ".", call. = FALSE)
  }
  text <- tests[!vapply(tests, function(test) is.numeric(data[[test]]), logical(1))]
  if (length(text) > 0) {
    stop("These tests must be numeric: ", paste(text, collapse = ", "), ".", call. = FALSE)
  }
  unknown <- setdiff(lower_is_better, tests)
  if (length(unknown) > 0) {
    stop("`lower_is_better` has names that are not in `tests`: ", paste(unknown, collapse = ", "), ".", call. = FALSE)
  }

  m <- measurements(clean)
  adult <- adult_height(m)
  percent <- m$height / adult * 100
  warn_adult_height(clean, adult)

  out <- lapply(tests, function(test) {
    result <- data[[test]]
    fitted <- score <- matrix(NA_real_, nrow(data), 2)
    for (gender in c("Male", "Female")) {
      rows <- which(clean$Gender == gender & !is.na(result) & !is.na(percent))
      if (length(rows) == 0) next
      squad <- data.frame(result = result, age = m$age, percent = percent)[rows, ]
      if (length(rows) < 20) {
        warning("At least 20 athletes are needed, so \"", test, "\" is NA for the ",
                length(rows), " ", tolower(gender), " athletes.", call. = FALSE)
        next
      }
      models <- list(stats::lm(result ~ age, squad), stats::lm(result ~ age + percent, squad))
      for (k in 1:2) {
        fitted[rows, k] <- stats::fitted(models[[k]])
        # rstandard() allows for athletes at the extremes pulling the line
        score[rows, k] <- stats::rstandard(models[[k]])
      }
    }
    if (test %in% lower_is_better) score <- -score

    one <- clean[c("Athlete", "Gender")]
    one$Age <- round(m$age, 1)
    one$`% Adult Height` <- round(percent, 1)
    one$Test <- test
    one$Result <- result
    one$`Expected for Age` <- signif(fitted[, 1], 3)
    one$`Expected for Age and Maturity` <- signif(fitted[, 2], 3)
    one$`Score for Age` <- round(score[, 1], 1)
    one$`Score for Age and Maturity` <- round(score[, 2], 1)
    one
  })

  do.call(rbind, out)
}
