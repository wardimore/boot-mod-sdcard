#!/bin/bash
#==========================================================================
# URL Parser Module
# Detects download source type and extracts relevant IDs from URLs
#==========================================================================

# Detect the type of download source from a URL
# Returns: "gdrive", "mediafire", "mega", or "direct"
detect_source() {
  local url="$1"
  if [ -z "$url" ]; then
    echo "error"
    return 1
  fi

  if echo "$url" | grep -q "drive."; then
    echo "gdrive"
  elif echo "$url" | grep -q "mediafire.com"; then
    echo "mediafire"
  elif echo "$url" | grep -q "mega.nz"; then
    echo "mega"
  else
    echo "direct"
  fi
}

# Extract Google Drive file ID from a URL
# Supports both /file/d/ID/view and ?id=ID formats
extract_gdrive_id() {
  local url="$1"
  if [ -z "$url" ]; then
    echo ""
    return 1
  fi

  local id_from_path
  id_from_path=$(echo "$url" | awk -F "/" '{print $6}')

  if [ -n "$id_from_path" ] && [ "$id_from_path" != "" ]; then
    echo "$id_from_path"
  else
    echo "$url" | awk -F "/" '{print $4}' | awk -F "?id=" '{print $2}' | awk -F "&export" '{print $1}'
  fi
}

# Build the download command based on URL type
# Arguments: url, output_path
build_download_command() {
  local url="$1"
  local output_path="$2"
  local source_type

  source_type=$(detect_source "$url")

  case "$source_type" in
    gdrive)
      local gdrive_id
      gdrive_id=$(extract_gdrive_id "$url")
      echo "gdown ${gdrive_id} -O ${output_path}"
      ;;
    mediafire)
      echo "mediafire-dl ${url} -o ${output_path}"
      ;;
    mega)
      echo "mega-get ${url}"
      ;;
    direct)
      echo "wget --no-check-certificate ${url} -O ${output_path}"
      ;;
    *)
      echo ""
      return 1
      ;;
  esac
}
