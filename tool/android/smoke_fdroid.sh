#!/usr/bin/env bash
# Install both signed test artifacts on a disposable emulator and check Android's resolver.
set -euo pipefail
if [[ $# != 2 || ${ANDROID_SERIAL:-} != emulator-* ]]; then
  echo 'Set ANDROID_SERIAL to a disposable emulator and pass the production and signed F-Droid APKs.' >&2
  exit 64
fi
sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:?Set ANDROID_HOME or ANDROID_SDK_ROOT}}
base=com.finchforge.pomodoist
install_edition() {
  local identity
  identity=$("$sdk/build-tools/36.0.0/aapt2" dump badging "$1")
  if [[ "$identity" != "package: name='$2' "* ]]; then
    echo "Expected package $2 in $1" >&2
    exit 1
  fi
  adb install -r "$1"
}
install_edition "$1" "$base"
install_edition "$2" "$base.fdroid"

check_edition() {
  local package=$1 scheme=$2 host handlers launch
  for host in focus login-callback captcha-callback google-calendar-connected outlook-calendar-connected purchase-success; do
    handlers=$(adb shell cmd package query-activities --components \
      -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "$scheme://$host" | tr -d '\r')
    if [[ "$handlers" != "$package/$base.MainActivity" && "$handlers" != "$package/.MainActivity" ]]; then
      echo "Unexpected handlers for $scheme://$host: $handlers" >&2
      exit 1
    fi
    echo "$scheme://$host -> $handlers"
  done
  adb shell am force-stop "$package"
  # A previous run can leave a system permission dialog on the app's task.
  launch=$(adb shell am start -W --activity-clear-task -a android.intent.action.VIEW -d "$scheme://focus")
  echo "$launch"
  grep -q 'Status: ok' <<< "$launch"
  grep -q 'LaunchState: COLD' <<< "$launch"
  grep -Fq "Activity: $package/" <<< "$launch"
  sleep 5
  adb shell pidof "$package" >/dev/null
}
check_edition "$base" pomodoist
check_edition "$base.fdroid" pomodoist-fdroid
echo 'Both Android editions own their callbacks and survive cold starts.'
