#!/bin/bash
#==========================================================================
# Firmware Handler Module
# Handles firmware file extraction, compression, and type validation
#==========================================================================

# Validate file type input
# Arguments: type_file (img.gz or img.xz)
# Returns: 0 if valid, 1 if invalid
validate_file_type() {
  local type_file="$1"

  case "$type_file" in
    img.gz|img.xz)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# Get the decompression command for a file type
# Arguments: type_file, filename (without extension)
# Returns: decompression command string
get_decompress_command() {
  local type_file="$1"
  local filename="$2"

  if [ -z "$type_file" ] || [ -z "$filename" ]; then
    echo ""
    return 1
  fi

  case "$type_file" in
    img.gz)
      echo "gunzip ${filename}.img.gz"
      ;;
    img.xz)
      echo "unxz ${filename}.img.xz"
      ;;
    *)
      echo ""
      return 1
      ;;
  esac
}

# Get the compression command for a file type
# Arguments: type_file, filename (without extension)
# Returns: compression command string
get_compress_command() {
  local type_file="$1"
  local filename="$2"

  if [ -z "$type_file" ] || [ -z "$filename" ]; then
    echo ""
    return 1
  fi

  case "$type_file" in
    img.gz)
      echo "gzip ${filename}.img"
      ;;
    img.xz)
      echo "xz ${filename}.img"
      ;;
    *)
      echo ""
      return 1
      ;;
  esac
}

# Build the full firmware filename
# Arguments: name_file, type_file
# Returns: full filename string (e.g. "FW-MOD-SDCARD.img.xz")
build_firmware_filename() {
  local name_file="$1"
  local type_file="$2"

  if [ -z "$name_file" ] || [ -z "$type_file" ]; then
    echo ""
    return 1
  fi

  echo "${name_file}.${type_file}"
}

# Validate firmware name (no spaces, no special chars except dash/underscore)
# Arguments: name_file
# Returns: 0 if valid, 1 if invalid
validate_firmware_name() {
  local name_file="$1"

  if [ -z "$name_file" ]; then
    return 1
  fi

  if echo "$name_file" | grep -qE '^[a-zA-Z0-9_-]+$'; then
    return 0
  else
    return 1
  fi
}
