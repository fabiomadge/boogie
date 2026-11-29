#!/bin/bash
# Answers like mocksolver.sh, and errs on standard error once Boogie closes its input.
"$(dirname "$0")/mocksolver.sh"
echo "late" >&2
