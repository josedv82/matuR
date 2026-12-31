# Average growth curves for sitar_phv(), saved in R/sysdata.rda.
#
# Fits the SITAR model (Cole et al., 2010) to the Berkeley Growth Study
# (Tuddenham & Snyder, 1954; 39 boys and 54 girls, from the fda package), using
# heights from age 8 to 18. Each child's curve is the average curve moved up or
# down (size), earlier or later (timing), and stretched in time (intensity).

library(splines)
growth <- fda::growth

fit_sitar <- function(heights, centre, from = 8, to = 18, df = 6) {
  keep <- growth$age >= from & growth$age <= to
  x <- growth$age[keep]
  y <- heights[keep, , drop = FALSE]
  n <- ncol(y)

  knots <- quantile(x, seq_len(df - 1) / df, names = FALSE)
  basis <- function(u) cbind(1, ns(u, knots = knots, Boundary.knots = c(from, to)))
  slope <- function(u) (basis(u + 1e-3) - basis(u - 1e-3)) / 2e-3
  warp <- function(p) (x - centre - p[2]) * exp(p[3]) + centre

  p <- matrix(0, n, 3)
  covariance <- diag(c(6.5, 1, 0.12)^2)
  variance <- 0.25
  spread <- array(0, c(3, 3, n))
  beta <- lm.fit(basis(rep(x, n)), as.vector(y))$coefficients

  for (iteration in 1:300) {
    previous <- beta
    prior <- solve(covariance)
    # 1. Each child's size, timing and intensity, given the average curve
    for (i in seq_len(n)) {
      q <- p[i, ]
      for (step in 1:15) {
        u <- warp(q)
        d <- slope(u) %*% beta
        J <- cbind(1, -d * exp(q[3]), d * (u - centre))
        H <- crossprod(J) / variance + prior
        move <- solve(H, crossprod(J, y[, i] - q[1] - basis(u) %*% beta) / variance - prior %*% q)
        move <- move * min(1, 0.5 / max(abs(move[2:3])))
        q <- q + as.vector(move)
        if (max(abs(move)) < 1e-7) break
      }
      p[i, ] <- q
      spread[, , i] <- solve(H)
    }
    p <- sweep(p, 2, colMeans(p))
    covariance <- crossprod(p) / n + apply(spread, 1:2, mean)
    # 2. The average curve, given the children
    u <- as.vector(apply(p, 1, warp))
    sized <- as.vector(sweep(y, 2, p[, 1]))
    beta <- lm.fit(basis(u), sized)$coefficients
    variance <- sum((sized - basis(u) %*% beta)^2) / (length(sized) - df - 1 - 2 * n)
    if (max(abs(beta - previous)) < 1e-6) break
  }

  curve <- function(t) as.vector(basis(t) %*% beta)
  t <- seq(from + 0.5, to - 0.5, 0.005)
  age <- seq(from, to, 0.1)
  list(centre = centre, phv = t[which.max(diff(curve(t)))] + 0.0025,
       age = age, height = curve(age),
       covariance = covariance, sd = sqrt(variance))
}

# Ages are centred on the average age at PHV, which comes from the fit itself
fit_centred <- function(heights, centre) {
  for (i in 1:4) {
    fit <- fit_sitar(heights, centre)
    if (abs(fit$phv - centre) < 0.004) break
    centre <- fit$phv
  }
  fit
}

growth_reference <- list(Male = fit_centred(growth$hgtm, 13.5),
                         Female = fit_centred(growth$hgtf, 11.7))

usethis::use_data(growth_reference, internal = TRUE, overwrite = TRUE)
