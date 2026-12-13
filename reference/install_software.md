# Install the external software

`install_software()` downloads the official builds of the software that
fabricBT uses, and saves their folders with
[`set_software_path()`](https://foersterst.github.io/fabricBT/reference/set_software_path.md).
The function selects the build for your operating system and processor.
It supports Windows (x64), Linux (x64) and macOS (Apple silicon and
Intel).

By default, the function does not install a software package that
[`check_software()`](https://foersterst.github.io/fabricBT/reference/check_software.md)
can find.

## Usage

``` r
install_software(
  software = c("bayestraits", "fabric_tools", "post_processor"),
  dir = tools::R_user_dir("fabricBT", "data"),
  force = FALSE
)
```

## Arguments

- software:

  A character vector. The software packages to install. Use one or more
  of `"bayestraits"`, `"fabric_tools"` and `"post_processor"`. By
  default, the function installs all three.

- dir:

  A string. The folder for the software. The function makes the folder
  if it does not exist. By default, the function uses the user data
  folder of fabricBT (see
  [`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html)).

- force:

  `TRUE` or `FALSE`. If `TRUE`, the function installs the software
  again, also when it can find the software.

## Value

A named list with the folders of the installed software packages,
invisibly.

## Details

The function downloads these versions:

- BayesTraits V5.0.4.

- FabricTools V1.0.0.

- FabricPostProcessor V1.1.0.

The downloads come from the BayesTraits website of the University of
Reading. The FabricTools and FabricPostProcessor downloads are large (80
to 215 MB each).

Each software package goes into its own folder in `dir`. If that folder
exists, the function replaces it.

The R options and environment variables that
[`check_software()`](https://foersterst.github.io/fabricBT/reference/check_software.md)
lists have priority over the saved folders.

## See also

[`check_software()`](https://foersterst.github.io/fabricBT/reference/check_software.md)
to see the status of the software.

## Examples

``` r
if (FALSE) { # \dontrun{
install_software()

# Install BayesTraits again, in a different folder
install_software("bayestraits", dir = "~/software", force = TRUE)
} # }
```
