# lean4-microc

A small MCP server in Lean 4. Work is a finite state machine over a clock, and
the server exposes it as tools.

 lake build
 echo '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' | lake exe microc

## The model

A job moves through ` queued`, ` running`, ` succeeded`, ` failed` and ` expired`.
Three moments decide it: when it was added, when it may start, and when it stops
being worth running. A job past its deadline is expired whether or not anything
claimed it, and a failure requeues the job only while it has attempts left.

` drain` runs a queue to completion by moving the clock forward, so the whole
scheduler is a fold: no threads, no timers, and a run is reproducible from its
input and its step.

## Development

 nix develop
 lake build && lake test
