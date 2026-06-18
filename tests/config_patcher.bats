#!/usr/bin/env bats

setup() {
  load 'test_helper/common_setup'
  _common_setup
  source "${SCRIPTS_DIR}/config_patcher.sh"
}

# ==========================================================================
# extract_root_device tests
# ==========================================================================

@test "extract_root_device: extracts /dev/mmcblk0p2 from APPEND line" {
  run extract_root_device "APPEND root=/dev/mmcblk0p2 rootfstype=ext4"
  assert_success
  assert_output "/dev/mmcblk0p2"
}

@test "extract_root_device: extracts UUID format" {
  run extract_root_device "APPEND root=UUID=12345678-abcd-ef01-2345-6789abcdef01 rw"
  assert_success
  assert_output "UUID=12345678-abcd-ef01-2345-6789abcdef01"
}

@test "extract_root_device: extracts PARTUUID format" {
  run extract_root_device "APPEND root=PARTUUID=abcdef01-02 rootwait"
  assert_success
  assert_output "PARTUUID=abcdef01-02"
}

@test "extract_root_device: returns empty for empty input" {
  run extract_root_device ""
  assert_failure
  assert_output ""
}

@test "extract_root_device: extracts /dev/sda2" {
  run extract_root_device "APPEND root=/dev/sda2 console=ttyS0"
  assert_success
  assert_output "/dev/sda2"
}

# ==========================================================================
# extract_dtb_from_bootini tests
# ==========================================================================

@test "extract_dtb_from_bootini: extracts DTB filename from setenv line" {
  run extract_dtb_from_bootini 'setenv dtb "/dtb/amlogic/meson-gxl-s905x-p212.dtb"'
  assert_success
  assert_output "meson-gxl-s905x-p212.dtb"
}

@test "extract_dtb_from_bootini: extracts DTB with b860h name" {
  run extract_dtb_from_bootini 'setenv dtb "/dtb/amlogic/meson-gxl-s905x-b860h.dtb"'
  assert_success
  assert_output "meson-gxl-s905x-b860h.dtb"
}

@test "extract_dtb_from_bootini: returns empty for empty input" {
  run extract_dtb_from_bootini ""
  assert_failure
  assert_output ""
}

# ==========================================================================
# build_root_patch_command tests
# ==========================================================================

@test "build_root_patch_command: builds correct sed command" {
  run build_root_patch_command "/dev/sda2" "/dev/mmcblk0p2" "/boot/extlinux/extlinux.conf"
  assert_success
  assert_output 'sed -i "s|/dev/sda2|/dev/mmcblk0p2|g" /boot/extlinux/extlinux.conf'
}

@test "build_root_patch_command: handles UUID values" {
  run build_root_patch_command "UUID=old-uuid" "UUID=new-uuid" "/boot/extlinux/extlinux.conf"
  assert_success
  assert_output 'sed -i "s|UUID=old-uuid|UUID=new-uuid|g" /boot/extlinux/extlinux.conf'
}

@test "build_root_patch_command: fails with empty old_root" {
  run build_root_patch_command "" "/dev/mmcblk0p2" "/boot/extlinux/extlinux.conf"
  assert_failure
  assert_output ""
}

@test "build_root_patch_command: fails with empty new_root" {
  run build_root_patch_command "/dev/sda2" "" "/boot/extlinux/extlinux.conf"
  assert_failure
  assert_output ""
}

@test "build_root_patch_command: fails with empty file_path" {
  run build_root_patch_command "/dev/sda2" "/dev/mmcblk0p2" ""
  assert_failure
  assert_output ""
}

# ==========================================================================
# build_dtb_patch_command tests
# ==========================================================================

@test "build_dtb_patch_command: builds correct sed command for DTB replacement" {
  run build_dtb_patch_command "meson-gxl-s905x-p212.dtb" "meson-gxl-s905x-b860h.dtb" "/boot/boot.ini"
  assert_success
  assert_output 'sed -i "s|meson-gxl-s905x-p212.dtb|meson-gxl-s905x-b860h.dtb|g" /boot/boot.ini'
}

@test "build_dtb_patch_command: fails with empty old_dtb" {
  run build_dtb_patch_command "" "meson-gxl-s905x-b860h.dtb" "/boot/boot.ini"
  assert_failure
  assert_output ""
}

@test "build_dtb_patch_command: fails with empty new_dtb" {
  run build_dtb_patch_command "meson-gxl-s905x-p212.dtb" "" "/boot/boot.ini"
  assert_failure
  assert_output ""
}

@test "build_dtb_patch_command: fails with empty file_path" {
  run build_dtb_patch_command "meson-gxl-s905x-p212.dtb" "meson-gxl-s905x-b860h.dtb" ""
  assert_failure
  assert_output ""
}

# ==========================================================================
# validate_root_device tests
# ==========================================================================

@test "validate_root_device: accepts /dev/mmcblk0p2" {
  run validate_root_device "/dev/mmcblk0p2"
  assert_success
}

@test "validate_root_device: accepts /dev/sda1" {
  run validate_root_device "/dev/sda1"
  assert_success
}

@test "validate_root_device: accepts UUID format" {
  run validate_root_device "UUID=12345678-abcd-ef01-2345-6789abcdef01"
  assert_success
}

@test "validate_root_device: accepts PARTUUID format" {
  run validate_root_device "PARTUUID=abcdef01-02"
  assert_success
}

@test "validate_root_device: rejects empty string" {
  run validate_root_device ""
  assert_failure
}

@test "validate_root_device: rejects invalid format" {
  run validate_root_device "random_string"
  assert_failure
}

# ==========================================================================
# build_bootloader_commands tests
# ==========================================================================

@test "build_bootloader_commands: generates correct dd commands" {
  run build_bootloader_commands "u-boot.bin" "/dev/loop0"
  assert_success
  assert_line --index 0 "dd if=u-boot.bin of=/dev/loop0 bs=1 count=444 conv=fsync"
  assert_line --index 1 "dd if=u-boot.bin of=/dev/loop0 bs=512 skip=1 seek=1 conv=fsync"
}

@test "build_bootloader_commands: fails with empty input_file" {
  run build_bootloader_commands "" "/dev/loop0"
  assert_failure
  assert_output ""
}

@test "build_bootloader_commands: fails with empty device" {
  run build_bootloader_commands "u-boot.bin" ""
  assert_failure
  assert_output ""
}

@test "build_bootloader_commands: handles full path input file" {
  run build_bootloader_commands "/workdir/openwrt/u-boot.bin" "/dev/loop5"
  assert_success
  assert_line --index 0 "dd if=/workdir/openwrt/u-boot.bin of=/dev/loop5 bs=1 count=444 conv=fsync"
  assert_line --index 1 "dd if=/workdir/openwrt/u-boot.bin of=/dev/loop5 bs=512 skip=1 seek=1 conv=fsync"
}
