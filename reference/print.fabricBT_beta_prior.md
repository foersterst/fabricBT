# Show the fits of the beta prior

This method shows the result of
[`tune_beta_prior()`](https://foersterst.github.io/fabricBT/reference/tune_beta_prior.md)
as a table: the log-likelihood, the mode, the threshold and the prior
string of each distribution. The best distribution is in green. Below
the table, the method shows the code for the prior in
[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md).

## Usage

``` r
# S3 method for class 'fabricBT_beta_prior'
print(x, ...)
```

## Arguments

- x:

  The result of
  [`tune_beta_prior()`](https://foersterst.github.io/fabricBT/reference/tune_beta_prior.md).

- ...:

  Not used.

## Value

`x`, invisibly.
