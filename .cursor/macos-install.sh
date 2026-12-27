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
