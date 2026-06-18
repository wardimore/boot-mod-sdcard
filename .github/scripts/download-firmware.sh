#!/bin/bash
#==========================================================================
# Shared download logic for boot-mod-sdcard workflows
# Downloads firmware from Google Drive, MediaFire, Mega.nz, or direct URLs.
#
# Usage: download-firmware.sh <img_url> <output_path>
#   img_url     - URL of the firmware image
#   output_path - Full path for the downloaded file (e.g. openwrt/FW.img.xz)
#==========================================================================
set -euo pipefail

IMG_URL="$1"
OUTPUT_PATH="$2"

if echo "$IMG_URL" | grep -q "drive\."; then
  if echo "$IMG_URL" | awk -F "/" '{print $6}' | grep -q .; then
    link_gdrive=$(echo "$IMG_URL" | awk -F "/" '{print $6}')
  else
    link_gdrive=$(echo "$IMG_URL" | awk -F "/" '{print $4}' | awk -F "?id=" '{print $2}' | awk -F "&export" '{print $1}')
  fi
  sudo gdown "${link_gdrive}" -O "$OUTPUT_PATH"
elif echo "$IMG_URL" | grep -q "mediafire\.com"; then
  sudo mediafire-dl "$IMG_URL" -o "$OUTPUT_PATH"
elif echo "$IMG_URL" | grep -q "mega\.nz"; then
  file_mega=$(sudo mega-get "$IMG_URL" | awk -F: '{print $2}')
  sudo mv "${file_mega}" "$OUTPUT_PATH"
else
  sudo wget --no-check-certificate "$IMG_URL" -O "$OUTPUT_PATH"
fi
