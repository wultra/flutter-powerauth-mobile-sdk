#!/bin/bash

set -e # stop script when error occurs
set -u # stop when undefined variable is used
set -o pipefail # fail a pipeline if any command in it fails, not just the last

is_simulator_booted() {
  sim_id="$1"
  xcrun simctl list devices | grep -F "$sim_id" | grep -Fq "(Booted)"
}

# System services the tests do not use
UNUSED_SIMULATOR_SERVICES=(
  # wallpapers and widgets
  com.apple.PosterBoard com.apple.chronod
  # push and background app services
  com.apple.apsd com.apple.amsengagementd com.apple.email.maild com.apple.newsd
  com.apple.calaccessd com.apple.remindd com.apple.homed
  # Siri, suggestions and Spotlight
  com.apple.assistantd com.apple.siriactionsd com.apple.linkd com.apple.suggestd
  com.apple.intelligenceplatformd com.apple.intelligenceflowd com.apple.searchd
  # Health and Fitness
  com.apple.healthd com.apple.healthappd com.apple.fitcore com.apple.nanotimekitcompaniond
  # Photos
  com.apple.assetsd com.apple.photoanalysisd com.apple.mediaanalysisd
)

# A new iOS 27 simulator starts hundreds of processes, which a hosted runner cannot handle.
# The simulator reads the disabled services from this undocumented file when it boots.
disable_unused_simulator_services() {
  store="/private/var/tmp/com.apple.CoreSimulator.SimDevice.$1/disabled.plist"
  mkdir -p "$(dirname "$store")"
  [ -f "$store" ] || plutil -create xml1 "$store"
  for service in "${UNUSED_SIMULATOR_SERVICES[@]}"; do
    /usr/libexec/PlistBuddy -c "Delete :$service" "$store" >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c "Add :$service bool true" "$store"
  done
}

# path to the script folder
SCRIPT_FOLDER=$( cd "$( dirname "$0" )" && pwd )

# get the first available iOS Simulator ID from iOS runtimes
SIM_LINE=$(xcrun simctl list devices available iOS | grep -m 1 'iPhone' || true)
SIM_ID=$(printf '%s\n' "$SIM_LINE" | sed -nE 's/.*\(([A-F0-9-]{36})\).*/\1/p')

# fail fast if no iOS simulator is available
if [ -z "$SIM_ID" ]; then
  echo "ERROR: No available iPhone simulator found." >&2
  exit 1
fi

echo "Selected iOS simulator: $SIM_LINE"

# ensure the selected simulator is shut down when the script exits (success or failure)
trap 'xcrun simctl shutdown "$SIM_ID" >/dev/null 2>&1 || true' EXIT

# shut down only the selected simulator to clear any stale boot session that can break VM service attach
if is_simulator_booted "$SIM_ID"; then
  echo "Simulator $SIM_ID is booted, shutting it down first."
  xcrun simctl shutdown "$SIM_ID"
else
  echo "Simulator $SIM_ID is already shutdown."
fi

(
  cd "$SCRIPT_FOLDER/../example"

  # use Swift Package Manager for iOS dependency resolution instead of CocoaPods
  flutter config --enable-swift-package-manager

  # build before booting the simulator, so they do not compete for the runner
  flutter build ios --config-only --no-pub integration_test/plugin_integration_test.dart
  XCODEBUILD_ARGS=(-workspace ios/Runner.xcworkspace -scheme Runner -destination "platform=iOS Simulator,id=$SIM_ID")
  xcodebuild build-for-testing "${XCODEBUILD_ARGS[@]}"

  if [ "${CI:-}" = "true" ]; then
    disable_unused_simulator_services "$SIM_ID"
  fi

  # wait until the simulator is fully booted before launching tests, otherwise the app launch can stall indefinitely
  echo "Booting iOS Simulator with ID: $SIM_ID"
  xcrun simctl bootstatus "$SIM_ID" -b

  LOG_FILE=$(mktemp)
  xcodebuild test-without-building "${XCODEBUILD_ARGS[@]}" -parallel-testing-enabled NO | tee "$LOG_FILE"

  # Xcode is not told about tests that fail in setUp, so look for failures in the Flutter output too
  if grep -E 'flutter: [0-9]+:[0-9]+ .*\[E\]$' "$LOG_FILE"; then
    echo "ERROR: The Flutter tests listed above failed." >&2
    exit 1
  fi
)
