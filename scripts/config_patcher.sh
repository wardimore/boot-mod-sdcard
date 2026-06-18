#!/bin/bash
#==========================================================================
# Config Patcher Module
# Handles patching of boot configuration files (extlinux.conf, boot.ini)
#==========================================================================

# Extract root device from an APPEND line
# Arguments: line containing "root=" parameter
# Returns: root device string (e.g. "/dev/mmcblk0p2")
extract_root_device() {
  local line="$1"

  if [ -z "$line" ]; then
    echo ""
    return 1
  fi

  echo "$line" | awk -F "root=" '{print $2}' | awk '{print $1}'
}

# Extract DTB path from boot.ini content
# Arguments: line containing dtb reference
# Returns: dtb filename
extract_dtb_from_bootini() {
  local line="$1"

  if [ -z "$line" ]; then
    echo ""
    return 1
  fi

  echo "$line" | awk -F "/" '{print $4}' | cut -d'"' -f1
}

# Generate sed command to replace root device in a config file
# Arguments: old_root, new_root, file_path
# Returns: sed command string
build_root_patch_command() {
  local old_root="$1"
  local new_root="$2"
  local file_path="$3"

  if [ -z "$old_root" ] || [ -z "$new_root" ] || [ -z "$file_path" ]; then
    echo ""
    return 1
  fi

  echo "sed -i \"s|${old_root}|${new_root}|g\" ${file_path}"
}

# Generate sed command to replace DTB filename in a config file
# Arguments: old_dtb, new_dtb, file_path
# Returns: sed command string
build_dtb_patch_command() {
  local old_dtb="$1"
  local new_dtb="$2"
  local file_path="$3"

  if [ -z "$old_dtb" ] || [ -z "$new_dtb" ] || [ -z "$file_path" ]; then
    echo ""
    return 1
  fi

  echo "sed -i \"s|${old_dtb}|${new_dtb}|g\" ${file_path}"
}

# Validate a root device path format
# Arguments: root_device string
# Returns: 0 if valid format, 1 if invalid
validate_root_device() {
  local root_device="$1"

  if [ -z "$root_device" ]; then
    return 1
  fi

  # Common formats: /dev/mmcblk0p2, UUID=xxx, PARTUUID=xxx, /dev/sdXN
  if echo "$root_device" | grep -qE '^(/dev/[a-zA-Z0-9]+|UUID=[a-fA-F0-9-]+|PARTUUID=[a-fA-F0-9-]+)'; then
    return 0
  else
    return 1
  fi
}

# Build the dd command for writing bootloader
# Arguments: input_file, device
# Returns: array of dd commands (first 444 bytes + rest)
build_bootloader_commands() {
  local input_file="$1"
  local device="$2"

  if [ -z "$input_file" ] || [ -z "$device" ]; then
    echo ""
    return 1
  fi

  echo "dd if=${input_file} of=${device} bs=1 count=444 conv=fsync"
  echo "dd if=${input_file} of=${device} bs=512 skip=1 seek=1 conv=fsync"
}
