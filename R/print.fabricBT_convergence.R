#' Show the convergence results
#'
#' @description
#' This method shows the pooled results of [check_convergence()] as a table:
#' the ESS, R-hat and the upper confidence limit of R-hat for each parameter.
#' Values that show a problem are in colour:
#'
#' * ESS: yellow from 100 to 200, red below 100.
#' * R-hat and its upper confidence limit: yellow from 1.05 to 1.10, red
#'   above 1.10.
#'
#' @param x The result of [check_convergence()].
#' @param ... Not used.
#'
#' @return `x`, invisibly.
#'
#' @export
print.fabricBT_convergence <- function(x, ...) {
  pooled <- x$pooled
  n_chains <- length(unique(x$per_chain$chain))
  n_samples <- attr(x, "n_samples")
  each <- if (n_chains > 1) " each" else ""
  header <- cli::format_inline(
    "Convergence of {n_chains} chain{?s} (pooled, {n_samples} samples{each})"
  )
  parameter <- format(c("Parameter", pooled$parameter))
  ess <- .format_cells("ESS", formatC(pooled$ESS, format = "f", digits = 0))
  rhat <- .format_cells("R-hat", formatC(pooled$rhat, format = "f", digits = 3))
  upper <- .format_cells(
    "Upper R-hat",
    formatC(pooled$upper_rhat, format = "f", digits = 3)
  )
  body <- seq_along(pooled$parameter) + 1
  ess[body] <- .paint(ess[body], .ess_level(pooled$ESS))
  rhat[body] <- .paint(rhat[body], .rhat_level(pooled$rhat))
  upper[body] <- .paint(upper[body], .rhat_level(pooled$upper_rhat))
  parameter[1] <- cli::col_cyan(parameter[1])
  ess[1] <- cli::col_cyan(ess[1])
  rhat[1] <- cli::col_cyan(rhat[1])
  upper[1] <- cli::col_cyan(upper[1])
  legend <- paste0(
    cli::col_yellow("Yellow"),
    ": ESS 100 to 200, or R-hat 1.05 to 1.10. ",
    cli::col_red("Red"),
    ": ESS below 100, or R-hat above 1.10."
  )
  # One call on the cli stream, so console output from the progress bars
  # can't interleave with the table.
  cli::cli_verbatim(c(
    cli::rule(left = header),
    paste(parameter, ess, rhat, upper, sep = "  "),
    " ",
    legend
  ))
  invisible(x)
}

# Internals --------------------------------------------------------------

#' Get the colour level of ESS values
#'
#' @param x A numeric vector of ESS values.
#' @return A character vector: `"red"`, `"yellow"` or `"none"`.
#' @noRd
.ess_level <- function(x) {
  level <- rep("none", length(x))
  level[!is.na(x) & x < 200] <- "yellow"
  level[!is.na(x) & x < 100] <- "red"
  level
}

#' Align the cells of one table column
#'
#' @param header A string. The column header.
#' @param values A character vector. The formatted values.
#' @return A character vector with the header and the values, aligned to the
#'   right with the same width.
#' @noRd
.format_cells <- function(header, values) {
  format(c(header, values), justify = "right")
}

#' Colour table cells
#'
#' @param text A character vector. The aligned cells.
#' @param level A character vector: `"red"`, `"yellow"` or `"none"`.
#' @return A character vector with ANSI colours where `level` is not `"none"`.
#' @noRd
.paint <- function(text, level) {
  text[level == "red"] <- cli::col_red(text[level == "red"])
  text[level == "yellow"] <- cli::col_yellow(text[level == "yellow"])
  text
}

#' Get the colour level of R-hat values
#'
#' @param x A numeric vector of R-hat values.
#' @return A character vector: `"red"`, `"yellow"` or `"none"`.
#' @noRd
.rhat_level <- function(x) {
  level <- rep("none", length(x))
  level[!is.na(x) & x >= 1.05] <- "yellow"
  level[!is.na(x) & x > 1.10] <- "red"
  level
}
