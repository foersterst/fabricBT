test_that("check_software() reports missing software", {
  skip_on_os("windows")
  local_software()

  expect_snapshot(result <- check_software())
  expect_equal(result$found, c(FALSE, FALSE))
})

test_that("check_software() finds software in options and env vars", {
  skip_on_os("windows")
  root <- local_software()
  withr::local_options(fabricBT.bayestraits = "bt")
  withr::local_envvar(FABRICBT_POST_PROCESSOR = "pp")

  result <- check_software() |> suppressMessages()
  expect_equal(result$found, c(TRUE, TRUE))
  expect_equal(result$source, c("option", "envvar"))
  expect_equal(result$path, file.path(root, c("bt", "pp")))
  expect_equal(result$version, c("5.0.4", NA))
})

test_that("check_software() finds software in the saved config", {
  skip_on_os("windows")
  local_software()
  set_software_path(bayestraits = "bt", post_processor = "pp") |>
    suppressMessages()

  result <- check_software() |> suppressMessages()
  expect_equal(result$source, c("config", "config"))
})

test_that("check_software() finds BayesTraits on the PATH", {
  skip_on_os("windows")
  root <- local_software()
  withr::local_envvar(PATH = file.path(root, "bt"))

  result <- check_software() |> suppressMessages()
  expect_equal(result$source[[1]], "path")
})

test_that("check_software() skips folders with missing programs", {
  skip_on_os("windows")
  local_software()
  file.remove("pp/CombineFabric")
  withr::local_options(fabricBT.post_processor = "pp")

  result <- check_software() |> suppressMessages()
  expect_equal(result$found[[2]], FALSE)
})

test_that(".find_program() gives the path or an error", {
  skip_on_os("windows")
  root <- local_software()

  expect_snapshot(.find_program("CombineFabric"), error = TRUE)
  withr::local_options(fabricBT.post_processor = "pp")
  expect_equal(
    .find_program("CombineFabric"),
    file.path(root, "pp", "CombineFabric")
  )
})
