#!/bin/bash
#==========================================================================
# Test Runner Script
# Runs all BATS unit tests and reports results
#==========================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BATS="${SCRIPT_DIR}/bats/bin/bats"

if [ ! -x "$BATS" ]; then
  echo "ERROR: BATS not found at ${BATS}"
  echo "Please ensure bats-core is installed in tests/bats/"
  exit 1
fi

echo "Running all unit tests..."
echo "=========================================="

"$BATS" "${SCRIPT_DIR}"/*.bats

exit $?
