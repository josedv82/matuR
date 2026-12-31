# Years from peak height velocity by each method. All take age in years, and
# height and sitting height in cm.

# Moore et al. (2015), sitting height. Published for boys only.
moore1_offset <- function(age, male, sitting) {
  ifelse(male, -8.128741 + 0.0070346 * age * sitting, NA_real_)
}

# Moore et al. (2015), standing height
moore2_offset <- function(age, male, height) {
  ifelse(male,
         -7.999994 + 0.0036124 * age * height,
         -7.709133 + 0.0042232 * age * height)
}

# Fransen et al. (2018) maturity ratio: age divided by age at PHV. Boys only.
# Some reviews print the intercept as negative, which gives impossible ratios.
fransen_ratio <- function(age, male, height, sitting, weight) {
  leg <- height - sitting
  ratio <- 6.986547255416 +
    0.115802846632 * age + 0.001450825199 * age^2 +
    0.004518400406 * weight - 0.000034086447 * weight^2 -
    0.151951447289 * height + 0.000932836659 * height^2 - 0.000001656585 * height^3 +
    0.032198263733 * leg - 0.000269025264 * leg^2 -
    0.000760897942 * height * age
  ifelse(male, ratio, NA_real_)
}

offset_methods <- c(mirwald = "Mirwald", moore1 = "Moore 1", moore2 = "Moore 2",
                    fransen = "Fransen")

#' Maturity offset and age at PHV by several methods
#'
#' Calculates how far each athlete is from peak height velocity (PHV) with up to four published equations, so they can be compared. To see them together use **`plot_phv_methods()`**
#'
#' @details
#' \describe{
#'    \item{`"mirwald"`}{Mirwald et al. (2002). Uses age, height, sitting height and weight. The same values as `maturation_cm()`.}
#'    \item{`"moore1"`}{Moore et al. (2015), with age and sitting height. Males only.}
#'    \item{`"moore2"`}{Moore et al. (2015), with age and standing height.}
#'    \item{`"fransen"`}{Fransen et al. (2018) maturity ratio, with age, height, sitting height and weight. Males only.}
#' }
#'
#' Females get `NA` from the methods published for males only.
#'
#' Fransen is very sensitive to sitting height. If it is far from the other methods, check that measurement first. Some athletes in `data_sample`, which is not real data, have unusually short sitting heights, so their Fransen results are not realistic.
#'
#' All these equations tend to predict PHV too late in early maturers and too early in late maturers, and they are least reliable far from PHV. A warning names athletes outside the ages covered: 8 to 16 for Mirwald and 8 to 17 for the others. Use the result as a guide, not as an exact date.
#'
#' @param data A data frame. See data_sample for formatting reference.
#' @param methods A character vector with the methods to use. All of them by default.
#' @return A data frame with one row per athlete and method, and the following columns:
#'  \describe{
#'          \item{Athlete}{The name of the athlete}
#'          \item{Gender}{The gender of the athlete}
#'          \item{Age}{Age in years at the time of testing}
#'          \item{Method}{The method used}
#'          \item{`Maturity Offset (years)`}{Years from PHV. Negative before PHV, positive after.}
#'          \item{`Age @@ PHV`}{The estimated age at PHV}
#'          \item{`Maturity Ratio`}{Age divided by age at PHV. Below 1 before PHV, above 1 after.}
#'     }
#'
#' @references
#'     - Mirwald, R.L., Baxter-Jones, A.D.G., Bailey, D.A., & Beunen, G.P., 2002. An assessment of maturity from anthropometric measurements. Medicine and Science in Sports and Exercise, 34(4), 689-694.
#'     - Moore, S.A., McKay, H.A., Macdonald, H., Nettlefold, L., Baxter-Jones, A.D.G., Cameron, N., & Brasher, P.M.A., 2015. Enhancing a somatic maturity prediction model. Medicine and Science in Sports and Exercise, 47(8), 1755-1764.
#'     - Fransen, J., Bush, S., Woodcock, S., Novak, A., Deprez, D., Baxter-Jones, A.D.G., Vaeyens, R., & Lenoir, M., 2018. Improving the prediction of maturity from anthropometric variables using a maturity ratio. Pediatric Exercise Science, 30(2), 296-307.
#'     - Koziel, S.M., & Malina, R.M., 2018. Modified maturity offset prediction equations: validation in independent longitudinal samples of boys and girls. Sports Medicine, 48, 221-236.
#'
#' @export
#' @examples
#' maturity_offset(data_sample)
#' maturity_offset(data_sample, methods = c("moore1", "moore2"))
#'

maturity_offset <- function(data, methods = c("mirwald", "moore1", "moore2", "fransen")) {

  methods <- match.arg(methods, several.ok = TRUE)
  data <- check_data(data)
  m <- measurements(data)

  offsets <- lapply(methods, function(method) {
    switch(method,
           mirwald = mirwald_offset(m$age, m$male, m$height, m$sitting, m$weight),
           moore1 = moore1_offset(m$age, m$male, m$sitting),
           moore2 = moore2_offset(m$age, m$male, m$height),
           fransen = m$age - m$age / fransen_ratio(m$age, m$male, m$height, m$sitting, m$weight))
  })

  used <- data[setdiff(names(data), c("Mothers Height (CM)", "Fathers Height (CM)"))]
  warn_athletes(data$Athlete, !stats::complete.cases(used),
                "Missing measurements, so some results are NA for")
  oldest <- if ("mirwald" %in% methods) 16 else 17
  outside <- !is.na(m$age) & (m$age < 8 | m$age > oldest)
  warn_athletes(data$Athlete, outside,
                paste0("Outside the ages the equations cover (8 to ", oldest, "), so treat with caution"))

  rows <- rep(seq_len(nrow(data)), each = length(methods))
  offset <- as.vector(do.call(rbind, offsets))
  age <- m$age[rows]

  out <- data[rows, c("Athlete", "Gender")]
  rownames(out) <- NULL
  out$Age <- round(age, 1)
  out$Method <- rep(unname(offset_methods[methods]), times = nrow(data))
  out$`Maturity Offset (years)` <- round(offset, 1)
  out$`Age @ PHV` <- round(age - offset, 1)
  out$`Maturity Ratio` <- round(age / (age - offset), 2)

  out
}
