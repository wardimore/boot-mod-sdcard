#!/bin/bash
#==========================================================================
# DTB Selector Module
# Maps device type codes to Device Tree Binary (DTB) filenames
#==========================================================================

# Map device type to DTB filename
# Arguments: type_dtb (b860h or hg680p)
# Returns: DTB filename or empty string on error
get_dtb_filename() {
  local type_dtb="$1"

  case "$type_dtb" in
    b860h)
      echo "meson-gxl-s905x-b860h.dtb"
      ;;
    hg680p)
      echo "meson-gxl-s905x-p212.dtb"
      ;;
    *)
      echo ""
      return 1
      ;;
  esac
}

# Validate device type input
# Arguments: type_dtb
# Returns: 0 if valid, 1 if invalid
validate_device_type() {
  local type_dtb="$1"

  case "$type_dtb" in
    b860h|hg680p)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# Get the release tag prefix for a device type
# Arguments: type_dtb
# Returns: tag prefix string
get_release_tag_prefix() {
  local type_dtb="$1"

  if validate_device_type "$type_dtb"; then
    echo "${type_dtb}"
  else
    echo ""
    return 1
  fi
}

# Get the release name for a device type
# Arguments: type_dtb
# Returns: release name string
get_release_name() {
  local type_dtb="$1"

  case "$type_dtb" in
    b860h)
      echo "B860H Firmware Release"
      ;;
    hg680p)
      echo "HG680P Firmware Release"
      ;;
    *)
      echo ""
      return 1
      ;;
  esac
}
