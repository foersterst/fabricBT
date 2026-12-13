# Check the external software

`check_software()` finds the three software packages that fabricBT uses:

- BayesTraits V5 (`BayesTraitsV5`).

- FabricTools (`FabricUniversalPrior`, `GetTerminalBranchLength` and
  `PruneToUniqueData`).

- FabricPostProcessor (`FabricPostProcessor` and `CombineFabric`).

The function shows the status of each software package in the console.

## Usage

``` r
check_software()
```

## Value

A tibble with one row for each software package, invisibly. The tibble
has these columns:

- `software`: The name of the software package.

- `found`: `TRUE` if the function found the software package.

- `path`: The folder of the software package.

- `source`: The place where the function found the folder: `"option"`,
  `"envvar"`, `"config"` or `"path"`.

- `version`: The version of BayesTraits. This value is `NA` for the
  other software packages.

## Details

Each software package is a folder that contains its programs. The
function looks for each folder in these places, in this order:

1.  The R option `fabricBT.bayestraits`, `fabricBT.fabric_tools` or
    `fabricBT.post_processor`.

2.  The environment variable `FABRICBT_BAYESTRAITS`,
    `FABRICBT_FABRIC_TOOLS` or `FABRICBT_POST_PROCESSOR`.

3.  The folders that you saved with
    [`set_software_path()`](https://foersterst.github.io/fabricBT/reference/set_software_path.md).

4.  The system `PATH`.

The function uses the first folder that contains all the programs of the
software package. It does not use a folder if a program is missing.

## See also

[`set_software_path()`](https://foersterst.github.io/fabricBT/reference/set_software_path.md)
to save the folder of a software package.

## Examples

``` r
check_software()
#> ✖ BayesTraits: not found.
#> ✖ FabricTools: not found.
#> ✖ FabricPostProcessor: not found.
#> ℹ Use `fabricBT::install_software()` to install the missing software.
#> ℹ Or use `fabricBT::set_software_path()` to give the folders.
```
