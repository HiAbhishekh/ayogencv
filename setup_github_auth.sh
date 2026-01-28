#!/bin/bash

# Script to set up GitHub authentication using Personal Access Token

echo "=== GitHub Authentication Setup ==="
echo ""
echo "GitHub no longer accepts passwords for git operations."
echo "You need to use a Personal Access Token (PAT)."
echo ""
echo "Steps:"
echo "1. Go to: https://github.com/settings/tokens"
echo "2. Click 'Generate new token' → 'Generate new token (classic)'"
echo "3. Give it a name (e.g., 'ayovendor-push')"
echo "4. Select scope: 'repo' (check the box)"
echo "5. Click 'Generate token'"
echo "6. COPY THE TOKEN (you won't see it again!)"
echo ""
read -p "Have you created the token? (y/n): " answer

if [ "$answer" != "y" ] && [ "$answer" != "Y" ]; then
    echo "Please create the token first, then run this script again."
    exit 1
fi

echo ""
read -p "Enter your GitHub Personal Access Token: " token

if [ -z "$token" ]; then
    echo "Token cannot be empty!"
    exit 1
fi

# Update remote URL to include token
GITHUB_USER="HiAbhishekh"
REPO_NAME="ayovendor"
REPO_URL="https://${token}@github.com/${GITHUB_USER}/${REPO_NAME}.git"

echo ""
echo "Updating remote URL with token..."
git remote set-url origin "$REPO_URL"

if [ $? -eq 0 ]; then
    echo "✅ Remote URL updated successfully!"
    echo ""
    echo "Now you can push using: ./push_to_github.sh"
    echo "Or manually: git push -u origin main"
else
    echo "❌ Failed to update remote URL"
    exit 1
fi
