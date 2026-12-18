/-
A queue of work, as a finite state machine with a clock.

One state, five transitions, and the three moments that make the queue behave:
when a job was added, when it may start, and when it stops being worth running.
A job that passes its deadline is expired whether or not anything claimed it.
-/
namespace Microc

inductive State where
 | queued | running | succeeded | failed | expired
 deriving DecidableEq, BEq, Repr

/-- A moment in milliseconds since the epoch. -/
abbrev Instant := Nat

structure Job where
 id : String
 state : State := .queued
 enqueuedAt : Instant
 notBefore : Instant
 expiresAt : Instant
 attempts : Nat := 0
 maxAttempts : Nat := 3
 deriving Repr

/-- A job is due when it is queued and its earliest start has passed. -/
def due (job : Job) (now : Instant) : Bool :=
 job.state == .queued && job.notBefore <= now

/-- A job is past its deadline and can no longer run. -/
def lapsed (job : Job) (now : Instant) : Bool :=
 (job.state == .queued || job.state == .running) && job.expiresAt <= now

/-- Every transition is total: an impossible one leaves the job alone. -/
def claim (job : Job) : Job :=
 if job.state == .queued then { job with state := .running, attempts := job.attempts + 1 } else job

def complete (job : Job) : Job :=
 if job.state == .running then { job with state := .succeeded } else job

/-- A failure requeues the job while it has attempts left, and fails it
 otherwise. A lapsed job never requeues. -/
def fail (job : Job) (now : Instant) : Job :=
 if job.state != .running then job
 else if job.lapsed now then { job with state := .expired }
 else if job.attempts < job.maxAttempts then { job with state := .queued }
 else { job with state := .failed }

def expire (job : Job) (now : Instant) : Job :=
 if job.lapsed now then { job with state := .expired } else job

structure Queue where
 jobs : List Job := {}

def enqueue (queue : Queue) (job : Job) : Queue :=
 { queue with jobs := queue.jobs ++ [job] }

/-- The next job that is due, or none. -/
def next (queue : Queue) (now : Instant) : Option Job :=
 queue.jobs.find? (due · now)

/-- Every job past its deadline becomes expired, claimed or not. -/
def reap (queue : Queue) (now : Instant) : Queue :=
 { queue with jobs := queue.jobs.map (expire · now) }

def replace (queue : Queue) (job : Job) : Queue :=
 { queue with jobs := queue.jobs.map fun existing =>
 if existing.id == job.id then job else existing }

end Microc
