#!/usr/bin/env bats

setup() {
  load 'test_helper/common_setup'
  _common_setup
  source "${SCRIPTS_DIR}/dtb_selector.sh"
}

# ==========================================================================
# get_dtb_filename tests
# ==========================================================================

@test "get_dtb_filename: returns correct DTB for b860h" {
  run get_dtb_filename "b860h"
  assert_success
  assert_output "meson-gxl-s905x-b860h.dtb"
}

@test "get_dtb_filename: returns correct DTB for hg680p" {
  run get_dtb_filename "hg680p"
  assert_success
  assert_output "meson-gxl-s905x-p212.dtb"
}

@test "get_dtb_filename: returns empty and fails for unknown device" {
  run get_dtb_filename "unknown_device"
  assert_failure
  assert_output ""
}

@test "get_dtb_filename: returns empty and fails for empty input" {
  run get_dtb_filename ""
  assert_failure
  assert_output ""
}

@test "get_dtb_filename: is case-sensitive (B860H fails)" {
  run get_dtb_filename "B860H"
  assert_failure
  assert_output ""
}

# ==========================================================================
# validate_device_type tests
# ==========================================================================

@test "validate_device_type: accepts b860h" {
  run validate_device_type "b860h"
  assert_success
}

@test "validate_device_type: accepts hg680p" {
  run validate_device_type "hg680p"
  assert_success
}

@test "validate_device_type: rejects unknown device type" {
  run validate_device_type "unknown"
  assert_failure
}

@test "validate_device_type: rejects empty string" {
  run validate_device_type ""
  assert_failure
}

@test "validate_device_type: rejects similar but incorrect names" {
  run validate_device_type "b860"
  assert_failure
}

# ==========================================================================
# get_release_tag_prefix tests
# ==========================================================================

@test "get_release_tag_prefix: returns b860h for b860h device" {
  run get_release_tag_prefix "b860h"
  assert_success
  assert_output "b860h"
}

@test "get_release_tag_prefix: returns hg680p for hg680p device" {
  run get_release_tag_prefix "hg680p"
  assert_success
  assert_output "hg680p"
}

@test "get_release_tag_prefix: fails for invalid device" {
  run get_release_tag_prefix "invalid"
  assert_failure
  assert_output ""
}

# ==========================================================================
# get_release_name tests
# ==========================================================================

@test "get_release_name: returns correct name for b860h" {
  run get_release_name "b860h"
  assert_success
  assert_output "B860H Firmware Release"
}

@test "get_release_name: returns correct name for hg680p" {
  run get_release_name "hg680p"
  assert_success
  assert_output "HG680P Firmware Release"
}

@test "get_release_name: fails for unknown device" {
  run get_release_name "other"
  assert_failure
  assert_output ""
}
