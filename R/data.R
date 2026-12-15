#' Carapace length and phylogeny of *Diplocentrus* scorpions
#'
#' @description
#' The carapace length of 21 species of the scorpion genus *Diplocentrus*, and
#' a time-calibrated phylogeny of these species. Use these data to try the
#' functions of fabricBT, for example [fit_fabric()].
#'
#' @format A list with two elements:
#' \describe{
#'   \item{`data`}{A tibble with 21 rows and 2 columns:
#'     \describe{
#'       \item{`species`}{The species name. The names are the same as the tip
#'         labels of `tree`.}
#'       \item{`log10_carL`}{The base-10 logarithm of the carapace length, in
#'         millimetres. The carapace length is from 2.05 mm to 9.20 mm.}
#'     }
#'   }
#'   \item{`tree`}{An `ape::phylo` tree with 21 tips. The tree is rooted, fully
#'     bifurcating and ultrametric. The branch lengths are in millions of
#'     years. The root is 53.27 million years before the present.}
#' }
#'
#' @source Foerster, S. Í. A. (2026). Biomechanical trade-offs and the
#'   evolutionary dynamics of weapon morphology: Phylogenetic comparative
#'   evidence from scorpion pincers. *Evolution*, qpag097.
#'   https://doi.org/10.1093/evolut/qpag097
#'
#' @examples
#' diplocentrus$data
#' ape::plot.phylo(diplocentrus$tree, cex = 0.6)
"diplocentrus"
