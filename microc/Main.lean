import Microc.Server

open Microc.Server

/-- Read one JSON-RPC message per line and write one response per line. -/
def main : IO Unit := do
  let mut world : World := {}
  repeat
    let line ← IO.getLine
    if line.isEmpty then break
    let (response, world) := handle world line.toString
    IO.println response
