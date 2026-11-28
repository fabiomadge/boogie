#!/bin/bash
# Reads all of Boogie's input, then stays alive saying nothing, so Boogie meets neither a failed write nor the
# end of its output. Dies with Boogie so no copy is left behind.
cat > /dev/null
while kill -0 "$PPID" 2>/dev/null; do sleep 0.1; done
