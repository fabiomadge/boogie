// Houdini creates and drives its own prover, so a deadline the Checker owned would not reach it. The prover
// applies its own, which is why this run ends rather than waiting for an answer that never comes.
// RUN: %boogie /contractInfer /timeLimit:2 /proverOpt:PROVER_PATH=silent-solver.sh "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-L: Boogie program verifier finished with 0 verified, 0 errors, 1 time out

// Batch mode closes the solver's input, so it reaches the end of its output rather than waiting for an answer.
// UNSUPPORTED: batch_mode

const {:existential true} b: bool;

procedure P(x: int)
  ensures b ==> x == x;
{
}
