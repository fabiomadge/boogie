// A timed-out /explainHoudini query must not make later checks pass: Q's assertion fails once Houdini removes b1.
// Explaining b1's removal assumes P's other postcondition candidate, b2, to be false, so only that query faces the
// multiplication, which z3 cannot refute within the time limit (2^61 - 1 is prime).
// RUN: rm -rf "%t.dir" && mkdir "%t.dir" && cd "%t.dir" && %parallel-boogie -contractInfer -explainHoudini -timeLimit:1 "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-L: Error: this assertion could not be proved
// CHECK-L: Boogie program verifier finished with 1 verified, 1 error

// Houdini is very interactive and doesn't work with batch mode
// UNSUPPORTED: batch_mode

const {:existential true} b0: bool;
const {:existential true} b1: bool;
const {:existential true} b2: bool;

function {:bvbuiltin "bvmul"} mul(bv64, bv64) returns (bv64);

procedure P(w: int, x: bv32, y: bv32) returns (r: int)
  requires b0 ==> (b2 && w > 0) || (!b2 && mul(0bv32 ++ x, 0bv32 ++ y) == 2305843009213693951bv64);
  ensures b1 ==> r > 0;
  ensures b2 ==> true;
{
  r := w;
}

procedure Q()
{
  var r: int;
  call r := P(0, 0bv32, 0bv32);
  assert r > 0;
}
