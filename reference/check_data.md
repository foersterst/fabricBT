# Check and fix the data and the tree before you fit a model

`check_data()` finds problems in the data and the tree that stop
BayesTraits or FabricPostProcessor. It fixes these problems:

- Species with missing values. The function removes them from the data
  and the tree.

- Species that are in the data but not in the tree, or in the tree but
  not in the data. The function removes them, so that the data and the
  tree have the same species.

- Clades in which all species have the same trait value. The function
  keeps one species of each clade and removes the others.

If there are no problems, the function shows a message. If there are
problems, it shows them, and it returns the fixed data and tree.

## Usage

``` r
check_data(data, tree)
```

## Arguments

- data:

  A data frame. The first column contains the species names. The other
  columns contain the traits. For the Fabric model, use one trait.
  Missing values can be `NA`, or the BayesTraits codes `"-"`, `"*"` and
  `"?"`.

- tree:

  A rooted, fully bifurcating
  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) tree with
  branch lengths.

## Value

A list, invisibly, with these elements:

- `data`: The data, with the same columns. The missing values are `NA`.

- `tree`: The tree.

Use them in
[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md).

## Details

Models with betas or scalars can't use missing data, and BayesTraits
can't estimate missing values (`?`) in independent contrast models.
BayesTraits asks you to remove these species from the tree.

FabricPostProcessor can't calculate the significance of a node if all
the species of the node have the same trait value. The function finds
the largest clades in which all species have the same value of the first
trait. It keeps the first species of each clade in alphabetical order
and removes the other species. The branch of the species that stays then
starts where the clade started. This is the same procedure as
`PruneToUniqueData` from FabricTools.

The function does not fix problems in the tree itself, for example a
tree that is not rooted or has polytomies. For these problems, it stops
with an error.

## See also

[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md)
to fit the model.

## Examples

``` r
checked <- check_data(diplocentrus$data, diplocentrus$tree)
#> ✔ No problems found. The data and the tree have the same 21 species.

# A species with a missing value and a species that is not in the tree
dd <- diplocentrus$data
dd$log10_carL[1] <- NA
dd[nrow(dd) + 1, ] <- list("DIPL_Diplocentrus_new", 0.7)
checked <- check_data(dd, diplocentrus$tree)
#> ── Problems found and fixed ────────────────────────────────────────────────────
#> ! 1 species with missing values. Removed from the data and the tree: "DIPL_Diplocentrus_anophthalmus".
#> ℹ Models with betas or scalars can't use missing data.
#> ! 1 species in the data but not in the tree. Removed from the data: "DIPL_Diplocentrus_new".
#> ✔ 20 species remain. Use the returned data and tree in `fit_fabric()`:
#> checked <- check_data(data, tree)
#> fit_fabric(checked$tree, checked$data, ...)
checked$data
#> # A tibble: 20 × 2
#>    species                         log10_carL
#>    <chr>                                <dbl>
#>  1 DIPL_Diplocentrus_bereai             0.587
#>  2 DIPL_Diplocentrus_colwelli           0.663
#>  3 DIPL_Diplocentrus_coylei             0.857
#>  4 DIPL_Diplocentrus_cozumel            0.834
#>  5 DIPL_Diplocentrus_formosus           0.895
#>  6 DIPL_Diplocentrus_hoffmanni          0.841
#>  7 DIPL_Diplocentrus_jaca               0.964
#>  8 DIPL_Diplocentrus_keyserlingii       0.719
#>  9 DIPL_Diplocentrus_kraepelini         0.796
#> 10 DIPL_Diplocentrus_lindo              0.734
#> 11 DIPL_Diplocentrus_melici             0.885
#> 12 DIPL_Diplocentrus_mexicanus          0.934
#> 13 DIPL_Diplocentrus_mitlae             0.803
#> 14 DIPL_Diplocentrus_motagua            0.650
#> 15 DIPL_Diplocentrus_rectimanus         0.830
#> 16 DIPL_Diplocentrus_reddelli           0.580
#> 17 DIPL_Diplocentrus_sagittipalpus      0.806
#> 18 DIPL_Diplocentrus_sissomi            0.809
#> 19 DIPL_Diplocentrus_tehuacanus         0.793
#> 20 DIPL_Diplocentrus_tehuano            0.845
```
