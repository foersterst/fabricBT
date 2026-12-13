# Show the convergence results

This method shows the pooled results of
[`check_convergence()`](https://foersterst.github.io/fabricBT/reference/check_convergence.md)
as a table: the ESS, R-hat and the upper confidence limit of R-hat for
each parameter. Values that show a problem are in colour:

- ESS: yellow from 100 to 200, red below 100.

- R-hat and its upper confidence limit: yellow from 1.05 to 1.10, red
  above 1.10.

## Usage

``` r
# S3 method for class 'fabricBT_convergence'
print(x, ...)
```

## Arguments

- x:

  The result of
  [`check_convergence()`](https://foersterst.github.io/fabricBT/reference/check_convergence.md).

- ...:

  Not used.

## Value

`x`, invisibly.
