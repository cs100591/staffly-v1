#!/bin/bash
# Staffly V1 - Initialization Script
# Run this to set up the development environment and start working

set -e

echo "🚀 Initializing Staffly V1 development environment..."

# Check prerequisites
echo "📋 Checking prerequisites..."
if ! command -v flutter &> /dev/null; then
    echo "⚠️  Flutter not found. Please install Flutter: https://flutter.dev/docs/get-started/install"
    echo "   Continuing without Flutter checks..."
fi

# Verify we're in the right directory
echo "📁 Verifying project structure..."
if [ ! -f "feature_list.json" ]; then
    echo "❌ Error: feature_list.json not found. Are you in the project root?"
    exit 1
fi

if [ ! -f "claude-progress.txt" ]; then
    echo "❌ Error: claude-progress.txt not found. Are you in the project root?"
    exit 1
fi

# Create required directories if they don't exist
echo "📁 Setting up directory structure..."
mkdir -p lib/core/{utils,constants,base}
mkdir -p lib/modules/{auth,workspace,leave,attendance,expense,approval,billing,pdf,verification}
mkdir -p lib/modules/{auth,workspace,leave,attendance,expense,approval,billing,pdf,verification}/{domain,data,presentation}
mkdir -p test/unit/{leave,attendance,approval,auth,workspace}
mkdir -p test/integration
mkdir -p test/widget
mkdir -p docs/{api,architecture,ux}

# Install dependencies if pubspec.yaml exists
if [ -f "pubspec.yaml" ]; then
    echo "📦 Installing Flutter dependencies..."
    flutter pub get
fi

# Initialize git if not already initialized
if [ ! -d ".git" ]; then
    echo "🔧 Initializing git repository..."
    git init
    git add .
    git commit -m "Initial commit: Project scaffold and harness setup"
    echo "✅ Git repository initialized"
fi

# Run basic health checks
echo "🏥 Running health checks..."
if [ -f "pubspec.yaml" ]; then
    echo "  Checking Flutter setup..."
    flutter doctor --android-licenses 2>/dev/null || true
fi

echo ""
echo "✅ Initialization complete!"
echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  STAFFLY V1 DEVELOPMENT ENVIRONMENT READY"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "📖 QUICK START GUIDE:"
echo ""
echo "1. CHECK CURRENT STATUS:"
echo "   - Read: feature_list.json"
echo "   - Read: claude-progress.txt"
echo "   - Run: git log --oneline -10"
echo ""
echo "2. BEFORE EACH SESSION:"
echo "   - Run: pwd"
echo "   - Read: claude-progress.txt"
echo "   - Read: feature_list.json"
echo "   - Check: git status"
echo ""
echo "3. WORK ON ONE FEATURE AT A TIME:"
echo "   - Pick the highest priority feature from feature_list.json"
echo "   - Focus only on that feature"
echo "   - Leave environment in clean state"
echo ""
echo "4. AFTER COMPLETING A FEATURE:"
echo "   - Update feature_list.json: change 'pending' to 'completed'"
echo "   - Run: flutter test (or npm test)"
echo "   - Run: flutter analyze (or npm run lint)"
echo "   - Commit: git add . && git commit -m 'feat: [feature-id] description'"
echo "   - Update: claude-progress.txt with what was done"
echo ""
echo "5. ENDING A SESSION:"
echo "   - Ensure all tests pass"
echo "   - Ensure code is clean and documented"
echo "   - Commit all changes with descriptive message"
echo "   - Update claude-progress.txt"
echo "   - Leave feature_list.json updated"
echo ""
echo "═══════════════════════════════════════════════════════════"
echo ""
