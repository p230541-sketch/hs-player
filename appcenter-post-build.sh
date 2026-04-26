#!/usr/bin/env bash
# AppCenter build script

echo "Installing Flutter"
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

echo "Running Flutter doctor"
flutter doctor

echo "Getting packages"
flutter pub get

echo "Building APK"
flutter build apk --release

echo "APK built successfully!"
