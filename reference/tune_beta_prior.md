# Find a prior for the Fabric betas

`tune_beta_prior()` finds a prior for the betas of the Fabric model. It
uses the method of `FabricUniversalPrior.py` from FabricTools:

1.  Fit Brownian motion by maximum likelihood with
    [`geiger::fitContinuous()`](https://rdrr.io/pkg/geiger/man/fitContinuous.html)
    to get the rate, sigma^2.

2.  For each branch, calculate the expected change under Brownian
    motion, `2 * sqrt(3 * sigma^2 * t)`. `t` is the length of the
    branch.

3.  Fit a gamma, a Weibull and a lognormal distribution to these changes
    by maximum likelihood.

The best prior is the distribution with the highest log-likelihood. Give
it to
[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
in `priors = list(beta = ...)`.

## Usage

``` r
tune_beta_prior(tree, data, sigma2 = NULL, cost = 2, print = TRUE)
```

## Arguments

- tree:

  A rooted, fully bifurcating
  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) tree. All
  branch lengths must be more than 0.

- data:

  A data frame. The first column contains the species names. These names
  must be the same as the tip labels of `tree`. The second column
  contains the trait.

- sigma2:

  `NULL`, or a positive number. If `NULL`, the function calculates
  sigma^2 with
  [`geiger::fitContinuous()`](https://rdrr.io/pkg/geiger/man/fitContinuous.html).
  Otherwise, the function uses this value.

- cost:

  A number. The cost, in log units, of one beta at the highest point of
  the prior. The function uses it only to show the threshold of each
  prior. Give the same value to `beta_cost` in
  [`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md).

- print:

  `TRUE` or `FALSE`. If `TRUE`, the function shows the fits and the best
  prior in the console.

## Value

A list, invisibly, with these elements:

- `prior`: The prior string of the best distribution.

- `threshold`: The threshold of the best prior, or `NA`.

- `fits`: A tibble with one row for each distribution and the columns
  `distribution`, `loglik`, `best`, `shape`, `scale`, `meanlog`,
  `sdlog`, `mode`, `prior` and `threshold`.

- `bm`: A tibble with the Brownian motion fit: `sigma2`, `root` and
  `loglik`. `root` and `loglik` are `NA` if you gave `sigma2`.

- `branches`: A tibble with one row for each branch and the columns
  `parent`, `child`, `branch_length` and `beta` (the expected change).

- `densities`: A tibble with the density of each distribution on a grid
  of values, for plots. The columns are `distribution`, `x` and
  `density`.

## Details

The threshold is `-cost - log(max density)`.
[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
calculates it in the same way from `beta_cost`. A gamma or Weibull prior
with a shape below 1 has no highest point, so it has no threshold. You
can't use such a prior with
[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md).
If the best prior has this problem, the function tells you the best
prior that you can use.

The parameters in the prior strings are in the order that BayesTraits
expects: gamma shape and scale; Weibull scale and shape; lognormal mean
and standard deviation of the log values.

## See also

[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
to fit the model with the prior.

## Examples

``` r
if (FALSE) { # \dontrun{
tp <- tune_beta_prior(diplocentrus$tree, diplocentrus$data)
tp$fits

fit <- fit_fabric(
  diplocentrus$tree,
  diplocentrus$data,
  trend = FALSE,
  priors = list(beta = tp$prior),
  iterations = 1e6,
  burnin = 1e5,
  sample = 1000
)
} # }
```
