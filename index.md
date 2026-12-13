# fabricBT

fabricBT runs the Fabric model of
[BayesTraits](http://www.evolution.reading.ac.uk/BayesTraits.md) from R.
It prepares the input files, runs the MCMC chains in parallel, checks
their convergence and summarises the results.

## Installation

Install fabricBT from GitHub with pak:

``` r

# install.packages("pak")
pak::pak("foersterst/fabricBT")
```

fabricBT uses three external programs: BayesTraits V5, FabricTools and
FabricPostProcessor. Install them one time with:

``` r

library(fabricBT)

check_software()    # shows which programs fabricBT can find
install_software()  # downloads the missing programs
```

If the programs are already on your computer, give their folders with
[`set_software_path()`](https://foersterst.github.io/fabricBT/reference/set_software_path.md).

## Example

Fit the Fabric model to the carapace length of 21 *Diplocentrus*
scorpion species:

``` r

fit <- fit_fabric(
  tree = diplocentrus$tree,
  data = diplocentrus$data,
  trend = FALSE,
  priors = list(beta = "gamma 4.08 0.0703"),
  n_chains = 4,
  iterations = 1e6,
  burnin = 1e5,
  sample = 1000,
  stones = c(100, 1000),
  dir = "fabric"
)

check_convergence(fit$path[fit$file == "Log"])
summarise_log(fit$path[fit$file == "Log"], interval_type = "hpd")
summarise_stones(fit$path[fit$file == "Stones"])
```

[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
also fits the other models of the Fabric family. Set `betas`, `scalars`
and `trend` to select a model.
