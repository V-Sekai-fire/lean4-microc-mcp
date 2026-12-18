import Lake
open Lake DSL

package microc where
 leanOptions := #[⟨`autoImplicit, false⟩]

@[default_target]
lean_lib Microc where
 roots := #[`Microc.Queue, `Microc.Machine, `Microc.Server]

lean_exe microc where
 root := `Main

@[default_target]
lean_lib Test where
 srcDir := "test"
 roots := #[`Test.Queue]
