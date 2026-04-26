#!/bin/bash

# Netlify build script for Flutter Web

echo "🚀 Starting Flutter Web build..."

# Install Flutter
if [ ! -d "flutter" ]; then
  echo "📦 Installing Flutter..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1
fi

# Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# Enable Flutter web
echo "🌐 Enabling Flutter web..."
flutter config --enable-web

# Get dependencies
echo "📚 Getting dependencies..."
flutter pub get

# Build for web
echo "🔨 Building for web..."
flutter build web --release --web-renderer canvaskit

echo "✅ Build complete!"
