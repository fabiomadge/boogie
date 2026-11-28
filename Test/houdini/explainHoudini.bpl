// /explainHoudini blames b2's removal on b1's: Q refutes b1, and without b1, P cannot establish b2.
// RUN: rm -rf "%t" && mkdir "%t" && cd "%t" && %boogie /contractInfer /explainHoudini "%s"
// RUN: %OutputCheck --file-to-check "%t/explainHoudini.dot" "%s"
// CHECK-L: b2 -> b1 [ label = "P" color=red ];

// Houdini is very interactive and doesn't work with batch mode
// UNSUPPORTED: batch_mode

const {:existential true} b1: bool;
const {:existential true} b2: bool;

procedure P(x: int)
  requires b1 ==> x > 0;
  ensures b2 ==> x > 0;
{
}

procedure Q()
{
  call P(0);
}
