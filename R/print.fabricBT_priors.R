#' Show the priors
#'
#' @description
#' This method shows the result of [tune_priors()] in two sections. The beta
#' prior section shows a table with the log-likelihood, the mode, the
#' threshold and the prior string of each distribution. The best distribution
#' is in green. The trend prior section shows the trend prior and how the
#' function calculated it. At the end, the method shows the code for the
#' priors in [fit_fabric()].
#'
#' @param x The result of [tune_priors()].
#' @param ... Not used.
#'
#' @return `x`, invisibly.
#'
#' @export
print.fabricBT_priors <- function(x, ...) {
  fits <- x$fits
  trend <- x$trend
  n <- nrow(x$branches)
  sigma2 <- .format_number(x$bm$sigma2)
  cli::cli_alert_success("Priors from {n} branches (sigma^2 = {sigma2})")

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
  .print_table(
    "Beta prior",
    columns,
    c(
      paste0(cli::col_green("Green"), ": best prior (the highest log-likelihood)."),
      cli::format_inline(
        "Threshold: for a cost of {cost} ({.code beta_cost = {cost}} in {.fn fit_fabric})."
      )
    )
  )

  height <- .format_number(trend$tree_height)
  cli::cli_verbatim(c(
    " ",
    cli::rule(left = "Trend prior"),
    cli::format_inline("Prior: {.val {trend$prior}}"),
    cli::format_inline(
      "sd = {trend$scale} * sqrt(sigma^2 / T), with T = {height} (the root-to-tip distance)."
    ),
    " ",
    cli::format_inline(
      "Use: {.code priors = list(beta = \"{x$priors$beta}\", trend = \"{x$priors$trend}\")}"
    )
  ))
  invisible(x)
}
