#!/bin/bash
# Refresh JS deps, sync the Capacitor iOS project, and add the Watch/widget targets
# that CI injects before every simulator build.
set -euo pipefail

[ ! -d '/agent/repos/openGym' ] || cd '/agent/repos/openGym' || exit $?

export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:${PATH}"

if ! ruby -e 'require "xcodeproj"' >/dev/null 2>&1; then
  gem install xcodeproj --no-document --user-install
fi

cd frontend
npm ci
npm run build:mobile

ruby ios/ci/add-asset-downloader.rb
ruby ios/ci/add-watch-app.rb
ruby ios/ci/add-widgets.rb
ruby ios/ci/add-garmin.rb

# The App scheme embeds OpenGymWatch. Xcode 26.6 can ship the watchOS SDK while the
# matching watchOS platform is still missing, which makes both simulator builds fail.
watchos_simulator_ready() {
  xcodebuild -workspace ios/App/App.xcworkspace -scheme OpenGymWatch -showdestinations 2>/dev/null \
    | grep -q "platform:watchOS Simulator"
}

if ! watchos_simulator_ready; then
  downloaded=0
  for i in 1 2 3; do
    if xcodebuild -downloadPlatform watchOS; then
      downloaded=1
      break
    fi
    echo "watchOS platform download failed (attempt $i)" >&2
    sleep 15
  done
  [ "$downloaded" = 1 ]
  watchos_simulator_ready
fi
