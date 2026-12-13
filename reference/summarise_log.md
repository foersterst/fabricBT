# Summarise the parameters of BayesTraits chains

`summarise_log()` reads the `Log` files of one or more MCMC chains. For
each parameter, it calculates the mean, the median, the standard
deviation and an interval. It does this for each chain and for all the
chains together (pooled).

## Usage

``` r
summarise_log(
  logfile,
  interval_type = c("ci", "hpd"),
  prob = 0.95,
  print = TRUE
)
```

## Arguments

- logfile:

  A character vector with the paths of the `Log` files, one for each
  chain. For example, the `path` column of the rows of
  [`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
  where `file` is `"Log"`.

- interval_type:

  The type of interval: `"ci"` for the credible interval from the
  quantiles, or `"hpd"` for the highest posterior density interval from
  [`coda::HPDinterval()`](https://rdrr.io/pkg/coda/man/HPDinterval.html).

- prob:

  A number between 0 and 1. The probability of the interval.

- print:

  `TRUE` or `FALSE`. If `TRUE`, the function shows the pooled results in
  the console.

## Value

A list with two tibbles, invisibly:

- `per_chain`: One row for each parameter of each chain, with the
  columns `chain`, `parameter`, `mean`, `median`, `sd`, `lower` and
  `upper`. `sd` is the standard deviation in the chain.

- `pooled`: One row for each parameter, with the columns `parameter`,
  `mean`, `median`, `sd`, `sd_chains`, `lower` and `upper`. `sd` is the
  standard deviation of the samples of all the chains. `sd_chains` is
  the standard deviation of the means of the chains. It is `NA` if there
  is only one chain.

## Details

The function uses only the parameters that change during the chains. It
does not use `Iteration` and `Tree No`.

The credible interval goes from the `(1 - prob) / 2` quantile to the
`1 - (1 - prob) / 2` quantile. The highest posterior density interval is
the shortest interval that contains the proportion `prob` of the
samples.

The pooled results use all the samples of all the chains together. Thus,
the pooled `sd` includes the variation within the chains and the
variation between the chains. The pooled `sd_chains` shows only the
variation between the chains. If the chains converged, `sd_chains` is
small in relation to `sd`.

## See also

[`check_convergence()`](https://foersterst.github.io/fabricBT/reference/check_convergence.md)
to check the chains before you use the summaries.

## Examples

``` r
if (FALSE) { # \dontrun{
fit <- fit_fabric(tree, dd,
  priors = list(beta = "gamma 4.08 0.0703"),
  n_chains = 4, iterations = 1e6, burnin = 1e5, sample = 1000
)
summary <- summarise_log(fit$path[fit$file == "Log"], interval_type = "hpd")
summary$per_chain
} # }
```
