#!/bin/bash

# Enterprise Flutter Boilerplate - Project Initialization Script
# This script sets up the development environment for the boilerplate project

set -e  # Exit on any error

echo "🚀 Initializing Enterprise Flutter Boilerplate..."
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    echo "   Visit: https://flutter.dev/docs/get-started/install"
    exit 1
fi

# Check if Node.js is installed (for development tools)
if ! command -v node &> /dev/null; then
    echo "⚠️  Node.js is not installed. Some development tools may not work."
    echo "   Consider installing Node.js from: https://nodejs.org/"
fi

echo "📦 Installing Flutter dependencies..."
flutter pub get

echo ""
echo "🔧 Running code generation..."
flutter pub run build_runner build --delete-conflicting-outputs

echo ""
echo "📱 Checking Flutter setup..."
flutter doctor

echo ""
echo "✅ Project initialization complete!"
echo ""
echo "🎯 Next steps:"
echo "   • Run 'flutter run' to start the app"
echo "   • Run 'flutter test' to execute tests"
echo "   • Run 'flutter analyze' to check code quality"
echo ""
echo "📚 Useful commands:"
echo "   • flutter pub run build_runner watch    # Watch mode for code generation"
echo "   • flutter pub run build_runner build    # One-time code generation"
echo "   • flutter analyze                       # Code analysis"
echo "   • flutter test                          # Run tests"
echo ""
echo "Happy coding! 🎉"
