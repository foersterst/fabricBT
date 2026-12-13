# Carapace length and phylogeny of *Diplocentrus* scorpions

The carapace length of 21 species of the scorpion genus *Diplocentrus*,
and a time-calibrated phylogeny of these species. Use these data to try
the functions of fabricBT, for example
[`fit_fabric()`](https://foersterst.github.io/fabricBT/reference/fit_fabric.md).

## Usage

``` r
diplocentrus
```

## Format

A list with two elements:

- `data`:

  A tibble with 21 rows and 2 columns:

  `species`

  :   The species name. The names are the same as the tip labels of
      `tree`.

  `log10_carL`

  :   The base-10 logarithm of the carapace length, in millimetres. The
      carapace length is from 2.05 mm to 9.20 mm.

- `tree`:

  An [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) tree
  with 21 tips. The tree is rooted, fully bifurcating and ultrametric.
  The branch lengths are in millions of years. The root is 53.27 million
  years before the present.

## Source

Foerster, S. Í. A. (2026). Biomechanical trade-offs and the evolutionary
dynamics of weapon morphology: Phylogenetic comparative evidence from
scorpion pincers. *Evolution*, qpag097.
https://doi.org/10.1093/evolut/qpag097

## Examples

``` r
diplocentrus$data
#> # A tibble: 21 × 2
#>    species                        log10_carL
#>    <chr>                               <dbl>
#>  1 DIPL_Diplocentrus_anophthalmus      0.312
#>  2 DIPL_Diplocentrus_bereai            0.587
#>  3 DIPL_Diplocentrus_colwelli          0.663
#>  4 DIPL_Diplocentrus_coylei            0.857
#>  5 DIPL_Diplocentrus_cozumel           0.834
#>  6 DIPL_Diplocentrus_formosus          0.895
#>  7 DIPL_Diplocentrus_hoffmanni         0.841
#>  8 DIPL_Diplocentrus_jaca              0.964
#>  9 DIPL_Diplocentrus_keyserlingii      0.719
#> 10 DIPL_Diplocentrus_kraepelini        0.796
#> # ℹ 11 more rows
ape::plot.phylo(diplocentrus$tree, cex = 0.6)
```
