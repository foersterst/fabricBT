#' Show the fits of the beta prior
#'
#' @description
#' This method shows the result of [tune_beta_prior()] as a table: the
#' log-likelihood, the mode, the threshold and the prior string of each
#' distribution. The best distribution is in green. Below the table, the
#' method shows the code for the prior in [fit_fabric()].
#'
#' @param x The result of [tune_beta_prior()].
#' @param ... Not used.
#'
#' @return `x`, invisibly.
#'
#' @export
print.fabricBT_beta_prior <- function(x, ...) {
  fits <- x$fits
  n <- nrow(x$branches)
  sigma2 <- .format_number(x$bm$sigma2)
  header <- cli::format_inline(
    "Beta prior from {n} branches (sigma^2 = {sigma2})"
  )
  distribution <- format(c("Distribution", fits$distribution))
  body <- seq_len(nrow(fits)) + 1
  distribution[body][fits$best] <- cli::col_green(distribution[body][fits$best])
  threshold <- ifelse(is.na(fits$threshold), "none", .format_number(fits$threshold))
  columns <- list(
    distribution,
    .format_cells("Log-lik", formatC(fits$loglik, format = "f", digits = 2)),
    .format_cells("Mode", .format_number(fits$mode)),
    .format_cells("Threshold", threshold),
    format(c("Prior", fits$prior))
  )
  cost <- attr(x, "cost")
  legend <- c(
    paste0(cli::col_green("Green"), ": best prior (the highest log-likelihood)."),
    cli::format_inline("Threshold: for a cost of {cost} ({.code beta_cost = {cost}} in {.fn fit_fabric})."),
    cli::format_inline("Use: {.code priors = list(beta = \"{x$prior}\")}")
  )
  .print_table(header, columns, legend)
  invisible(x)
}
