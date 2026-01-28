#!/bin/bash

# Script to push code to GitHub with proper error checking

cd /Users/abhishekwasekar/Documents/ayovendor

echo "=== Step 1: Checking git status ==="
if ! git status > /dev/null 2>&1; then
    echo "❌ ERROR: Git commands are blocked by Xcode license!"
    echo ""
    echo "Please accept the Xcode license first:"
    echo "  sudo xcodebuild -license"
    echo ""
    echo "Then type 'agree' when prompted."
    exit 1
fi

echo "✅ Git is working"
echo ""

echo "=== Step 2: Checking for changes ==="
if [ -z "$(git status --porcelain)" ]; then
    echo "No changes to commit. Everything is up to date!"
    exit 0
fi

echo "Found changes to commit"
echo ""

echo "=== Step 3: Adding all changes ==="
git add .
if [ $? -ne 0 ]; then
    echo "❌ Failed to add files"
    exit 1
fi
echo "✅ Files added"

echo ""
echo "=== Step 4: Committing changes ==="
git commit -m "Update code: $(date '+%Y-%m-%d %H:%M:%S')"
if [ $? -ne 0 ]; then
    echo "❌ Failed to commit"
    exit 1
fi
echo "✅ Changes committed"

echo ""
echo "=== Step 5: Pushing to GitHub ==="
git push -u origin main
if [ $? -eq 0 ]; then
    echo ""
    echo "✅✅✅ Code pushed successfully to GitHub! ✅✅✅"
    echo ""
    echo "View your code at: https://github.com/HiAbhishekh/ayovendor"
else
    echo ""
    echo "❌ Push failed!"
    echo ""
    echo "Possible issues:"
    echo "1. Repository doesn't exist on GitHub - create it at: https://github.com/new"
    echo "2. SSH key not added to GitHub - check: https://github.com/settings/keys"
    echo "3. Network connection issue"
    exit 1
fi
