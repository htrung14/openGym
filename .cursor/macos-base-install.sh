#!/bin/bash
# Long-lived macOS toolchain for openGym iOS and Apple Watch builds.
# Xcode itself is selected by macos.xcode in environment.json.
set -euo pipefail
cd /tmp

export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:${PATH}"

command -v node >/dev/null
command -v npm >/dev/null
command -v pod >/dev/null
command -v ruby >/dev/null
command -v xcodebuild >/dev/null

# CocoaPods ships xcodeproj in its own GEM_HOME, so a plain `ruby` cannot load it.
# The iOS CI scripts (frontend/ios/ci/*.rb) require that gem.
if ! ruby -e 'require "xcodeproj"' >/dev/null 2>&1; then
  gem install xcodeproj --no-document --user-install
fi
ruby -e 'require "xcodeproj"'
