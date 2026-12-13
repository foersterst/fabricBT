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

#' Check that an argument contains the paths of files that exist
#'
#' @param x The value that the user gave.
#' @param arg The name of the argument for the error message.
#' @param call The environment of the function that the error message shows.
#' @return `NULL`, invisibly.
#' @noRd
.check_files <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!is.character(x) || length(x) == 0 || anyNA(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a character vector of paths, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
  missing <- x[!file.exists(x)]
  if (length(missing) > 0) {
    cli::cli_abort(
      c(
        "Can't find {length(missing)} file{?s} in {.arg {arg}}.",
        "x" = "Missing: {.file {utils::head(missing, 5)}}."
      ),
      call = call
    )
  }
  invisible()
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

#' Show a table in the console
#'
#' The function shows the table with one call on the cli stream, so the output
#' of progress bars can't come between the lines of the table.
#'
#' @param title A string. The text of the rule above the table.
#' @param columns A list of aligned character vectors, one for each column.
#'   The first element of each vector is the column header.
#' @param legend `NULL`, or a string to show below the table.
#' @return `NULL`, invisibly.
#' @noRd
.print_table <- function(title, columns, legend = NULL) {
  columns <- purrr::map(columns, \(x) {
    x[1] <- cli::col_cyan(x[1])
    x
  })
  cli::cli_verbatim(c(
    cli::rule(left = title),
    do.call(paste, c(columns, sep = "  ")),
    if (!is.null(legend)) c(" ", legend)
  ))
  invisible()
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

#' Read the samples of a BayesTraits Log file
#'
#' The file has information lines, then a header line that starts with
#' `Iteration`, then one line for each sample. Models with a global trend add
#' a text field (`Global Trend`) at the end of each sample line, so the
#' function keeps only as many fields as the header has.
#'
#' @param log_file A string. The path of the `Log` file.
#' @param call The environment of the function that the error message shows.
#' @return A data frame with one numeric column for each field of the header.
#' @noRd
.read_log <- function(log_file, call = rlang::caller_env()) {
  lines <- readLines(log_file)
  header_row <- which(stringr::str_detect(lines, "^Iteration\t"))[1]
  if (is.na(header_row) || header_row == length(lines)) {
    cli::cli_abort(
      c(
        "Can't find the samples in {.file {log_file}}.",
        "i" = "Make sure that the chain finished."
      ),
      call = call
    )
  }
  strip <- \(x) stringr::str_remove(x, "\t+$")
  header <- stringr::str_split_1(strip(lines[[header_row]]), "\t")
  rows <- stringr::str_split(strip(lines[-seq_len(header_row)]), "\t")
  rows <- rows[lengths(rows) >= length(header)]
  values <- do.call(
    rbind,
    purrr::map(rows, \(x) suppressWarnings(as.numeric(x[seq_along(header)])))
  )
  colnames(values) <- header
  as.data.frame(values, check.names = FALSE)
}

#' Read the samples of several Log files with a progress bar
#'
#' @param logfile A character vector. The paths of the `Log` files.
#' @param call The environment of the function that the error message shows.
#' @return A list of data frames, one for each file.
#' @noRd
.read_logs <- function(logfile, call = rlang::caller_env()) {
  samples <- vector("list", length(logfile))
  cli::cli_progress_bar("Reading log files", total = length(logfile))
  for (i in seq_along(logfile)) {
    samples[[i]] <- .read_log(logfile[[i]], call = call)
    cli::cli_progress_update()
  }
  cli::cli_progress_done()
  samples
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

#' Find the parameters that change during the chains
#'
#' @param samples A list of data frames, one for each chain.
#' @param logfile A character vector. The paths of the `Log` files, for the
#'   error messages.
#' @param call The environment of the function that the error message shows.
#' @return A character vector with the names of the parameters.
#' @noRd
.varying_params <- function(samples, logfile, call = rlang::caller_env()) {
  params <- setdiff(names(samples[[1]]), c("Iteration", "Tree No"))
  same <- purrr::map_lgl(samples, \(x) identical(names(x), names(samples[[1]])))
  if (!all(same)) {
    cli::cli_abort(
      c(
        "The log files must have the same parameters.",
        "x" = "Different from the first file: {.file {logfile[!same]}}.",
        "i" = "Use the log files of one model only."
      ),
      call = call
    )
  }
  all_samples <- purrr::list_rbind(samples)
  varies <- purrr::map_lgl(params, \(p) {
    length(unique(stats::na.omit(all_samples[[p]]))) > 1
  })
  if (!any(varies)) {
    cli::cli_abort(
      "No parameter changes during the chains.",
      call = call
    )
  }
  params[varies]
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
