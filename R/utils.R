# Internals --------------------------------------------------------------

#' Get the folder of a software path
#'
#' @param path A string. The path of a folder or of a program in that folder.
#' @return A string. The folder that contains the programs.
#' @noRd
.as_dir <- function(path) {
  if (file.exists(path) && !dir.exists(path)) {
    return(dirname(path))
  }
  path
}

#' Check that an argument is `TRUE` or `FALSE`
#'
#' @param x The value to check.
#' @param arg The name of the argument for the error message.
#' @param call The environment of the function that the error message shows.
#' @return `NULL`, invisibly.
#' @noRd
.check_flag <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_bool(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be {.code TRUE} or {.code FALSE}, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
  invisible()
}

#' Check that an argument contains whole numbers
#'
#' @param x The value to check.
#' @param min A number. The smallest permitted value.
#' @param arg The name of the argument for the error message.
#' @param call The environment of the function that the error message shows.
#' @return `NULL`, invisibly.
#' @noRd
.check_whole <- function(
  x,
  min,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (
    !is.numeric(x) ||
      length(x) < 1 ||
      anyNA(x) ||
      any(x != round(x)) ||
      any(x < min)
  ) {
    cli::cli_abort(
      "{.arg {arg}} must contain whole numbers of {min} or more.",
      call = call
    )
  }
  invisible()
}

#' Get the path of the fabricBT configuration file
#'
#' @return A string. The path of `software.dcf` in the user configuration
#'   folder of fabricBT.
#' @noRd
.config_file <- function() {
  file.path(tools::R_user_dir("fabricBT", "config"), "software.dcf")
}

#' Find the full path of one program
#'
#' @param program A string. The name of the program, without the `.exe`
#'   extension, for example `"BayesTraitsV5"`.
#' @param call The environment of the function that the error message shows.
#' @return A string. The full path of the program.
#' @noRd
.find_program <- function(program, call = rlang::caller_env()) {
  table <- .software_table()
  i <- which(vapply(table$programs, \(x) program %in% x, logical(1)))
  found <- .find_software(table$software[[i]])
  if (is.na(found$path)) {
    label <- table$label[[i]]
    cli::cli_abort(
      c(
        "Can't find {.field {label}}.",
        "i" = "Run {.run fabricBT::check_software()} to see the missing software.",
        "i" = "Use {.run fabricBT::install_software()} to install it.",
        "i" = "Or use {.fn fabricBT::set_software_path} to give its folder."
      ),
      call = call
    )
  }
  .program_path(found$path, program)
}

#' Find the folder of one software package
#'
#' The function looks in four places, in this order: the R option
#' `fabricBT.<software>`, the environment variable `FABRICBT_<SOFTWARE>`, the
#' configuration file, and the system `PATH`. It uses the first folder that
#' has all the programs of the software package.
#'
#' @param software A string. One value of `.software_table()$software`.
#' @return A list with the elements `path` (the normalized folder) and
#'   `source` (`"option"`, `"envvar"`, `"config"` or `"path"`). Both elements
#'   are `NA` if the function can't find the software.
#' @noRd
.find_software <- function(software) {
  table <- .software_table()
  programs <- table$programs[[match(software, table$software)]]
  on_path <- Sys.which(programs[[1]])
  candidates <- c(
    option = getOption(paste0("fabricBT.", software), ""),
    envvar = Sys.getenv(paste0("FABRICBT_", toupper(software))),
    config = .read_config()[[software]] %||% "",
    path = if (nzchar(on_path)) dirname(on_path) else ""
  )
  for (source in names(candidates)) {
    dir <- candidates[[source]]
    if (nzchar(dir) && length(.missing_programs(.as_dir(dir), programs)) == 0) {
      path <- normalizePath(.as_dir(dir), winslash = "/")
      return(list(path = path, source = source))
    }
  }
  list(path = NA_character_, source = NA_character_)
}

#' List the programs that are not in a folder
#'
#' @param dir A string. The folder to examine.
#' @param programs A character vector. The program names, without the `.exe`
#'   extension.
#' @return A character vector with the names of the programs that are not in
#'   `dir`.
#' @noRd
.missing_programs <- function(dir, programs) {
  programs[!file.exists(.program_path(dir, programs))]
}

#' Make the full path of a program for the current operating system
#'
#' @param dir A string. The folder of the program.
#' @param program A character vector. The program names, without the `.exe`
#'   extension.
#' @return A character vector with the full paths. On Windows, the paths end
#'   in `.exe`.
#' @noRd
.program_path <- function(dir, program) {
  if (.Platform$OS.type == "windows") {
    program <- paste0(program, ".exe")
  }
  file.path(dir, program)
}

#' Read the configuration file
#'
#' @return A named list with one folder for each saved software package. The
#'   list is empty if the configuration file does not exist.
#' @noRd
.read_config <- function() {
  file <- .config_file()
  if (!file.exists(file)) {
    return(list())
  }
  as.list(read.dcf(file)[1, ])
}

#' Get the table of software packages and their programs
#'
#' @return A tibble with the columns `software` (the internal name), `label`
#'   (the name for messages) and `programs` (a list of the programs that the
#'   software package must have).
#' @noRd
.software_table <- function() {
  tibble::tibble(
    software = c("bayestraits", "fabric_tools", "post_processor"),
    label = c("BayesTraits", "FabricTools", "FabricPostProcessor"),
    programs = list(
      "BayesTraitsV5",
      c("FabricUniversalPrior", "GetTerminalBranchLength", "PruneToUniqueData"),
      c("FabricPostProcessor", "CombineFabric")
    )
  )
}

#' Write folders to the configuration file
#'
#' The function keeps the saved folders of the software packages that are not
#' in `paths`.
#'
#' @param paths A named list of folders. The names are values of
#'   `.software_table()$software`.
#' @return The path of the configuration file, invisibly.
#' @noRd
.write_config <- function(paths) {
  file <- .config_file()
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  config <- utils::modifyList(.read_config(), paths)
  writeLines(paste0(names(config), ": ", unlist(config)), file)
  invisible(file)
}
