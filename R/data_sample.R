#' A sample dataset for demostration purposes.
#'
#' @details
#' A data frame containing unreal sample data (invented athletes with realistic proportions) for demostration purposes only. It also serves as an example for a template of how user collected data should look.
#' Use this dataset to learn about the functions on this package.
#'
#' @format Data frame with 13 variables and 20 observations:
#' \describe{
#'    \item{Athlete}{A character string. Name of the subjects.}
#'    \item{`Date of Birth`}{A date object referring to the DOB for each athlete.}
#'    \item{`Testing Date`}{A date object referring to the date of testing of each athlete.}
#'    \item{Gender}{A character string. Refers to Male or Female.}
#'    \item{`Weight1 (KG)`}{A number. Weight in kgs. Measurement 1.}
#'    \item{`Weight2 (KG)`}{A number. Weight in kgs. Measurement 2.}
#'    \item{`Height1 (CM)`}{A number. Height in cms. Measurement 1.}
#'    \item{`Height2 (CM)`}{A number. Height in cms. Measurement 2.}
#'    \item{`Sitting Height1 (CM)`}{A number. Length of the trunk in cms for a seated measurement. Measurement 1.}
#'    \item{`Sitting Height2 (CM)`}{A number. Length of the trunk in cms for a seated measurement. Measurement 2.}
#'    \item{`Bench Height (CM)`}{A number. If the sitting height is done using a chair or a bench, indicate its length, otherwise use 0.}
#'    \item{`Mothers Height (CM)`}{A number. The standing height of the athlete's mother in cms.}
#'    \item{`Fathers Height (CM)`}{A number. The standing height of the athlete's father in cms.}
#'
#' }
#' @usage data_sample
#'

"data_sample"

#' A sample dataset with several visits per athlete.
#'
#' @details
#' Unreal sample data for six of the athletes in `data_sample`, measured every 6 months. It has the same columns as `data_sample`, with one row per athlete and visit. It serves as an example of the format needed by `growth_rate()` and `sitar_phv()`: use exactly the same name for an athlete in every visit.
#'
#' @format Data frame with 13 variables and 36 observations. See `data_sample` for the variables.
#' @usage data_visits
#'

"data_visits"

#' A sample dataset of a larger squad with test results.
#'
#' @details
#' Unreal sample data for an invented academy of 60 males and 30 females. As in many real academies, more athletes were born early in the year and most are ahead of average in maturity. It has the same columns as `data_sample`, plus two test results for `adjusted_scores()`.
#'
#' @format Data frame with 15 variables and 90 observations. See `data_sample` for the first 13 variables, and:
#' \describe{
#'    \item{`Jump (CM)`}{A number. Countermovement jump height in cms.}
#'    \item{`Sprint 30 M (S)`}{A number. Time to sprint 30 metres in seconds. Lower is better.}
#' }
#' @usage data_academy
#'

"data_academy"
