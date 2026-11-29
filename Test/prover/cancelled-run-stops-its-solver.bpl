// RUN: %S/signal-when-busy.sh - %t.pid %boogie -processTimeLimit:5 /proverOpt:PROVER_PATH=busy-solver.sh "%s"

// Batch mode does not cancel a check that waits for the solver.
// UNSUPPORTED: batch_mode

procedure P(x: int) {
  assert x > 0;
}
