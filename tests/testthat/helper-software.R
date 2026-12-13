local_software <- function(env = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = env)
  withr::local_dir(root, .local_envir = env)
  dir.create("empty")
  withr::local_envvar(
    R_USER_CONFIG_DIR = file.path(root, "config"),
    PATH = file.path(root, "empty"),
    FABRICBT_BAYESTRAITS = NA,
    FABRICBT_FABRIC_TOOLS = NA,
    FABRICBT_POST_PROCESSOR = NA,
    .local_envir = env
  )
  withr::local_options(
    fabricBT.bayestraits = NULL,
    fabricBT.fabric_tools = NULL,
    fabricBT.post_processor = NULL,
    .local_envir = env
  )
  fake_programs("bt", "BayesTraitsV5", 'echo "BayesTraits V5.0.4 (Oct 21 2025)"')
  fake_programs(
    "ft",
    c("FabricUniversalPrior", "GetTerminalBranchLength", "PruneToUniqueData")
  )
  fake_programs("pp", c("FabricPostProcessor", "CombineFabric"))
  normalizePath(root)
}

fake_programs <- function(dir, programs, body = "exit 0") {
  dir.create(dir, showWarnings = FALSE)
  for (program in programs) {
    file <- file.path(dir, program)
    writeLines(c("#!/bin/sh", body, "read x"), file)
    Sys.chmod(file, "755")
  }
}
