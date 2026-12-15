# set_software_path() gives clear errors

    Code
      set_software_path()
    Condition
      Error in `set_software_path()`:
      ! You must give the folder of one or more software packages.
      i Use `bayestraits` or `post_processor`.

---

    Code
      set_software_path(bayestraits = 1)
    Condition
      Error in `set_software_path()`:
      ! `bayestraits` must be a single string, not a number.

---

    Code
      set_software_path(bayestraits = "nothing")
    Condition
      Error in `set_software_path()`:
      ! `bayestraits` must be a folder that exists.
      x Can't find 'nothing'.

---

    Code
      set_software_path(post_processor = "bt")
    Condition
      Error in `set_software_path()`:
      ! `post_processor` must be a folder that contains FabricPostProcessor.
      x 'bt' does not contain 'FabricPostProcessor' and 'CombineFabric'.

