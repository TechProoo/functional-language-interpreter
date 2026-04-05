import Lake
open Lake DSL

package «minifunc»

lean_lib «MiniFunc»

@[default_target]
lean_exe «minifunc» where
  root := `Main
