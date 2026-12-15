# fabricBT

fabricBT runs the Fabric model of
[BayesTraits](http://www.evolution.reading.ac.uk/BayesTraits.md) from R.
It checks the data, helps you choose priors, prepares the input files,
runs the MCMC chains in parallel, checks their convergence and
summarises the results.

## Installation

Install fabricBT from GitHub with pak:

``` r

# install.packages("pak")
pak::pak("foersterst/fabricBT")
```

fabricBT uses two external programs: BayesTraits V5 and
FabricPostProcessor. Install them one time with:

``` r

library(fabricBT)

check_software() # shows which programs fabricBT can find
install_software() # downloads the missing programs
```

If the programs are already on your computer, give their folders with
[`set_software_path()`](https://foersterst.github.io/fabricBT/reference/set_software_path.md).

## Example

Fit the Fabric model to the carapace length of 21 *Diplocentrus*
scorpion species:

``` r

data("diplocentrus")

# check and fix the data and the tree
checked <- check_data(diplocentrus$data, diplocentrus$tree)

# find priors for the betas and the global trend
pr <- tune_priors(checked$tree, checked$data)

# Fabric model with no global trend
fit <- fit_fabric(
  tree = checked$tree,
  data = checked$data,
  betas = TRUE, 
  scalars = TRUE,
  trend = FALSE,
  priors = list(beta = pr$priors$beta),
  n_chains = 4,
  iterations = 1e6,
  burnin = 1e5,
  sample = 1000,
  stones = c(100, 1000),
  dir = "fabric",
  lock_model = TRUE, 
  beta_cost = 2, 
  prefix = "myFabric"
)

# check convergence
check_convergence(fit$path[fit$file == "Log"])

# summarise log files
summarise_log(fit$path[fit$file == "Log"], interval_type = "hpd")

# summarise stones
summarise_stones(fit$path[fit$file == "Stones"])
```

[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
also fits the other models of the Fabric family by enabling/disabling
arguments `betas`, `scalars` and `trend`. For a model with a trend, use
both priors: `priors = pr$priors`.

| Model                  | `betas` | `scalars` | `trend` |
|------------------------|---------|-----------|---------|
| BM                     | FALSE   | FALSE     | FALSE   |
| Betas only             | TRUE    | FALSE     | FALSE   |
| Scalars only           | FALSE   | TRUE      | FALSE   |
| Fabric                 | TRUE    | TRUE      | FALSE   |
| Fabric + Global trend  | TRUE    | TRUE      | TRUE    |
| Scalars + Global trend | FALSE   | TRUE      | TRUE    |

See Table 1 in Pagel et
al. ([2022](https://www.nature.com/articles/s41467-022-28595-z)) for an
example.

Visit the [package website](https://foersterst.github.io/fabricBT/), or
my [personal website](https://foersterst.github.io) for more.
