#' Save the folders of the external software
#'
#' @description
#' `set_software_path()` saves the folder of one or more software packages
#' that fabricBT uses. Use it when the software is already on your computer.
#' fabricBT keeps the folders in a configuration file, so you do this step
#' one time only.
#'
#' Each folder must contain all the programs of its software package. You can
#' also give the path of one program. Then the function uses the folder of
#' that program.
#'
#' @param bayestraits A string. The folder that contains `BayesTraitsV5`.
#' @param fabric_tools A string. The folder that contains
#'   `FabricUniversalPrior`, `GetTerminalBranchLength` and
#'   `PruneToUniqueData`.
#' @param post_processor A string. The folder that contains
#'   `FabricPostProcessor` and `CombineFabric`.
#'
#' @details
#' Give only the folders that you want to change. The function keeps the
#' saved folders of the other software packages.
#'
#' The configuration file is in [tools::R_user_dir()] (`which = "config"`).
#' The R options and environment variables that [check_software()] lists have
#' priority over the saved folders.
#'
#' @return A named list with the normalized folders that the function saved,
#'   invisibly.
#'
#' @seealso [check_software()] to see the status of the software.
#'
#' @export
#' @examples
#' \dontrun{
#' set_software_path(
#'   bayestraits = "~/software/BayesTraitsV5.0.4-macOS-universal",
#'   fabric_tools = "~/software/FabricToolsV1.0.0-OSX-ARM",
#'   post_processor = "~/software/FabricPostProcessorV1.1-OSX-ARM"
#' )
#' }
set_software_path <- function(
  bayestraits = NULL,
  fabric_tools = NULL,
  post_processor = NULL
) {
  paths <- list(
    bayestraits = bayestraits,
    fabric_tools = fabric_tools,
    post_processor = post_processor
  )
  paths <- Filter(Negate(is.null), paths)
  if (length(paths) == 0) {
    cli::cli_abort(c(
      "You must give the folder of one or more software packages.",
      "i" = "Use {.arg bayestraits}, {.arg fabric_tools} or {.arg post_processor}."
    ))
  }
  cli::cli_progress_bar("Checking folders", total = length(paths))
  for (software in names(paths)) {
    paths[[software]] <- .check_software_dir(paths[[software]], software)
    cli::cli_progress_update()
  }
  cli::cli_progress_done()
  file <- .write_config(paths)
  table <- .software_table()
  labels <- table$label[match(names(paths), table$software)]
  cli::cli_alert_success(
    "Saved {.field {labels}} in {.file {file}}."
  )
  invisible(paths)
}

# Internals --------------------------------------------------------------

#' Check the folder of one software package
#'
#' @param path The value that the user gave for the software package.
#' @param software A string. One value of `.software_table()$software`. It is
#'   also the name of the argument in `set_software_path()`.
#' @param call The environment of the function that the error message shows.
#' @return A string. The normalized folder.
#' @noRd
.check_software_dir <- function(path, software, call = rlang::caller_env()) {
  if (!rlang::is_string(path) || !nzchar(path)) {
    cli::cli_abort(
      "{.arg {software}} must be a single string, not {.obj_type_friendly {path}}.",
      call = call
    )
  }
  if (!file.exists(path)) {
    cli::cli_abort(
      c(
        "{.arg {software}} must be a folder that exists.",
        "x" = "Can't find {.path {path}}."
      ),
      call = call
    )
  }
  dir <- .as_dir(path)
  table <- .software_table()
  i <- match(software, table$software)
  missing <- .missing_programs(dir, table$programs[[i]])
  if (length(missing) > 0) {
    label <- table$label[[i]]
    cli::cli_abort(
      c(
        "{.arg {software}} must be a folder that contains {.field {label}}.",
        "x" = "{.path {dir}} does not contain {.file {missing}}."
      ),
      call = call
    )
  }
  normalizePath(dir, winslash = "/")
}
