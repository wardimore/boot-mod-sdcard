#!/bin/bash
#==========================================================================
# Shared extract, patch, and compress logic for boot-mod-sdcard workflows
#
# Usage: build-firmware.sh <type_file> <name_file> <type_dtb>
#   type_file - Compression format: img.gz or img.xz
#   name_file - Firmware file name (without extension)
#   type_dtb  - Device type: b860h or hg680p
#==========================================================================
set -euo pipefail

TYPE_FILE="$1"
NAME_FILE="$2"
TYPE_DTB="$3"

# --- Extract ---
sudo mv u-boot.bin /workdir/openwrt
sudo mv boot-mod-sdcard.tar.gz /workdir/openwrt
cd openwrt
sudo mkdir -p boot

if [ "$TYPE_FILE" = "img.gz" ]; then
  sudo gunzip "${NAME_FILE}.img.gz"
else
  sudo unxz "${NAME_FILE}.img.xz"
fi

device=$(sudo losetup -fP --show "${NAME_FILE}.img")
sudo mount "${device}p1" boot
(cd boot && sudo tar xfz /workdir/openwrt/boot-mod-sdcard.tar.gz)

# --- Patch extlinux.conf ---
echo -e "Patching extlinux.conf"
uenv=$(sudo cat /workdir/openwrt/boot/uEnv.txt | grep APPEND | awk -F "root=" '{print $2}')
extlinux=$(sudo cat /workdir/openwrt/boot/extlinux/extlinux.conf | grep APPEND | awk -F "root=" '{print $2}')
sudo sed -i "s/$extlinux/$uenv/g" /workdir/openwrt/boot/extlinux/extlinux.conf
sleep 1

# --- Patch boot.ini with DTB ---
echo -e "Patching boot.ini"
if [ "$TYPE_DTB" = "b860h" ]; then
  dtb="meson-gxl-s905x-b860h.dtb"
elif [ "$TYPE_DTB" = "hg680p" ]; then
  dtb="meson-gxl-s905x-p212.dtb"
fi

boot=$(sudo cat /workdir/openwrt/boot/boot.ini | grep dtb | awk -F "/" '{print $4}' | cut -d'"' -f1)
sudo sed -i "s/$boot/$dtb/g" /workdir/openwrt/boot/boot.ini
sudo sed -i "s/$boot/$dtb/g" /workdir/openwrt/boot/extlinux/extlinux.conf

# --- Write bootloader & cleanup ---
sudo umount "${device}p1"
sleep 1
echo -e "Adding Amlogic Bootloader"
sudo dd if=u-boot.bin of="${device}" bs=1 count=444 conv=fsync 2>/dev/null
sudo dd if=u-boot.bin of="${device}" bs=512 skip=1 seek=1 conv=fsync 2>/dev/null
sudo losetup -d "${device}"
echo -e "Patching Success"
sleep 1

# --- Compress ---
echo -e "Compress file img"
if [ "$TYPE_FILE" = "img.gz" ]; then
  sudo gzip "${NAME_FILE}.img"
else
  sudo xz "${NAME_FILE}.img"
fi
echo -e "Compress Success"

# --- Set outputs ---
echo "FIRMWARE=$PWD/${NAME_FILE}.${TYPE_FILE}" >> "$GITHUB_ENV"
echo "status=success" >> "$GITHUB_OUTPUT"
