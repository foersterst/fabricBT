# Save the folders of the external software

`set_software_path()` saves the folder of one or more software packages
that fabricBT uses. Use it when the software is already on your
computer. fabricBT keeps the folders in a configuration file, so you do
this step one time only.

Each folder must contain all the programs of its software package. You
can also give the path of one program. Then the function uses the folder
of that program.

## Usage

``` r
set_software_path(
  bayestraits = NULL,
  fabric_tools = NULL,
  post_processor = NULL
)
```

## Arguments

- bayestraits:

  A string. The folder that contains `BayesTraitsV5`.

- fabric_tools:

  A string. The folder that contains `FabricUniversalPrior`,
  `GetTerminalBranchLength` and `PruneToUniqueData`.

- post_processor:

  A string. The folder that contains `FabricPostProcessor` and
  `CombineFabric`.

## Value

A named list with the normalized folders that the function saved,
invisibly.

## Details

Give only the folders that you want to change. The function keeps the
saved folders of the other software packages.

The configuration file is in
[`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html)
(`which = "config"`). The R options and environment variables that
[`check_software()`](https://foersterst.github.io/fabricBT/reference/check_software.md)
lists have priority over the saved folders.

## See also

[`check_software()`](https://foersterst.github.io/fabricBT/reference/check_software.md)
to see the status of the software.

## Examples

``` r
if (FALSE) { # \dontrun{
set_software_path(
  bayestraits = "~/software/BayesTraitsV5.0.4-macOS-universal",
  fabric_tools = "~/software/FabricToolsV1.0.0-OSX-ARM",
  post_processor = "~/software/FabricPostProcessorV1.1-OSX-ARM"
)
} # }
```
