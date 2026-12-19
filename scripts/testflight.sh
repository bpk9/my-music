#!/bin/bash
set -euo pipefail
umask 077
key_dir=$(mktemp -d "$RUNNER_TEMP/asc.XXXXXXXX")
key="$key_dir/AuthKey_${ASC_KEY_ID:?}.p8"
trap 'rm -f "$key"; rmdir "$key_dir"' EXIT
printf '%s\n' "${ASC_PRIVATE_KEY:?}" > "$key"
unset ASC_PRIVATE_KEY
export ASC_KEY_PATH="$key"

xcodebuild -exportArchive -allowProvisioningUpdates \
  -archivePath "$RUNNER_TEMP/App.xcarchive" -exportPath "$RUNNER_TEMP/export" \
  -exportOptionsPlist scripts/TestFlight.plist \
  -authenticationKeyPath "$key" -authenticationKeyID "$ASC_KEY_ID" \
  -authenticationKeyIssuerID "${ASC_ISSUER_ID:?}"

node scripts/distribute.mjs
