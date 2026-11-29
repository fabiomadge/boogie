// /explainHoudini blames b2's removal on b1's alone: Q refutes b0 and b1, and without b1, P cannot establish b2.
// RUN: rm -rf "%t" && mkdir "%t" && cd "%t" && %parallel-boogie -contractInfer -explainHoudini "%s"
// RUN: %OutputCheck --file-to-check "%t/explainHoudini.dot" "%s"
// CHECK-L: TimeOut [label = "TimeOut" color=red ];
// CHECK-NEXT-L: b2 -> b1 [ label = "P" color=red ];
// CHECK-NEXT-L: };

// Houdini is very interactive and doesn't work with batch mode
// UNSUPPORTED: batch_mode

const {:existential true} b0: bool;
const {:existential true} b1: bool;
const {:existential true} b2: bool;

procedure P(x: int, y: int)
  requires b0 ==> y > 0;
  requires b1 ==> x > 0;
  ensures b2 ==> x > 0;
{
}

procedure Q()
{
  call P(0, 0);
}
