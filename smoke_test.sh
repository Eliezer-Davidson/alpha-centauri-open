#!/usr/bin/env bash
# Smoke test: build ONE part and run every gate it has.
#
# The foot is the right part for this -- it is two solids in two materials with
# a snap fit, a swept ground-clearance study across 8 azimuths, and a retention
# interference check, so if the gate machinery works at all it works here.
# It takes about a minute on a laptop. Expect the last line to read
# "ALL GATES GREEN".
# It also redraws three pictures in docs/evidence/ (see BUILD.md).
#
# Two lines in a PASSING run read FAIL, and that is expected: partcheck's
# watertight probe cannot pass a sphere (the pole fan leaves zero-length edges),
# so both foot solids print "FAIL watertight". foot.py proves closure
# independently -- assert_closed(), line 537, reported at line 748 as
# "closure: ... verified independently (... the known sphere artifact)" -- and
# that is why the run still ends GREEN and exits 0.
set -euo pipefail
cd "$(dirname "$0")"

# CADPY if you set it, else the venv from the README's Quick start.
if [ -z "${CADPY:-}" ]; then
  CADPY=edu/.cadenv/bin/python                                  # Linux, macOS
  [ -x "$CADPY" ] || CADPY=edu/.cadenv/Scripts/python.exe       # Windows (Git Bash)
fi
if ! command -v "$CADPY" >/dev/null; then
  echo "No CAD interpreter found. With Python 3.12, from the repository root:" >&2
  echo "  Linux:    python3.12 -m venv edu/.cadenv && edu/.cadenv/bin/pip install -r requirements-cad.txt" >&2
  echo "  Windows:  py -3.12 -m venv edu/.cadenv && edu/.cadenv/Scripts/pip install -r requirements-cad.txt" >&2
  echo "Or set CADPY=/path/to/python." >&2
  exit 1
fi

export PYTHONUTF8=1     # so Windows prints the same characters as Linux
echo "== cad/alpha_centauri/foot.py =="
"$CADPY" cad/alpha_centauri/foot.py
