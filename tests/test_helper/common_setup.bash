#!/bin/bash

_common_setup() {
  # Get the directory of the project root
  PROJECT_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." >/dev/null 2>&1 && pwd)"
  SCRIPTS_DIR="${PROJECT_ROOT}/scripts"
  TEST_HELPER_DIR="${PROJECT_ROOT}/tests/test_helper"

  load "${TEST_HELPER_DIR}/bats-support/load"
  load "${TEST_HELPER_DIR}/bats-assert/load"
}
