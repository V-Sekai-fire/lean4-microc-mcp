/-
The machine that owns a queue and a clock.

A run advances by ticks. Each tick reaps expired work and then claims the next
job that is due, so a queue never holds work past its deadline and never starts
work before its earliest start.
-/
import Microc.Queue

namespace Microc

structure Run where
 queue : Queue := {}
 now : Instant := 0
 running : Option Job := none
 completed : List Job := []
 failed : List Job := []

/-- One tick: reap, then claim the next due job if nothing is running. -/
def tick (run : Run) (now : Instant) : Run :=
 let reaped := run.reap now
 match run.running with
 | some _ => { run with queue := reaped.queue, now := now }
 | none =>
 match reaped.queue.next now with
 | some job =>
 let job := claim job
 { run with queue := reaped.queue.replace job, now := now, running := some job }
 | none => { run with queue := reaped.queue, now := now }

/-- Finish the running job. A failure requeues it while it has attempts left. -/
def finish (run : Run) (succeeded : Bool) : Run :=
 match run.running with
 | none => run
 | some job =>
 let job := if succeeded then complete job else fail job run.now
 { run with
 queue := run.queue.replace job,
 running := none,
 completed := if succeeded then run.completed ++ [job] else run.completed,
 failed := if succeeded then run.failed else run.failed ++ [job] }

def add (run : Run) (id : String) (notBefore expiresAt : Instant)
 (maxAttempts : Nat := 3) : Run :=
 { run with queue := run.queue.enqueue
 { id := id, enqueuedAt := run.now, notBefore := notBefore,
 expiresAt := expiresAt, maxAttempts := maxAttempts } }

/-- Run the queue until nothing is due, moving the clock forward by ` step`
 each tick. This is the whole scheduler: no threads, no timers. -/
partial def drain (run : Run) (step : Instant) (limit : Nat := 1000) : Run :=
 if limit = 0 then run
 else
 let now := run.now + step
 let run := tick run now
 if run.running.isSome then drain (finish run true) step ( limit - 1)
 else if run.queue.jobs.any (due · now) then drain run step ( limit - 1)
 else run

end Microc
