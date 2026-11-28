// /explainHoudini is the only thing that reaches ProverInterface.CheckAssumptions, and had no test. The MaxSat
// line is how HoudiniSession.Explain announces itself, so it is what shows the path was taken.
// RUN: %boogie /contractInfer /explainHoudini /trace "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-L: Verifying (MaxSat) P
// CHECK-L: Number of false assignments = 1
// CHECK-L: Boogie program verifier finished with 1 verified, 0 errors

// Batch mode closes the solver's input for every check, so it cannot ask follow-up questions about one: it never
// reaches Explain, and reports the implementation inconclusive instead.
// UNSUPPORTED: batch_mode

// A candidate that cannot hold, so Houdini refutes it and asks why.
const {:existential true} b: bool;

procedure P(x: int)
  ensures b ==> x > 0;
{
}
