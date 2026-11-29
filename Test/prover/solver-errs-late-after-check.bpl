// RUN: %boogie /proverOpt:PROVER_PATH=errs-late-after-check.sh "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-NOT-L: Prover error
// CHECK-L: Boogie program verifier finished with 2 verified, 0 errors
// UNSUPPORTED: batch_mode

// The error that P's solver sends after Boogie gave up on it is not reported.
procedure P() {
  assert true;
}

// Keeps Boogie running while that error arrives.
procedure Q() {
  assert true;
}
