#' Check and fix the data and the tree before you fit a model
#'
#' @description
#' `check_data()` finds problems in the data and the tree that stop
#' BayesTraits or FabricPostProcessor. It fixes these problems:
#'
#' * Species with missing values. The function removes them from the data and
#'   the tree.
#' * Species that are in the data but not in the tree, or in the tree but not
#'   in the data. The function removes them, so that the data and the tree
#'   have the same species.
#' * Clades in which all species have the same trait value. The function keeps
#'   one species of each clade and removes the others.
#'
#' If there are no problems, the function shows a message. If there are
#' problems, it shows them, and it returns the fixed data and tree.
#'
#' @param data A data frame. The first column contains the species names. The
#'   other columns contain the traits. For the Fabric model, use one trait.
#'   Missing values can be `NA`, or the BayesTraits codes `"-"`, `"*"` and
#'   `"?"`.
#' @param tree A rooted, fully bifurcating `ape::phylo` tree with branch
#'   lengths.
#'
#' @details
#' Models with betas or scalars can't use missing data, and BayesTraits can't
#' estimate missing values (`?`) in independent contrast models. BayesTraits
#' asks you to remove these species from the tree.
#'
#' FabricPostProcessor can't calculate the significance of a node if all the
#' species of the node have the same trait value. The function finds the
#' largest clades in which all species have the same value of the first trait.
#' It keeps the first species of each clade in alphabetical order and removes
#' the other species. The branch of the species that stays then starts where
#' the clade started. This is the same procedure as `PruneToUniqueData` from
#' FabricTools.
#'
#' The function does not fix problems in the tree itself, for example a tree
#' that is not rooted or has polytomies. For these problems, it stops with an
#' error.
#'
#' @return A list, invisibly, with these elements:
#'   * `data`: The data, with the same columns. The missing values are `NA`.
#'   * `tree`: The tree.
#'
#'   Use them in [fit_fabric()].
#'
#' @seealso [fit_fabric()] to fit the model.
#'
#' @export
#' @examples
#' checked <- check_data(diplocentrus$data, diplocentrus$tree)
#'
#' # A species with a missing value and a species that is not in the tree
#' dd <- diplocentrus$data
#' dd$log10_carL[1] <- NA
#' dd[nrow(dd) + 1, ] <- list("DIPL_Diplocentrus_new", 0.7)
#' checked <- check_data(dd, diplocentrus$tree)
#' checked$data
check_data <- function(data, tree) {
  tree <- .check_tree(tree)
  data <- .clean_data(data)

  species <- as.character(data[[1]])
  missing <- species[!stats::complete.cases(data[-1])]
  data <- data[!species %in% missing, , drop = FALSE]

  species <- as.character(data[[1]])
  not_in_tree <- setdiff(species, tree$tip.label)
  drop_from_tree <- setdiff(tree$tip.label, species)
  not_in_data <- setdiff(drop_from_tree, missing)
  data <- data[species %in% tree$tip.label, , drop = FALSE]
  if (length(drop_from_tree) > 0) {
    tree <- ape::drop.tip(tree, drop_from_tree)
  }
  if (nrow(data) < 3) {
    cli::cli_abort(c(
      "Only {nrow(data)} species {cli::qty(nrow(data))}{?is/are} in both the data and the tree.",
      "i" = "The model needs 3 or more species."
    ))
  }

  values <- stats::setNames(data[[2]], as.character(data[[1]]))
  pruned <- .prune_identical(tree, values)
  tree <- pruned$tree
  data <- data[!as.character(data[[1]]) %in% pruned$removed, , drop = FALSE]
  rownames(data) <- NULL

  .report_data(
    missing = missing,
    not_in_tree = not_in_tree,
    not_in_data = not_in_data,
    clades = pruned$clades,
    trait = names(data)[[2]],
    n = nrow(data)
  )
  invisible(list(data = data, tree = ape::reorder.phylo(tree, "cladewise")))
}

# Internals --------------------------------------------------------------

#' Keep one species of each clade with identical trait values
#'
#' The function finds the largest clades in which all species have the same
#' trait value. It keeps the first species of each clade in alphabetical order
#' (C locale, as in `PruneToUniqueData` from FabricTools) and removes the
#' others. [ape::drop.tip()] joins the branches, so the branch of the species
#' that stays starts where the clade started.
#'
#' @param tree An `ape::phylo` tree with the same species as `values`.
#' @param values A named numeric vector. The trait value of each species.
#' @param call The environment of the function that the error message shows.
#' @return A list with the elements `tree` (the pruned tree), `removed` (the
#'   names of the removed species) and `clades` (a list with one element for
#'   each pruned clade: `kept`, the species that stays, and `removed`).
#' @noRd
.prune_identical <- function(tree, values, call = rlang::caller_env()) {
  values <- values[tree$tip.label]
  if (length(unique(values)) == 1) {
    cli::cli_abort(
      "All species in {.arg data} have the same trait value.",
      call = call
    )
  }
  n_tips <- length(tree$tip.label)
  clades <- ape::prop.part(tree)
  same <- purrr::map_lgl(clades, \(tips) length(unique(values[tips])) == 1)
  nodes <- n_tips + seq_along(clades)
  parent <- tree$edge[match(nodes, tree$edge[, 2]), 1]
  parent_same <- same[parent - n_tips] %in% TRUE
  top <- which(same & !parent_same)
  if (length(top) == 0) {
    return(list(tree = tree, removed = character(), clades = list()))
  }
  tips <- purrr::map(top, \(i) {
    sort(tree$tip.label[clades[[i]]], method = "radix")
  })
  pruned <- purrr::map(tips, \(x) list(kept = x[[1]], removed = x[-1]))
  removed <- unlist(purrr::map(pruned, "removed"))
  list(
    tree = ape::drop.tip(tree, removed),
    removed = removed,
    clades = pruned
  )
}

#' Show the problems that check_data() found and fixed
#'
#' @param missing,not_in_tree,not_in_data Character vectors of species names.
#' @param clades The `clades` list of `.prune_identical()`.
#' @param trait A string. The name of the trait that `.prune_identical()` used.
#' @param n A whole number. The number of species after the fixes.
#' @return `NULL`, invisibly.
#' @noRd
.report_data <- function(missing, not_in_tree, not_in_data, clades, trait, n) {
  if (length(c(missing, not_in_tree, not_in_data, clades)) == 0) {
    cli::cli_alert_success(
      "No problems found. The data and the tree have the same {n} species."
    )
    return(invisible())
  }
  cli::cli_rule(left = "Problems found and fixed")
  if (length(missing) > 0) {
    cli::cli_alert_warning(
      "{length(missing)} species with missing values. Removed from the data and the tree: {.val {missing}}."
    )
    cli::cli_alert_info(
      "Models with betas or scalars can't use missing data."
    )
  }
  if (length(not_in_tree) > 0) {
    cli::cli_alert_warning(
      "{length(not_in_tree)} species in the data but not in the tree. Removed from the data: {.val {not_in_tree}}."
    )
  }
  if (length(not_in_data) > 0) {
    cli::cli_alert_warning(
      "{length(not_in_data)} species in the tree but not in the data. Removed from the tree: {.val {not_in_data}}."
    )
  }
  if (length(clades) > 0) {
    cli::cli_alert_warning(
      "{length(clades)} clade{?s} in which all species have the same value of {.field {trait}}. Kept one species of each clade:"
    )
    details <- purrr::map_chr(clades, \(x) {
      cli::format_inline(
        "Kept {.val {x$kept}}, removed {.val {x$removed}}."
      )
    })
    cli::cli_bullets(stats::setNames(details, rep(" ", length(details))))
  }
  cli::cli_alert_success(
    "{n} species remain. Use the returned data and tree in {.fn fit_fabric}:"
  )
  cli::cli_code(c(
    "checked <- check_data(data, tree)",
    "fit_fabric(checked$tree, checked$data, ...)"
  ))
  invisible()
}
