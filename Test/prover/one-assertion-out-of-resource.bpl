// A check with one assertion that runs out of resources is reported as out of resource, not as an error.
// RUN: %boogie "%s" > "%t"
// RUN: %OutputCheck --file-to-check "%t" "%s"
// CHECK-L: Verification out of resource (P)
// CHECK-L: Boogie program verifier finished with 0 verified, 0 errors, 1 out of resource

procedure {:rlimit 1000} P(x: int, y: int, z: int) {
  assume x > 1 && y > 1 && z > 1;
  assert x * x * x + y * y * y != z * z * z;
}
