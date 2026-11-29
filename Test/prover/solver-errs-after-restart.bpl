// RUN: %boogie /restartProver /proverOpt:PROVER_PATH=errs-once-closed.sh "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-L: Boogie program verifier finished with 2 verified, 0 errors

// Batch mode closes the solver's input before reading its answers, so the solver errs during P's own check.
// UNSUPPORTED: batch_mode

procedure P() {
  assert true;
}

// Checked by the solver that replaces P's, while P's errs.
procedure Q() {
  assert true;
}
