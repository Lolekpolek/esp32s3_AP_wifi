#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="${1:-esp32s3_ap_usb_json}"
OUTPUT_DIR="${2:-$(pwd)/dist}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
WORK_DIR="${OUTPUT_DIR}/${PROJECT_NAME}"
ZIP_PATH="${OUTPUT_DIR}/${PROJECT_NAME}.zip"

mkdir -p "${OUTPUT_DIR}"
rm -rf "${WORK_DIR}" "${ZIP_PATH}"
mkdir -p "${WORK_DIR}"

rsync -a \
  --exclude '.git/' \
  --exclude 'build/' \
  --exclude 'dist/' \
  --exclude '.vscode/' \
  --exclude '.idea/' \
  "${ROOT_DIR}/" "${WORK_DIR}/"

(
  cd "${OUTPUT_DIR}"
  zip -r "${PROJECT_NAME}.zip" "${PROJECT_NAME}" >/dev/null
)

echo "Project copy: ${WORK_DIR}"
echo "ZIP archive : ${ZIP_PATH}"
