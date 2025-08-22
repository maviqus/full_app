#!/bin/bash

echo "🚀 Optimizing Flutter project for faster debugging..."

# Clean project
echo "🧹 Cleaning project..."
flutter clean

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Clear Gradle cache for Android
echo "🗑️ Clearing Android Gradle cache..."
cd android
./gradlew clean
cd ..

# Clear Flutter cache
echo "🗑️ Clearing Flutter cache..."
flutter pub cache clean

# Optimize for debug mode
echo "⚡ Setting up debug optimizations..."

# Run with debug optimizations
echo "🎯 Running with debug optimizations..."
flutter run --debug --hot --verbose

echo "✅ Debug optimization complete!" 