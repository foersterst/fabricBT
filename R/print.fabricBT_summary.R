#' Show the summary of the parameters
#'
#' @description
#' This method shows the pooled results of [summarise_log()] as a table: the
#' mean, the median, the standard deviation, the standard deviation of the
#' chain means (SD chains) and the interval of each parameter. The values have
#' 4 significant digits.
#'
#' @param x The result of [summarise_log()].
#' @param ... Not used.
#'
#' @return `x`, invisibly.
#'
#' @export
print.fabricBT_summary <- function(x, ...) {
  pooled <- x$pooled
  n_chains <- attr(x, "n_chains")
  n_samples <- attr(x, "n_samples")
  percent <- format(attr(x, "prob") * 100)
  interval <- if (attr(x, "interval_type") == "ci") "CI" else "HPD interval"
  header <- cli::format_inline(
    "Summary of {n_chains} chain{?s} (pooled, {n_samples} samples, {percent}% {interval})"
  )
  .print_table(
    header,
    list(
      format(c("Parameter", pooled$parameter)),
      .format_cells("Mean", .format_number(pooled$mean)),
      .format_cells("Median", .format_number(pooled$median)),
      .format_cells("SD", .format_number(pooled$sd)),
      .format_cells("SD chains", .format_number(pooled$sd_chains)),
      .format_cells("Lower", .format_number(pooled$lower)),
      .format_cells("Upper", .format_number(pooled$upper))
    )
  )
  invisible(x)
}

# Internals --------------------------------------------------------------

#' Format numbers with 4 significant digits
#'
#' @param x A numeric vector.
#' @return A character vector. The function does not use scientific notation.
#' @noRd
.format_number <- function(x) {
  formatC(x, digits = 4, format = "fg")
}
