#!/usr/bin/env bash
# Runs unit tests, then end-to-end scene-flow tests, headless.
# Exit code is non-zero if either fails.
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT=".godot-bin/godot"
"$GODOT" --headless --path . --import >/dev/null 2>&1
"$GODOT" --headless --path . -s res://tests/run_tests.gd
unit=$?
"$GODOT" --headless --path . -s res://tests/e2e/run_e2e.gd
e2e=$?
[ $unit -eq 0 ] && [ $e2e -eq 0 ]
