// RUN: %S/signal-when-busy.sh - %t.pid %boogie /proverOpt:PROVER_PATH=lingering-solver.sh "%s"
// The second run is interrupted once the solver's input closes.
// RUN: %S/signal-when-busy.sh INT %t.pid %boogie /proverOpt:PROVER_PATH=lingering-solver.sh "%s"

procedure P(x: int) {
  assert x > 0;
}
