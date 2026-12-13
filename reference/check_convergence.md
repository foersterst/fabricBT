# Check the convergence of BayesTraits chains

`check_convergence()` reads the `Log` files of one or more MCMC chains.
For each parameter, it calculates the effective sample size (ESS) and
the potential scale reduction factor (R-hat) with the coda package. It
does this for each chain and for all the chains together (pooled).

## Usage

``` r
check_convergence(logfile, print = TRUE)
```

## Arguments

- logfile:

  A character vector with the paths of the `Log` files, one for each
  chain. For example, the `path` column of the rows of
  [`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
  where `file` is `"Log"`.

- print:

  `TRUE` or `FALSE`. If `TRUE`, the function shows the pooled results in
  the console.

## Value

A list with two tibbles, invisibly:

- `per_chain`: One row for each parameter of each chain, with the
  columns `chain`, `parameter`, `ESS`, `rhat` and `upper_rhat`.

- `pooled`: One row for each parameter, with the columns `parameter`,
  `ESS`, `rhat` and `upper_rhat`.

## Details

The function uses only the parameters that change during the chains. It
does not use `Iteration` and `Tree No`.

R-hat comes from
[`coda::gelman.diag()`](https://rdrr.io/pkg/coda/man/gelman.diag.html)
with `autoburnin = FALSE`, because BayesTraits does not write the
burn-in to the `Log` file. The function calculates R-hat in two ways:

- For each chain, it compares the first half and the second half of the
  chain (split R-hat).

- For the pooled chains, it compares the chains. If there is only one
  chain, the pooled R-hat is the split R-hat of that chain.

The pooled ESS is the sum of the ESS of the chains. If the chains have
different numbers of samples, the pooled results use the first samples
of each chain, up to the number of samples of the shortest chain.

In the console, the function shows these values in yellow or red:

- ESS: yellow from 100 to 200, red below 100.

- R-hat and its upper confidence limit: yellow from 1.05 to 1.10, red
  above 1.10.

## See also

[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
to make the `Log` files.

## Examples

``` r
if (FALSE) { # \dontrun{
fit <- fit_fabric(tree, dd,
  priors = list(beta = "gamma 4.08 0.0703"),
  n_chains = 4, iterations = 1e6, burnin = 1e5, sample = 1000
)
conv <- check_convergence(fit$path[fit$file == "Log"])
conv$per_chain
} # }
```
