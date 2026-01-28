#!/bin/bash

# Complete SSH setup after adding key to GitHub

echo "=== Completing SSH Setup ==="
echo ""

SSH_KEY_PATH="$HOME/.ssh/id_ed25519"

# Start SSH agent and add key
echo "Adding SSH key to SSH agent..."
eval "$(ssh-agent -s)" > /dev/null 2>&1

# Check if key is already added
if ssh-add -l 2>/dev/null | grep -q "$SSH_KEY_PATH"; then
    echo "✅ SSH key already in agent"
else
    ssh-add "$SSH_KEY_PATH" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✅ SSH key added to agent"
    else
        echo "⚠️  Could not add key to agent automatically"
    fi
fi

# Update git remote to use SSH
echo ""
echo "Updating git remote to use SSH..."
GITHUB_USER="HiAbhishekh"
REPO_NAME="ayovendor"
SSH_URL="git@github.com:${GITHUB_USER}/${REPO_NAME}.git"

git remote set-url origin "$SSH_URL"

if [ $? -eq 0 ]; then
    echo "✅ Remote URL updated to SSH!"
    echo "New remote URL: $SSH_URL"
    echo ""
    echo "Testing SSH connection to GitHub..."
    ssh -T git@github.com 2>&1 | head -5
    
    echo ""
    echo "✅ Setup complete!"
    echo ""
    echo "Now you can push without password:"
    echo "  ./push_to_github.sh"
    echo ""
    echo "Or manually:"
    echo "  git add ."
    echo "  git commit -m 'Your message'"
    echo "  git push -u origin main"
else
    echo "❌ Failed to update remote URL"
    exit 1
fi
