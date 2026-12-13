#' Check the external software
#'
#' @description
#' `check_software()` finds the three software packages that fabricBT uses:
#'
#' * BayesTraits V5 (`BayesTraitsV5`).
#' * FabricTools (`FabricUniversalPrior`, `GetTerminalBranchLength` and
#'   `PruneToUniqueData`).
#' * FabricPostProcessor (`FabricPostProcessor` and `CombineFabric`).
#'
#' The function shows the status of each software package in the console.
#'
#' @details
#' Each software package is a folder that contains its programs. The function
#' looks for each folder in these places, in this order:
#'
#' 1. The R option `fabricBT.bayestraits`, `fabricBT.fabric_tools` or
#'    `fabricBT.post_processor`.
#' 2. The environment variable `FABRICBT_BAYESTRAITS`, `FABRICBT_FABRIC_TOOLS`
#'    or `FABRICBT_POST_PROCESSOR`.
#' 3. The folders that you saved with [set_software_path()].
#' 4. The system `PATH`.
#'
#' The function uses the first folder that contains all the programs of the
#' software package. It does not use a folder if a program is missing.
#'
#' @return A tibble with one row for each software package, invisibly. The
#'   tibble has these columns:
#'   * `software`: The name of the software package.
#'   * `found`: `TRUE` if the function found the software package.
#'   * `path`: The folder of the software package.
#'   * `source`: The place where the function found the folder: `"option"`,
#'     `"envvar"`, `"config"` or `"path"`.
#'   * `version`: The version of BayesTraits. This value is `NA` for the other
#'     software packages.
#'
#' @seealso [set_software_path()] to save the folder of a software package.
#'
#' @export
#' @examples
#' check_software()
check_software <- function() {
  table <- .software_table()
  n <- nrow(table)
  info <- vector("list", n)
  cli::cli_progress_bar("Checking software", total = n)
  for (i in seq_len(n)) {
    info[[i]] <- .find_software(table$software[[i]])
    info[[i]]$version <- .read_version(info[[i]]$path, table$software[[i]])
    cli::cli_progress_update()
  }
  cli::cli_progress_done()
  result <- tibble::tibble(
    software = table$label,
    found = vapply(info, \(x) !is.na(x$path), logical(1)),
    path = vapply(info, \(x) x$path, character(1)),
    source = vapply(info, \(x) x$source, character(1)),
    version = vapply(info, \(x) x$version, character(1))
  )
  .report_software(result)
  invisible(result)
}

# Internals --------------------------------------------------------------

#' Read the version of BayesTraits
#'
#' BayesTraits shows its version in the first line of its output. Then it
#' waits for the Enter key, so the function sends an empty line to it.
#'
#' @param dir A string. The folder of the software package, or `NA`.
#' @param software A string. One value of `.software_table()$software`.
#' @return A string with the version, for example `"5.0.4"`. The value is
#'   `NA` for software packages other than BayesTraits, or if the function
#'   can't read the version.
#' @noRd
.read_version <- function(dir, software) {
  if (is.na(dir) || software != "bayestraits") {
    return(NA_character_)
  }
  stdin <- tempfile()
  on.exit(unlink(stdin))
  writeLines("", stdin)
  out <- tryCatch(
    processx::run(
      .program_path(dir, "BayesTraitsV5"),
      stdin = stdin,
      error_on_status = FALSE,
      timeout = 10
    ),
    error = \(e) list(stdout = "")
  )
  stringr::str_match(out$stdout, "BayesTraits V([0-9.]+)")[, 2]
}

#' Show the status of the software packages in the console
#'
#' @param result The tibble that `check_software()` makes.
#' @return `NULL`, invisibly.
#' @noRd
.report_software <- function(result) {
  sources <- c(
    option = "R option",
    envvar = "environment variable",
    config = "saved folder",
    path = "system PATH"
  )
  for (i in seq_len(nrow(result))) {
    name <- result$software[[i]]
    if (!result$found[[i]]) {
      cli::cli_alert_danger("{.field {name}}: not found.")
      next
    }
    path <- result$path[[i]]
    source <- sources[[result$source[[i]]]]
    version <- result$version[[i]]
    if (is.na(version)) {
      cli::cli_alert_success("{.field {name}}: {.path {path}} ({source}).")
    } else {
      cli::cli_alert_success(
        "{.field {name}} {version}: {.path {path}} ({source})."
      )
    }
  }
  if (!all(result$found)) {
    cli::cli_alert_info(
      "Use {.run fabricBT::install_software()} to install the missing software."
    )
    cli::cli_alert_info(
      "Or use {.fn fabricBT::set_software_path} to give the folders."
    )
  }
  invisible()
}
