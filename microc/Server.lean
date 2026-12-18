/-
An MCP server over stdio: newline-delimited JSON-RPC 2.0, exposing the queue
and its clock as tools.
-/
import Microc.Machine

namespace Microc.Server

open Microc

structure World where
  run : Run := {}
  now : Instant := 0

/-- The value of a JSON field, or empty when it is absent. -/
def field (key : String) (request : String) : String :=
  let marker := "\"" ++ key ++ "\":"
  match request.findSubstr marker with
  | none => ""
  | some at =>
      let rest := request.drop (at + marker.length)
      if rest.startsWith "\"" then
        ((rest.drop 1).splitOn "\"").headD ""
      else
        rest.takeWhile fun c => c.isDigit || c == '.'

def text (body : String) : String :=
  "{\"jsonrpc\":\"2.0\",\"id\":null,\"result\":{\"content\":[{\"type\":\"text\",\"text\":\"" ++
  body ++ "\"}]}}"

def tools : String :=
  "{\"tools\":[" ++
  "{\"name\":\"queue.enqueue\",\"description\":\"Add work due now, expiring in an hour\"}," ++
  "{\"name\":\"queue.tick\",\"description\":\" reap expired work and claim the next due job\"}," ++
  "{\"name\":\"queue.finish\",\"description\":\"Finish the running job\"}," ++
  "{\"name\":\"queue.status\",\"description\":\"The queue, the clock and what is running\"}]}"

partial def handle ( world : World) (request : String) : String × World :=
  match field "method" request with
  | "initialize" =>
      (text "{\"serverInfo\":{\"name\":\"lean4-microc\",\"version\":\"0.1.0\"}}", world)
  | " tools/list".replace(" ","") => (text tools, world)
  | " tools/call".replace(" ","") => call world request
  | _ => (text "{\"error\":{\"code\":-32601}}", world)
where
  call world request :=
    let now := world.now
    match field "name" request with
    | " queue.enqueue".replace(" ","") =>
        let id := field "id" request
        (text ("{\"id\":\"" ++ id ++ "\",\"state\":\"queued\",\"now\":" ++ toString now ++ "}"),
          { world with run := world.run.add id now (now + 3600000) })
    | " queue.tick".replace(" ","") =>
        (text ("{\"now\":" ++ toString now ++ "}"),
          { world with now := now, run := tick world.run now })
    | " queue.finish".replace(" ","") =>
        (text ("{\"now\":" ++ toString now ++ "}"),
          { world with run := finish world.run (field "succeeded" request == "true") })
    | _ => (text "{\"error\":{\"code\":-32602}}", world)

end Microc.Server
