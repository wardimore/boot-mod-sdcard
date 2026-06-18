#!/usr/bin/env bats

setup() {
  load 'test_helper/common_setup'
  _common_setup
  source "${SCRIPTS_DIR}/url_parser.sh"
}

# ==========================================================================
# detect_source tests
# ==========================================================================

@test "detect_source: identifies Google Drive URL with drive.google.com" {
  run detect_source "https://drive.google.com/file/d/1AbCdEfGh/view"
  assert_success
  assert_output "gdrive"
}

@test "detect_source: identifies Google Drive URL with drive. pattern" {
  run detect_source "https://drive.usercontent.google.com/download?id=abc123"
  assert_success
  assert_output "gdrive"
}

@test "detect_source: identifies MediaFire URL" {
  run detect_source "https://www.mediafire.com/file/abc123/firmware.img.xz"
  assert_success
  assert_output "mediafire"
}

@test "detect_source: identifies Mega.nz URL" {
  run detect_source "https://mega.nz/file/abc123#key"
  assert_success
  assert_output "mega"
}

@test "detect_source: identifies direct download URL" {
  run detect_source "https://example.com/firmware/openwrt-latest.img.xz"
  assert_success
  assert_output "direct"
}

@test "detect_source: returns error for empty URL" {
  run detect_source ""
  assert_failure
  assert_output "error"
}

@test "detect_source: identifies HTTP direct URL" {
  run detect_source "http://releases.openwrt.org/firmware.img.gz"
  assert_success
  assert_output "direct"
}

@test "detect_source: identifies MediaFire subdomain URL" {
  run detect_source "https://download.mediafire.com/abc123/firmware.img.xz"
  assert_success
  assert_output "mediafire"
}

# ==========================================================================
# extract_gdrive_id tests
# ==========================================================================

@test "extract_gdrive_id: extracts ID from /file/d/ID/view format" {
  run extract_gdrive_id "https://drive.google.com/file/d/1AbCdEfGhIjKlMnOp/view?usp=sharing"
  assert_success
  assert_output "1AbCdEfGhIjKlMnOp"
}

@test "extract_gdrive_id: extracts ID from /file/d/ID/ format (no view)" {
  run extract_gdrive_id "https://drive.google.com/file/d/1TestFileId123/edit"
  assert_success
  assert_output "1TestFileId123"
}

@test "extract_gdrive_id: returns empty for empty URL" {
  run extract_gdrive_id ""
  assert_failure
  assert_output ""
}

@test "extract_gdrive_id: handles URL with long file ID" {
  run extract_gdrive_id "https://drive.google.com/file/d/1A2B3C4D5E6F7G8H9I0J_abcdefghij/view"
  assert_success
  assert_output "1A2B3C4D5E6F7G8H9I0J_abcdefghij"
}

# ==========================================================================
# build_download_command tests
# ==========================================================================

@test "build_download_command: builds gdown command for Google Drive URL" {
  run build_download_command "https://drive.google.com/file/d/FileId123/view" "/output/firmware.img.xz"
  assert_success
  assert_output "gdown FileId123 -O /output/firmware.img.xz"
}

@test "build_download_command: builds mediafire-dl command for MediaFire URL" {
  run build_download_command "https://www.mediafire.com/file/abc123/fw.img.xz" "/output/firmware.img.xz"
  assert_success
  assert_output "mediafire-dl https://www.mediafire.com/file/abc123/fw.img.xz -o /output/firmware.img.xz"
}

@test "build_download_command: builds mega-get command for Mega URL" {
  run build_download_command "https://mega.nz/file/abc123#key" "/output/firmware.img.xz"
  assert_success
  assert_output "mega-get https://mega.nz/file/abc123#key"
}

@test "build_download_command: builds wget command for direct URL" {
  run build_download_command "https://example.com/firmware.img.xz" "/output/firmware.img.xz"
  assert_success
  assert_output "wget --no-check-certificate https://example.com/firmware.img.xz -O /output/firmware.img.xz"
}

@test "build_download_command: fails for empty URL" {
  run build_download_command "" "/output/firmware.img.xz"
  assert_failure
}
