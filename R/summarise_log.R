#' Summarise the parameters of BayesTraits chains
#'
#' @description
#' `summarise_log()` reads the `Log` files of one or more MCMC chains. For each
#' parameter, it calculates the mean, the median, the standard deviation and
#' an interval. It does this for each chain and for all the chains together
#' (pooled).
#'
#' @param logfile A character vector with the paths of the `Log` files, one
#'   for each chain. For example, the `path` column of the rows of
#'   [fit_fabric()] where `file` is `"Log"`.
#' @param interval_type The type of interval: `"ci"` for the credible interval
#'   from the quantiles, or `"hpd"` for the highest posterior density interval
#'   from [coda::HPDinterval()].
#' @param prob A number between 0 and 1. The probability of the interval.
#' @param print `TRUE` or `FALSE`. If `TRUE`, the function shows the pooled
#'   results in the console.
#'
#' @details
#' The function uses only the parameters that change during the chains. It
#' does not use `Iteration` and `Tree No`.
#'
#' The credible interval goes from the `(1 - prob) / 2` quantile to the
#' `1 - (1 - prob) / 2` quantile. The highest posterior density interval is
#' the shortest interval that contains the proportion `prob` of the samples.
#'
#' The pooled results use all the samples of all the chains together. Thus,
#' the pooled `sd` includes the variation within the chains and the variation
#' between the chains. The pooled `sd_chains` shows only the variation between
#' the chains. If the chains converged, `sd_chains` is small in relation to
#' `sd`.
#'
#' @return A list with two tibbles, invisibly:
#'   * `per_chain`: One row for each parameter of each chain, with the columns
#'     `chain`, `parameter`, `mean`, `median`, `sd`, `lower` and `upper`. `sd`
#'     is the standard deviation in the chain.
#'   * `pooled`: One row for each parameter, with the columns `parameter`,
#'     `mean`, `median`, `sd`, `sd_chains`, `lower` and `upper`. `sd` is the
#'     standard deviation of the samples of all the chains. `sd_chains` is the
#'     standard deviation of the means of the chains. It is `NA` if there is
#'     only one chain.
#'
#' @seealso [check_convergence()] to check the chains before you use the
#'   summaries.
#'
#' @export
#' @examples
#' \dontrun{
#' fit <- fit_fabric(tree, dd,
#'   priors = list(beta = "gamma 4.08 0.0703"),
#'   n_chains = 4, iterations = 1e6, burnin = 1e5, sample = 1000
#' )
#' summary <- summarise_log(fit$path[fit$file == "Log"], interval_type = "hpd")
#' summary$per_chain
#' }
summarise_log <- function(
  logfile,
  interval_type = c("ci", "hpd"),
  prob = 0.95,
  print = TRUE
) {
  .check_logfile(logfile)
  interval_type <- rlang::arg_match(interval_type)
  if (!is.numeric(prob) || length(prob) != 1 || is.na(prob) || prob <= 0 || prob >= 1) {
    cli::cli_abort("{.arg prob} must be one number between 0 and 1.")
  }
  .check_flag(print)
  samples <- .read_logs(logfile)
  n <- length(samples)
  params <- .varying_params(samples, logfile)
  per_chain <- vector("list", n)
  cli::cli_progress_bar("Summarising chains", total = n + 1)
  for (i in seq_len(n)) {
    stats <- .summary_stats(samples[[i]], params, interval_type, prob)
    per_chain[[i]] <- tibble::add_column(stats, chain = i, .before = 1)
    cli::cli_progress_update()
  }
  combined <- purrr::list_rbind(purrr::map(samples, \(x) x[params]))
  pooled <- .summary_stats(combined, params, interval_type, prob)
  per_chain <- purrr::list_rbind(per_chain)
  sd_chains <- purrr::map_dbl(params, \(p) {
    stats::sd(per_chain$mean[per_chain$parameter == p])
  })
  pooled <- tibble::add_column(pooled, sd_chains = sd_chains, .after = "sd")
  cli::cli_progress_done()
  result <- structure(
    list(per_chain = per_chain, pooled = pooled),
    class = "fabricBT_summary",
    n_chains = n,
    n_samples = nrow(combined),
    interval_type = interval_type,
    prob = prob
  )
  if (print) {
    print(result)
  }
  invisible(result)
}

# Internals --------------------------------------------------------------

#' Calculate the summary statistics of the samples
#'
#' @param x A data frame with the samples.
#' @param params A character vector. The parameters to use.
#' @param interval_type A string: `"ci"` or `"hpd"`.
#' @param prob A number. The probability of the interval.
#' @return A tibble with the columns `parameter`, `mean`, `median`, `sd`,
#'   `lower` and `upper`.
#' @noRd
.summary_stats <- function(x, params, interval_type, prob) {
  m <- as.matrix(x[, params, drop = FALSE])
  if (interval_type == "ci") {
    alpha <- (1 - prob) / 2
    lower <- apply(m, 2, stats::quantile, probs = alpha, names = FALSE)
    upper <- apply(m, 2, stats::quantile, probs = 1 - alpha, names = FALSE)
  } else {
    hpd <- coda::HPDinterval(coda::mcmc(m), prob = prob)
    lower <- hpd[, "lower"]
    upper <- hpd[, "upper"]
  }
  tibble::tibble(
    parameter = params,
    mean = unname(colMeans(m)),
    median = unname(apply(m, 2, stats::median)),
    sd = unname(apply(m, 2, stats::sd)),
    lower = unname(lower),
    upper = unname(upper)
  )
}
