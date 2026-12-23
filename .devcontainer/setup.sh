#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y unzip xz-utils zip libglu1-mesa

# Flutter (stable)
[ -d "$HOME/flutter" ] || git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$HOME/flutter"

# Android command line tools
export ANDROID_HOME="$HOME/android-sdk"
TOOLS="$ANDROID_HOME/cmdline-tools/latest"
if [ ! -d "$TOOLS" ]; then
  tmp=$(mktemp -d)
  curl -fsSL -o "$tmp/tools.zip" https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  unzip -q "$tmp/tools.zip" -d "$tmp"
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  mv "$tmp/cmdline-tools" "$TOOLS"
  rm -rf "$tmp"
fi

export PATH="$HOME/flutter/bin:$TOOLS/bin:$PATH"
# "yes" exits with SIGPIPE, so ignore the pipeline status
yes | sdkmanager --licenses >/dev/null || true
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"

flutter config --android-sdk "$ANDROID_HOME"
yes | flutter doctor --android-licenses >/dev/null || true
flutter doctor

if [ -f pubspec.yaml ]; then flutter pub get; fi
