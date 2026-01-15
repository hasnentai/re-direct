#!/bin/bash
# Build script for Flutter web with environment variable support

# Set backend URL (update this with your deployed backend URL)
export BACKEND_URL=${BACKEND_URL:-"http://localhost:3000"}

echo "Building Flutter web with backend URL: $BACKEND_URL"

# Clean and build
flutter clean
flutter pub get
flutter build web --release --dart-define=BACKEND_URL=$BACKEND_URL

echo "Build complete! Output in: build/web"
