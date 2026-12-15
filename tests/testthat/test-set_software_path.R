test_that("set_software_path() saves and updates the folders", {
  skip_on_os("windows")
  root <- local_software()

  set_software_path(bayestraits = "bt", fabric_tools = "ft") |>
    suppressMessages()
  set_software_path(fabric_tools = "pp/../ft", post_processor = "pp") |>
    suppressMessages()

  expect_equal(
    .read_config(),
    list(
      bayestraits = file.path(root, "bt"),
      fabric_tools = file.path(root, "ft"),
      post_processor = file.path(root, "pp")
    )
  )
})

test_that("set_software_path() accepts the path of a program", {
  skip_on_os("windows")
  root <- local_software()

  paths <- set_software_path(bayestraits = "bt/BayesTraitsV5") |>
    suppressMessages()
  expect_equal(paths, list(bayestraits = file.path(root, "bt")))
})

test_that("set_software_path() gives clear errors", {
  skip_on_os("windows")
  local_software()

  expect_snapshot(set_software_path(), error = TRUE)
  expect_snapshot(set_software_path(bayestraits = 1), error = TRUE)
  expect_snapshot(set_software_path(bayestraits = "nothing"), error = TRUE)
  expect_snapshot(set_software_path(fabric_tools = "pp"), error = TRUE)
})
