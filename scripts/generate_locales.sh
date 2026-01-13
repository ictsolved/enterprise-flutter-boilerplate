#!/bin/bash

# Localization Constants Generator
# This script helps regenerate localization constants from JSON files

set -e

# Colors for output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info "Generating localization constants..."

# Check if build_runner is available
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed or not in PATH"
    exit 1
fi

# Run build_runner to generate localization constants
print_info "Running build_runner..."
if flutter pub run build_runner build --delete-conflicting-outputs; then
    print_success "Localization constants generated successfully!"
    print_info "Generated files:"
    echo "  📄 lib/core/services/localization.g.dart"
    print_info "You can now use the new localization constants with full IDE autocomplete support."
else
    print_error "Failed to generate localization constants"
    print_warning "Make sure your JSON locale files are valid and properly formatted"
    exit 1
fi
