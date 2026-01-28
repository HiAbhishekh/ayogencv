#!/bin/bash

# Script to push code to GitHub
cd "$(dirname "$0")"

echo "=== Checking Git Status ==="
git status

echo ""
echo "=== Adding all changes ==="
git add .

echo ""
echo "=== Committing changes ==="
git commit -m "Update code: $(date '+%Y-%m-%d %H:%M:%S')"

echo ""
echo "=== Checking remote repository ==="
if git remote | grep -q origin; then
    echo "Remote 'origin' exists"
    git remote -v
else
    echo "⚠️  No remote 'origin' found! Setting it up now..."
    REPO_NAME="ayovendor"
    GITHUB_USER="HiAbhishekh"
    REPO_URL="https://github.com/${GITHUB_USER}/${REPO_NAME}.git"
    echo "Adding remote: $REPO_URL"
    git remote add origin "$REPO_URL"
    if [ $? -eq 0 ]; then
        echo "✅ Remote added successfully!"
    else
        echo "❌ Failed to add remote. It might already exist or the repository doesn't exist on GitHub yet."
        echo "If the repository doesn't exist, create it at: https://github.com/new"
        echo "Repository name should be: $REPO_NAME"
        exit 1
    fi
fi

echo ""
echo "=== Pushing to GitHub ==="
echo "Note: If prompted for password, use your GitHub Personal Access Token"
echo "Get your token at: https://github.com/settings/tokens"
echo ""
git push -u origin main

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Push failed!"
    echo ""
    echo "If you got a password prompt, you need to use a Personal Access Token:"
    echo "1. Go to: https://github.com/settings/tokens"
    echo "2. Click 'Generate new token (classic)'"
    echo "3. Select 'repo' scope"
    echo "4. Copy the token and use it as your password"
    echo ""
    echo "Or set up SSH authentication (see setup_github_auth.sh)"
    exit 1
fi

echo ""
echo "=== Done! ==="
