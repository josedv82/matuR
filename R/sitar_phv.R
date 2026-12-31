sitar_curve <- function(reference) {
  stats::splinefun(reference$age, reference$height, method = "natural")
}

# Fits one child's size (cm), timing (years) and intensity to the average curve,
# weighing the measurements against how much children usually differ.
# Returns NULL if there is no stable answer.
fit_child <- function(age, height, reference) {
  curve <- sitar_curve(reference)
  centre <- reference$centre
  variance <- reference$sd^2
  prior <- solve(reference$covariance)

  misfit <- function(p) {
    fitted <- p[1] + curve((age - centre - p[2]) * exp(p[3]) + centre)
    sum((height - fitted)^2) / variance + drop(p %*% prior %*% p)
  }

  # Several starting points, because an early and a late child can look alike
  fits <- lapply(c(-1.5, 0, 1.5), function(start) {
    p <- c(0, start, 0)
    for (i in 1:100) {
      u <- (age - centre - p[2]) * exp(p[3]) + centre
      slope <- curve(u, deriv = 1)
      J <- cbind(1, -slope * exp(p[3]), slope * (u - centre))
      H <- crossprod(J) / variance + prior
      move <- drop(solve(H, crossprod(J, height - p[1] - curve(u)) / variance - prior %*% p))
      part <- 1
      while (part > 1e-4 && misfit(p + part * move) > misfit(p)) part <- part / 2
      if (part <= 1e-4) break
      p <- p + part * move
      if (max(abs(part * move)) < 1e-6) break
    }
    list(p = p, misfit = misfit(p), se = sqrt(solve(H)[2, 2]))
  })
  best <- fits[[which.min(vapply(fits, `[[`, numeric(1), "misfit"))]]
  if (!all(is.finite(c(best$p, best$se)))) return(NULL)
  best
}

# One entry per athlete: visits used, and the fit if there is enough data
fit_visits <- function(data) {
  data <- check_visits(data)
  m <- measurements(data)
  usable <- !is.na(m$age) & !is.na(m$height) & !is.na(m$male) & m$age >= 8 & m$age <= 18

  lapply(split(seq_along(usable), factor(data$Athlete, unique(data$Athlete))), function(rows) {
    gender <- data$Gender[rows[1]]
    rows <- rows[usable[rows]]
    out <- list(athlete = data$Athlete[rows[1]], gender = gender, age = m$age[rows], height = m$height[rows])
    # 0.95 years, so yearly visits that are a few days early still count
    if (length(rows) >= 3 && diff(range(out$age)) >= 0.95) {
      reference <- growth_reference[[gender]]
      fit <- fit_child(out$age, out$height, reference)
      if (!is.null(fit)) {
        curve <- sitar_curve(reference)
        stretch <- exp(fit$p[3])
        out$phv <- reference$centre + fit$p[2] + (reference$phv - reference$centre) / stretch
        out$se <- fit$se
        out$peak <- curve(reference$phv, deriv = 1) * stretch
        out$velocity <- function(age) {
          curve((age - reference$centre - fit$p[2]) * stretch + reference$centre, deriv = 1) * stretch
        }
      }
    }
    out
  })
}

warn_not_fitted <- function(fits) {
  missing <- vapply(fits, function(f) is.null(f$phv), logical(1))
  warn_athletes(names(fits), missing,
                "At least 3 heights over 1 year, from age 8 to 18, are needed, so age at PHV is NA for")
}

#' Age at PHV from repeated heights (SITAR)
#'
#' Estimates when each athlete reaches peak height velocity (PHV) from their own measured growth, with the SITAR method. It only needs heights, but from at least 3 visits over 1 year. To see it use **`plot_growth_rate()`**
#'
#' @details
#' SITAR (Cole et al., 2010) takes the average growth curve and moves it up or down, earlier or later, and stretches it in time until it fits the athlete. The average curves come from the Berkeley Growth Study: 39 boys and 54 girls measured in California from about 1930 to 1950. Children today tend to mature earlier and other populations differ, but the athlete's own heights matter more as visits build up.
#'
#' **How accurate is it?** We tested this on the same children, leaving each one out of the average curve in turn, and compared 3 to 5 visits with the result from all their visits up to age 18. The typical error in age at PHV was:
#'  - about 0.5 years when the last visit was before PHV. This is no better than `maturity_offset()`, so don't rely on it to predict the spurt.
#'  - about 0.3 years when the last visit was 1 year after PHV.
#'  - about 0.15 years when the last visit was 3 years after PHV.
#'
#' The likely range included the right age about 9 times out of 10.
#'
#' The method is therefore most useful to confirm when PHV happened. Expect larger errors in athletes who differ from these children.
#'
#' Visits before age 8 or after 18 are not used.
#'
#' @param data A data frame with one row per athlete and visit. See data_visits for formatting reference.
#' @return A data frame with one row per athlete and the following columns:
#'  \describe{
#'          \item{Athlete}{The name of the athlete}
#'          \item{Gender}{The gender of the athlete}
#'          \item{Visits}{The number of visits used}
#'          \item{`First Age`, `Last Age`}{Age in years at the first and last of those visits}
#'          \item{`Age @@ PHV`}{The estimated age at PHV}
#'          \item{`Lower Age @@ PHV`, `Upper Age @@ PHV`}{The likely range, 2 standard errors either side}
#'          \item{`Peak Growth Rate (CM/year)`}{The estimated growth rate at PHV}
#'          \item{`Maturity Offset (years)`}{Years from PHV at the last visit. Negative before PHV, positive after.}
#'          \item{`PHV Status`}{`"Before"` or `"After"` PHV at the last visit, or `"Around"` if the likely range includes it}
#'     }
#'
#' @references
#'     - Cole, T.J., Donaldson, M.D.C., & Ben-Shlomo, Y., 2010. SITAR: a useful instrument for growth curve analysis. International Journal of Epidemiology, 39(6), 1558-1566.
#'     - Tuddenham, R.D., & Snyder, M.M., 1954. Physical growth of California boys and girls from birth to eighteen years. University of California Publications in Child Development, 1, 183-364.
#'
#' @export
#' @examples
#' sitar_phv(data_visits)
#'

sitar_phv <- function(data) {

  fits <- fit_visits(data)
  warn_not_fitted(fits)

  # Missing pieces become NA
  get <- function(what) {
    vapply(fits, function(f) if (is.null(f[[what]])) NA_real_ else f[[what]], numeric(1), USE.NAMES = FALSE)
  }
  from_ages <- function(f) {
    vapply(fits, function(x) if (length(x$age) == 0) NA_real_ else f(x$age), numeric(1), USE.NAMES = FALSE)
  }
  last <- from_ages(max)
  phv <- get("phv")
  lower <- phv - 2 * get("se")
  upper <- phv + 2 * get("se")

  data.frame(
    Athlete = names(fits),
    Gender = vapply(fits, `[[`, character(1), "gender", USE.NAMES = FALSE),
    Visits = vapply(fits, function(f) length(f$age), integer(1), USE.NAMES = FALSE),
    `First Age` = round(from_ages(min), 1),
    `Last Age` = round(last, 1),
    `Age @ PHV` = round(phv, 1),
    `Lower Age @ PHV` = round(lower, 1),
    `Upper Age @ PHV` = round(upper, 1),
    `Peak Growth Rate (CM/year)` = round(get("peak"), 1),
    `Maturity Offset (years)` = round(last - phv, 1),
    `PHV Status` = factor(ifelse(last < lower, "Before", ifelse(last > upper, "After", "Around")),
                          c("Before", "Around", "After")),
    check.names = FALSE)
}
