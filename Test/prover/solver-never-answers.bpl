// A solver that reads its input but never answers used to hang the run in either mode: /timeLimit is sent to the
// solver, which asks one that is answering to give up, and this one is not. Boogie's own deadline ends the check.
// RUN: %boogie /timeLimit:2 /proverOpt:PROVER_PATH=reads-then-never-answers.sh "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-L: Error: this assertion could not be proved
// CHECK-L: Boogie program verifier finished with 0 verified, 1 error

procedure P(x: int) {
  assert x == x;
}
