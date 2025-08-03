#!/bin/bash

# IPTV Player Production Build Script
# This script builds an optimized production APK with all optimizations enabled

echo "🚀 Starting IPTV Player Production Build..."

# Set environment variables for production
export FLUTTER_BUILD_MODE=release
export FLUTTER_TREE_SHAKE_ICONS=true

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Generate Isar models
echo "🗄️ Generating Isar database models..."
flutter pub run build_runner build --delete-conflicting-outputs

# Analyze code for issues
echo "🔍 Analyzing code..."
flutter analyze

# Build optimized APK
echo "🏗️ Building optimized production APK..."
flutter build apk \
  --release \
  --tree-shake-icons \
  --split-debug-info=build/debug-info \
  --obfuscate \
  --split-per-abi

# Build App Bundle for Play Store
echo "📦 Building App Bundle for Play Store..."
flutter build appbundle \
  --release \
  --tree-shake-icons \
  --split-debug-info=build/debug-info \
  --obfuscate

# Show build results
echo "✅ Build completed!"
echo "📱 APK files:"
ls -la build/app/outputs/flutter-apk/
echo ""
echo "📦 App Bundle:"
ls -la build/app/outputs/bundle/release/
echo ""
echo "📊 APK sizes:"
du -h build/app/outputs/flutter-apk/*.apk

echo "🎉 Production build completed successfully!"
echo "📋 Next steps:"
echo "   1. Test the APK on target devices"
echo "   2. Sign the APK with your release key"
echo "   3. Upload to Google Play Store"
echo "   4. Deploy to production servers" 