# check_software() reports missing software

    Code
      result <- check_software()
    Message
      x BayesTraits: not found.
      x FabricTools: not found.
      x FabricPostProcessor: not found.
      i Use `fabricBT::install_software()` to install the missing software.
      i Or use `fabricBT::set_software_path()` to give the folders.

# .find_program() gives the path or an error

    Code
      .find_program("CombineFabric")
    Condition
      Error:
      ! Can't find FabricPostProcessor.
      i Run `fabricBT::check_software()` to see the missing software.
      i Use `fabricBT::install_software()` to install it.
      i Or use `fabricBT::set_software_path()` to give its folder.

