// RUN: %boogie /proverOpt:PROVER_PATH=ignores-ping-after-check.sh "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-L: Boogie program verifier finished with 2 verified, 0 errors

// Batch mode sends no ping after a check.
// UNSUPPORTED: batch_mode

procedure P() {
  assert true;
}

// Checked by a fresh solver once Boogie gives up on the one that ignores the ping after P.
procedure Q() {
  assert true;
}
