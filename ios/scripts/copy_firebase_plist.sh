#!/bin/bash
# Copies the correct GoogleService-Info.plist for the current build flavor.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${SCRIPT_DIR}/../config"

case "${CONFIGURATION}" in
  *Dev*)     PLIST="${CONFIG_DIR}/dev/GoogleService-Info.plist" ;;
  *Staging*) PLIST="${CONFIG_DIR}/staging/GoogleService-Info.plist" ;;
  *)         PLIST="${CONFIG_DIR}/prod/GoogleService-Info.plist" ;;
esac

if [ -f "${PLIST}" ]; then
  cp "${PLIST}" "${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"
  echo "Copied ${PLIST}"
else
  echo "warning: Firebase plist not found at ${PLIST}"
fi
