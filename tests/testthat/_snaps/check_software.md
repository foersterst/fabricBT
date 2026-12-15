# check_software() reports missing software

    Code
      result <- check_software()
    Message
      x BayesTraits: not found.
      x FabricPostProcessor: not found.
      i Use `sewist::install_software()` to install the missing software.
      i Or use `sewist::set_software_path()` to give the folders.

# .find_program() gives the path or an error

    Code
      .find_program("CombineFabric")
    Condition
      Error:
      ! Can't find FabricPostProcessor.
      i Run `sewist::check_software()` to see the missing software.
      i Use `sewist::install_software()` to install it.
      i Or use `sewist::set_software_path()` to give its folder.

