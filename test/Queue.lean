import Microc

open Microc

namespace Test.Queue

/-- A job is not due before its start, and it expires past its deadline. -/
def notDueBeforeStart : Bool :=
  let job := { id := "a", enqueuedAt := 0, notBefore := 100, expiresAt := 200 }
  not (due job 50) && due job 100

def expiresWhenLapsed : Bool :=
  let job := { id := "a", enqueuedAt := 0, notBefore := 0, expiresAt := 100 }
  lapsed job 100 && (expire job 100).state == .expired

def failureRequeuesWhileAttemptsRemain : Bool :=
  let job := { id := "a", enqueuedAt := 0, notBefore := 0, expiresAt := 1000, attempts := 1 }
  (fail (claim job) 500).state == .queued

def drainCompletesAQueue : Bool :=
  let run := ({} : run).add "a" 0 1000
  let run := drain run 100
  run.completed.length == 1 && run.running.isNone

#eval notDueBeforeStart && expiresWhenLapsed && failureRequeuesWhileAttemptsRemain && drainCompletesAQueue
