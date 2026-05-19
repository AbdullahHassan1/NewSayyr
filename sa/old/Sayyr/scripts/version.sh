#!/bin/bash

# Version management script for Sayyr app

case "$1" in
  "build")
    echo "🔨 Incrementing build number..."
    dart run cider bump build
    ;;
  "patch")
    echo "🐛 Incrementing patch version..."
    dart run cider bump patch
    ;;
  "minor")
    echo "✨ Incrementing minor version..."
    dart run cider bump minor
    ;;
  "major")
    echo "💥 Incrementing major version..."
    dart run cider bump major
    ;;
  "release")
    echo "🚀 Creating release build..."
    dart run cider bump build
    echo "Current version: $(dart run cider version)"
    echo "Building release..."
    flutter build apk --release
    ;;
  "current")
    echo "📋 Current version: $(dart run cider version)"
    ;;
  *)
    echo "Usage: ./scripts/version.sh [build|patch|minor|major|release|current]"
    echo ""
    echo "Commands:"
    echo "  build   - Increment build number (for testing)"
    echo "  patch   - Increment patch version (for bug fixes)"
    echo "  minor   - Increment minor version (for new features)"
    echo "  major   - Increment major version (for breaking changes)"
    echo "  release - Increment build and create release APK"
    echo "  current - Show current version"
    ;;
esac