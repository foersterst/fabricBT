#' Show the summary of the log marginal likelihoods
#'
#' @description
#' This method shows a summary of the result of [summarise_stones()]: the log
#' marginal likelihood of each chain, the mean, the standard deviation, the
#' minimum, the maximum and the range. It also shows the chain that is most
#' different from the mean.
#'
#' If the tibble does not have the columns `chain` and `lml`, the method shows
#' the tibble as usual.
#'
#' @param x The result of [summarise_stones()].
#' @param ... Not used.
#'
#' @return `x`, invisibly.
#'
#' @export
print.fabricBT_stones <- function(x, ...) {
  if (!all(c("chain", "lml") %in% names(x)) || nrow(x) == 0) {
    return(NextMethod())
  }
  lml <- x$lml
  n <- length(lml)
  m <- mean(lml)
  fmt <- \(v) formatC(v, format = "f", digits = 3)
  values <- paste0(x$chain, ": ", fmt(lml))
  cli::cli_rule(left = "Log marginal likelihood of {n} chain{?s}")
  bullets <- c(
    "*" = "Chains: {values}",
    "*" = "Mean: {fmt(m)}",
    "*" = "SD: {fmt(stats::sd(lml))}",
    "*" = "Min: {fmt(min(lml))} (chain {x$chain[which.min(lml)]})",
    "*" = "Max: {fmt(max(lml))} (chain {x$chain[which.max(lml)]})",
    "*" = "Range: {fmt(max(lml) - min(lml))}"
  )
  if (n > 1) {
    far <- which.max(abs(lml - m))
    side <- if (lml[[far]] > m) "above" else "below"
    bullets <- c(
      bullets,
      "i" = "Chain {x$chain[far]} is the most different from the mean: {fmt(abs(lml[far] - m))} log units {side} the mean."
    )
  }
  cli::cli_bullets(bullets)
  invisible(x)
}
