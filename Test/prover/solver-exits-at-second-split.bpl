// An error that one split found is reported even though the solver exits at another, and -xml records that split.
// RUN: %boogie /vcsSplitOnEveryAssert /proverOpt:PROVER_PATH=exits-at-second-split.sh -xml:"%t.xml" "%s" | %OutputCheck "%s"
// RUN: grep 'outcome="invalid"' "%t.xml"
// CHECK-L: solver-exits-at-second-split.bpl(8,3): Error: this assertion could not be proved
// CHECK-L: Boogie program verifier finished with 0 verified, 1 error, 1 solver exceptions

procedure P(x: int) {
  assert x > 0;
  assert x == x;
}
