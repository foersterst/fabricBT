#' Check the convergence of BayesTraits chains
#'
#' @description
#' `check_convergence()` reads the `Log` files of one or more MCMC chains. For
#' each parameter, it calculates the effective sample size (ESS) and the
#' potential scale reduction factor (R-hat) with the coda package. It does
#' this for each chain and for all the chains together (pooled).
#'
#' @param logfile A character vector with the paths of the `Log` files, one
#'   for each chain. For example, the `path` column of the rows of
#'   [fit_fabric()] where `file` is `"Log"`.
#' @param print `TRUE` or `FALSE`. If `TRUE`, the function shows the pooled
#'   results in the console.
#'
#' @details
#' The function uses only the parameters that change during the chains. It
#' does not use `Iteration` and `Tree No`.
#'
#' R-hat comes from [coda::gelman.diag()] with `autoburnin = FALSE`, because
#' BayesTraits does not write the burn-in to the `Log` file. The function
#' calculates R-hat in two ways:
#'
#' * For each chain, it compares the first half and the second half of the
#'   chain (split R-hat).
#' * For the pooled chains, it compares the chains. If there is only one
#'   chain, the pooled R-hat is the split R-hat of that chain.
#'
#' The pooled ESS is the sum of the ESS of the chains. If the chains have
#' different numbers of samples, the pooled results use the first samples of
#' each chain, up to the number of samples of the shortest chain.
#'
#' In the console, the function shows these values in yellow or red:
#'
#' * ESS: yellow from 100 to 200, red below 100.
#' * R-hat and its upper confidence limit: yellow from 1.05 to 1.10, red
#'   above 1.10.
#'
#' @return A list with two tibbles, invisibly:
#'   * `per_chain`: One row for each parameter of each chain, with the columns
#'     `chain`, `parameter`, `ESS`, `rhat` and `upper_rhat`.
#'   * `pooled`: One row for each parameter, with the columns `parameter`,
#'     `ESS`, `rhat` and `upper_rhat`.
#'
#' @seealso [fit_fabric()] to make the `Log` files.
#'
#' @export
#' @examples
#' \dontrun{
#' fit <- fit_fabric(tree, dd,
#'   priors = list(beta = "gamma 4.08 0.0703"),
#'   n_chains = 4, iterations = 1e6, burnin = 1e5, sample = 1000
#' )
#' conv <- check_convergence(fit$path[fit$file == "Log"])
#' conv$per_chain
#' }
check_convergence <- function(logfile, print = TRUE) {
  if (!is.character(logfile) || length(logfile) == 0 || anyNA(logfile)) {
    cli::cli_abort(
      "{.arg logfile} must be a character vector of paths, not {.obj_type_friendly {logfile}}."
    )
  }
  missing <- logfile[!file.exists(logfile)]
  if (length(missing) > 0) {
    cli::cli_abort(c(
      "Can't find {length(missing)} log file{?s}.",
      "x" = "Missing: {.file {utils::head(missing, 5)}}."
    ))
  }
  .check_flag(print)
  n <- length(logfile)
  samples <- vector("list", n)
  cli::cli_progress_bar("Reading log files", total = n)
  for (i in seq_len(n)) {
    samples[[i]] <- .read_log(logfile[[i]])
    cli::cli_progress_update()
  }
  cli::cli_progress_done()
  params <- .varying_params(samples, logfile)
  n_rows <- purrr::map_int(samples, nrow)
  n_keep <- min(n_rows)
  if (any(n_rows != n_keep)) {
    cli::cli_inform(c(
      "i" = "The chains have different numbers of samples. The pooled results use the first {n_keep} samples of each chain."
    ))
  }
  per_chain <- vector("list", n)
  cli::cli_progress_bar("Calculating ESS and R-hat", total = n + 1)
  for (i in seq_len(n)) {
    per_chain[[i]] <- .chain_diagnostics(samples[[i]], params, i)
    cli::cli_progress_update()
  }
  pooled <- .pooled_diagnostics(samples, params, n_keep)
  cli::cli_progress_done()
  result <- structure(
    list(per_chain = purrr::list_rbind(per_chain), pooled = pooled),
    class = "fabricBT_convergence",
    n_samples = n_keep
  )
  if (print) {
    print(result)
  }
  invisible(result)
}

# Internals --------------------------------------------------------------

#' Calculate ESS and split R-hat for one chain
#'
#' @param x A data frame with the samples of one chain.
#' @param params A character vector. The parameters to use.
#' @param chain A whole number. The number of the chain.
#' @return A tibble with the columns `chain`, `parameter`, `ESS`, `rhat` and
#'   `upper_rhat`.
#' @noRd
.chain_diagnostics <- function(x, params, chain) {
  m <- as.matrix(x[, params, drop = FALSE])
  psrf <- .split_rhat(m)
  tibble::tibble(
    chain = chain,
    parameter = params,
    ESS = unname(coda::effectiveSize(coda::mcmc(m))),
    rhat = unname(psrf[, 1]),
    upper_rhat = unname(psrf[, 2])
  )
}

#' Calculate R-hat with coda
#'
#' @param chains A `coda::mcmc.list` with two or more chains.
#' @return The `psrf` matrix of [coda::gelman.diag()]: one row for each
#'   parameter, with the point estimate and the upper confidence limit.
#' @noRd
.gelman <- function(chains) {
  coda::gelman.diag(chains, autoburnin = FALSE, multivariate = FALSE)$psrf
}

#' Calculate ESS and R-hat for the pooled chains
#'
#' @param samples A list of data frames, one for each chain.
#' @param params A character vector. The parameters to use.
#' @param n_keep A whole number. The number of samples to use from each chain.
#' @return A tibble with the columns `parameter`, `ESS`, `rhat` and
#'   `upper_rhat`.
#' @noRd
.pooled_diagnostics <- function(samples, params, n_keep) {
  chains <- coda::mcmc.list(purrr::map(samples, \(x) {
    coda::mcmc(as.matrix(x[seq_len(n_keep), params, drop = FALSE]))
  }))
  if (length(chains) > 1) {
    psrf <- .gelman(chains)
  } else {
    psrf <- .split_rhat(as.matrix(chains[[1]]))
  }
  tibble::tibble(
    parameter = params,
    ESS = unname(coda::effectiveSize(chains)),
    rhat = unname(psrf[, 1]),
    upper_rhat = unname(psrf[, 2])
  )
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

#' Calculate split R-hat for one chain
#'
#' The function compares the first half and the second half of the chain.
#'
#' @param m A numeric matrix with one column for each parameter.
#' @return The `psrf` matrix of [coda::gelman.diag()].
#' @noRd
.split_rhat <- function(m) {
  half <- floor(nrow(m) / 2)
  .gelman(coda::mcmc.list(
    coda::mcmc(m[seq_len(half), , drop = FALSE]),
    coda::mcmc(m[nrow(m) - half + seq_len(half), , drop = FALSE])
  ))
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
