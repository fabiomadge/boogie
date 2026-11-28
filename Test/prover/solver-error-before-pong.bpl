// Boogie reads on to the pong past an error reply it ignores, so the check goes on.
// RUN: %boogie /proverOpt:PROVER_PATH=errs-before-pong.sh "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-L: Boogie program verifier finished with 1 verified, 0 errors

// Batch mode sends no ping.
// UNSUPPORTED: batch_mode

procedure P(x: int) {
  assert x == x;
}
