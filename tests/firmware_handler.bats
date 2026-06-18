#!/usr/bin/env bats

setup() {
  load 'test_helper/common_setup'
  _common_setup
  source "${SCRIPTS_DIR}/firmware_handler.sh"
}

# ==========================================================================
# validate_file_type tests
# ==========================================================================

@test "validate_file_type: accepts img.gz" {
  run validate_file_type "img.gz"
  assert_success
}

@test "validate_file_type: accepts img.xz" {
  run validate_file_type "img.xz"
  assert_success
}

@test "validate_file_type: rejects img.bz2" {
  run validate_file_type "img.bz2"
  assert_failure
}

@test "validate_file_type: rejects empty string" {
  run validate_file_type ""
  assert_failure
}

@test "validate_file_type: rejects plain img" {
  run validate_file_type "img"
  assert_failure
}

@test "validate_file_type: rejects tar.gz" {
  run validate_file_type "tar.gz"
  assert_failure
}

# ==========================================================================
# get_decompress_command tests
# ==========================================================================

@test "get_decompress_command: returns gunzip for img.gz" {
  run get_decompress_command "img.gz" "FW-MOD-SDCARD"
  assert_success
  assert_output "gunzip FW-MOD-SDCARD.img.gz"
}

@test "get_decompress_command: returns unxz for img.xz" {
  run get_decompress_command "img.xz" "FW-MOD-SDCARD"
  assert_success
  assert_output "unxz FW-MOD-SDCARD.img.xz"
}

@test "get_decompress_command: fails for invalid type" {
  run get_decompress_command "img.bz2" "FW-MOD-SDCARD"
  assert_failure
  assert_output ""
}

@test "get_decompress_command: fails for empty type" {
  run get_decompress_command "" "FW-MOD-SDCARD"
  assert_failure
  assert_output ""
}

@test "get_decompress_command: fails for empty filename" {
  run get_decompress_command "img.gz" ""
  assert_failure
  assert_output ""
}

@test "get_decompress_command: handles filename with dashes" {
  run get_decompress_command "img.xz" "my-custom-firmware-v2"
  assert_success
  assert_output "unxz my-custom-firmware-v2.img.xz"
}

# ==========================================================================
# get_compress_command tests
# ==========================================================================

@test "get_compress_command: returns gzip for img.gz" {
  run get_compress_command "img.gz" "FW-MOD-SDCARD"
  assert_success
  assert_output "gzip FW-MOD-SDCARD.img"
}

@test "get_compress_command: returns xz for img.xz" {
  run get_compress_command "img.xz" "FW-MOD-SDCARD"
  assert_success
  assert_output "xz FW-MOD-SDCARD.img"
}

@test "get_compress_command: fails for invalid type" {
  run get_compress_command "img.zip" "FW-MOD-SDCARD"
  assert_failure
  assert_output ""
}

@test "get_compress_command: fails for empty type" {
  run get_compress_command "" "FW-MOD-SDCARD"
  assert_failure
  assert_output ""
}

@test "get_compress_command: fails for empty filename" {
  run get_compress_command "img.xz" ""
  assert_failure
  assert_output ""
}

# ==========================================================================
# build_firmware_filename tests
# ==========================================================================

@test "build_firmware_filename: builds correct filename with img.xz" {
  run build_firmware_filename "FW-MOD-SDCARD" "img.xz"
  assert_success
  assert_output "FW-MOD-SDCARD.img.xz"
}

@test "build_firmware_filename: builds correct filename with img.gz" {
  run build_firmware_filename "CustomFirmware" "img.gz"
  assert_success
  assert_output "CustomFirmware.img.gz"
}

@test "build_firmware_filename: fails for empty name" {
  run build_firmware_filename "" "img.xz"
  assert_failure
  assert_output ""
}

@test "build_firmware_filename: fails for empty type" {
  run build_firmware_filename "FW-MOD-SDCARD" ""
  assert_failure
  assert_output ""
}

# ==========================================================================
# validate_firmware_name tests
# ==========================================================================

@test "validate_firmware_name: accepts FW-MOD-SDCARD" {
  run validate_firmware_name "FW-MOD-SDCARD"
  assert_success
}

@test "validate_firmware_name: accepts name with underscores" {
  run validate_firmware_name "my_firmware_v2"
  assert_success
}

@test "validate_firmware_name: accepts alphanumeric name" {
  run validate_firmware_name "firmware123"
  assert_success
}

@test "validate_firmware_name: rejects name with spaces" {
  run validate_firmware_name "my firmware"
  assert_failure
}

@test "validate_firmware_name: rejects name with special chars" {
  run validate_firmware_name "fw@#\$"
  assert_failure
}

@test "validate_firmware_name: rejects empty name" {
  run validate_firmware_name ""
  assert_failure
}

@test "validate_firmware_name: rejects name with dots" {
  run validate_firmware_name "fw.mod.sdcard"
  assert_failure
}
