#!/bin/bash
# Answers like z3 until the first check, which it works on for a minute without reading further input.
while read cmd ; do
    case $cmd in
      *get-info*name*   ) echo "(:name \"Z3\")" ;;
      *get-info*rlimit* ) echo "(:rlimit 0)" ;;
      *check-sat*       ) echo $$ > "$SOLVER_PID_FILE"; exec sleep 60 ;;
      *                 ) continue ;;
    esac
done
