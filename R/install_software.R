#' Install the external software
#'
#' @description
#' `install_software()` downloads the official builds of the software that
#' fabricBT uses, and saves their folders with [set_software_path()]. The
#' function selects the build for your operating system and processor. It
#' supports Windows (x64), Linux (x64) and macOS (Apple silicon and Intel).
#'
#' By default, the function does not install a software package that
#' [check_software()] can find.
#'
#' @param software A character vector. The software packages to install. Use
#'   one or more of `"bayestraits"`, `"fabric_tools"` and `"post_processor"`.
#'   By default, the function installs all three.
#' @param dir A string. The folder for the software. The function makes the
#'   folder if it does not exist. By default, the function uses the user data
#'   folder of fabricBT (see [tools::R_user_dir()]).
#' @param force `TRUE` or `FALSE`. If `TRUE`, the function installs the
#'   software again, also when it can find the software.
#'
#' @details
#' The function downloads these versions:
#'
#' * BayesTraits V5.0.4.
#' * FabricTools V1.0.0.
#' * FabricPostProcessor V1.1.0.
#'
#' The downloads come from the BayesTraits website of the University of
#' Reading. The FabricTools and FabricPostProcessor downloads are large (80 to
#' 215 MB each).
#'
#' Each software package goes into its own folder in `dir`. If that folder
#' exists, the function replaces it.
#'
#' The R options and environment variables that [check_software()] lists have
#' priority over the saved folders.
#'
#' @return A named list with the folders of the installed software packages,
#'   invisibly.
#'
#' @seealso [check_software()] to see the status of the software.
#'
#' @export
#' @examples
#' \dontrun{
#' install_software()
#'
#' # Install BayesTraits again, in a different folder
#' install_software("bayestraits", dir = "~/software", force = TRUE)
#' }
install_software <- function(
  software = c("bayestraits", "fabric_tools", "post_processor"),
  dir = tools::R_user_dir("fabricBT", "data"),
  force = FALSE
) {
  software <- rlang::arg_match(software, multiple = TRUE)
  if (!rlang::is_string(dir) || !nzchar(dir)) {
    cli::cli_abort(
      "{.arg dir} must be a single string, not {.obj_type_friendly {dir}}."
    )
  }
  if (!rlang::is_bool(force)) {
    cli::cli_abort(
      "{.arg force} must be {.code TRUE} or {.code FALSE}, not {.obj_type_friendly {force}}."
    )
  }
  platform <- .detect_platform()
  table <- .software_table()
  if (!force) {
    found <- vapply(
      software,
      \(x) !is.na(.find_software(x)$path),
      logical(1)
    )
    if (any(found)) {
      labels <- table$label[match(software[found], table$software)]
      cli::cli_alert_info(
        "Skipped {.field {labels}}: fabricBT can find {?it/them} already."
      )
      cli::cli_alert_info(
        "Use {.code force = TRUE} to install {cli::qty(length(labels))}{?it/them} again."
      )
    }
    software <- software[!found]
  }
  if (length(software) == 0) {
    return(invisible(list()))
  }
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  paths <- list()
  for (x in software) {
    paths[[x]] <- .install_one(x, platform, dir)
  }
  do.call(set_software_path, paths)
}

# Internals --------------------------------------------------------------

#' Find the platform of the computer
#'
#' @param call The environment of the function that the error message shows.
#' @return A string: `"windows"`, `"linux"`, `"macos_arm"` or
#'   `"macos_intel"`.
#' @noRd
.detect_platform <- function(call = rlang::caller_env()) {
  sysname <- Sys.info()[["sysname"]]
  machine <- Sys.info()[["machine"]]
  platform <- switch(sysname,
    Windows = "windows",
    Linux = if (machine %in% c("x86_64", "amd64")) "linux",
    Darwin = if (machine == "arm64") "macos_arm" else "macos_intel"
  )
  if (is.null(platform)) {
    cli::cli_abort(
      c(
        "There is no official build for this computer ({sysname}, {machine}).",
        "i" = "Install the software manually.",
        "i" = "Then use {.fn fabricBT::set_software_path} to give its folders."
      ),
      call = call
    )
  }
  platform
}

#' Download an archive with a progress bar
#'
#' @param url A string. The URL of the archive.
#' @param path A string. The file for the archive.
#' @param label A string. The name of the software package for messages.
#' @param call The environment of the function that the error message shows.
#' @return `path`, invisibly.
#' @noRd
.download_archive <- function(url, path, label, call = rlang::caller_env()) {
  cli::cli_alert("Downloading {.field {label}} from {.url {url}}.")
  req <- httr2::request(url) |>
    httr2::req_retry(max_tries = 3) |>
    httr2::req_progress()
  tryCatch(
    httr2::req_perform(req, path = path),
    error = function(e) {
      cli::cli_abort(
        c(
          "Can't download {.field {label}}.",
          "i" = "Make sure that you have an internet connection.",
          "i" = "If the URL changed, tell the maintainer of fabricBT."
        ),
        parent = e,
        call = call
      )
    }
  )
  invisible(path)
}

#' Get the download URL of a software package
#'
#' Change the URLs here when a new version of the software comes out.
#'
#' @param software A string. One value of `.software_table()$software`.
#' @param platform A string. The value that `.detect_platform()` gives.
#' @return A string with the URL.
#' @noRd
.download_url <- function(software, platform) {
  bt <- "https://www.evolution.reading.ac.uk/BayesTraitsV5.0.4/Files/"
  pp <- "https://www.evolution.reading.ac.uk/FabricPostProcessorV1.1.0/Files/"
  ft <- "https://www.evolution.reading.ac.uk/FabricToolsV1.0.0/Files/"
  urls <- list(
    bayestraits = c(
      windows = "BayesTraitsV5.0.4-Win64.zip",
      linux = "BayesTraitsV5.0.4-Linux.tar.gz",
      macos_arm = "BayesTraitsV5.0.4-OSX.tar.gz",
      macos_intel = "BayesTraitsV5.0.4-OSX.tar.gz"
    ),
    fabric_tools = c(
      windows = "FabricToolsV1.0.0-Win.zip",
      linux = "FabricToolsV1.0.0-Linux.tar.gz",
      macos_arm = "FabricToolsV1.0.0-OSX-ARM.tar.gz",
      macos_intel = "FabricToolsV1.0.0-OSX-Intel.tar.gz"
    ),
    post_processor = c(
      windows = "FabricPostProcessor-Win64.zip",
      linux = "FabricPostProcessor-Linux.tar.gz",
      macos_arm = "FabricPostProcessor-OSX-ARM.tar.gz",
      macos_intel = "FabricPostProcessor-OSX.tar.gz"
    )
  )
  base <- c(bayestraits = bt, fabric_tools = ft, post_processor = pp)
  paste0(base[[software]], urls[[software]][[platform]])
}

#' Download and unpack one software package
#'
#' @param software A string. One value of `.software_table()$software`.
#' @param platform A string. The value that `.detect_platform()` gives.
#' @param dir A string. The folder for the software.
#' @param call The environment of the function that the error message shows.
#' @return A string. The folder of the installed software package.
#' @noRd
.install_one <- function(software, platform, dir, call = rlang::caller_env()) {
  table <- .software_table()
  label <- table$label[[match(software, table$software)]]
  url <- .download_url(software, platform)
  archive <- file.path(tempdir(), basename(url))
  on.exit(unlink(archive))
  .download_archive(url, archive, label, call = call)
  cli::cli_progress_step("Unpacking {.field {label}}")
  .unpack_archive(archive, software, dir, call = call)
}

#' Unpack an archive and move the software folder into place
#'
#' The archives have different folder names, so the function finds the folder
#' that contains the first program of the software package.
#'
#' @param archive A string. The path of the `.zip` or `.tar.gz` file.
#' @param software A string. One value of `.software_table()$software`.
#' @param dir A string. The folder for the software.
#' @param call The environment of the function that the error message shows.
#' @return A string. The normalized folder of the software package.
#' @noRd
.unpack_archive <- function(archive, software, dir, call = rlang::caller_env()) {
  staging <- tempfile("fabricBT-")
  on.exit(unlink(staging, recursive = TRUE))
  if (endsWith(archive, ".zip")) {
    utils::unzip(archive, exdir = staging)
  } else {
    utils::untar(archive, exdir = staging)
  }
  table <- .software_table()
  programs <- table$programs[[match(software, table$software)]]
  first <- basename(.program_path(staging, programs[[1]]))
  files <- list.files(staging, recursive = TRUE, full.names = TRUE)
  hits <- files[basename(files) == first]
  if (length(hits) == 0) {
    cli::cli_abort(
      "The archive {.file {basename(archive)}} does not contain {.file {first}}.",
      call = call
    )
  }
  source <- dirname(hits[[1]])
  target <- file.path(dir, basename(source))
  unlink(target, recursive = TRUE)
  if (!file.rename(source, target)) {
    file.copy(source, dir, recursive = TRUE)
  }
  if (.Platform$OS.type == "unix") {
    Sys.chmod(.program_path(target, programs), "755")
  }
  normalizePath(target, winslash = "/")
}
