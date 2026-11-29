// RUN: %S/signal-when-busy.sh INT %t.pid %boogie /proverOpt:PROVER_PATH=busy-solver.sh "%s"

procedure P(x: int) {
  assert x > 0;
}
