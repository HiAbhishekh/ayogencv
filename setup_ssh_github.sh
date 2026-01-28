#!/bin/bash

# Script to set up SSH authentication for GitHub

echo "=== GitHub SSH Authentication Setup ==="
echo ""

# Check if SSH key already exists
SSH_KEY_PATH="$HOME/.ssh/id_ed25519"
SSH_KEY_PUB="$HOME/.ssh/id_ed25519.pub"

if [ -f "$SSH_KEY_PUB" ]; then
    echo "✅ SSH key already exists!"
    echo ""
    echo "Your public SSH key is:"
    echo "----------------------------------------"
    cat "$SSH_KEY_PUB"
    echo "----------------------------------------"
    echo ""
    echo "Copy the key above and add it to GitHub:"
    echo "1. Go to: https://github.com/settings/keys"
    echo "2. Click 'New SSH key'"
    echo "3. Paste the key above"
    echo "4. Click 'Add SSH key'"
    echo ""
    read -p "Have you added the SSH key to GitHub? (y/n): " answer
    if [ "$answer" != "y" ] && [ "$answer" != "Y" ]; then
        echo "Please add the SSH key to GitHub first, then run this script again."
        exit 1
    fi
else
    echo "Generating new SSH key..."
    echo ""
    read -p "Enter your GitHub email (or press Enter to use default): " email
    
    if [ -z "$email" ]; then
        email="HiAbhishekh@users.noreply.github.com"
    fi
    
    echo ""
    echo "Generating SSH key for: $email"
    echo "Press Enter when prompted for passphrase (or set one for extra security)"
    echo ""
    
    ssh-keygen -t ed25519 -C "$email" -f "$SSH_KEY_PATH" -N ""
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "✅ SSH key generated successfully!"
        echo ""
        echo "Your public SSH key is:"
        echo "----------------------------------------"
        cat "$SSH_KEY_PUB"
        echo "----------------------------------------"
        echo ""
        echo "Copy the key above and add it to GitHub:"
        echo "1. Go to: https://github.com/settings/keys"
        echo "2. Click 'New SSH key'"
        echo "3. Title: ayovendor-push (or any name you like)"
        echo "4. Paste the key above"
        echo "5. Click 'Add SSH key'"
        echo ""
        read -p "Have you added the SSH key to GitHub? (y/n): " answer
        if [ "$answer" != "y" ] && [ "$answer" != "Y" ]; then
            echo "Please add the SSH key to GitHub first, then run this script again."
            exit 1
        fi
    else
        echo "❌ Failed to generate SSH key"
        exit 1
    fi
fi

# Start SSH agent and add key
echo ""
echo "Adding SSH key to SSH agent..."
eval "$(ssh-agent -s)" > /dev/null 2>&1

# Check if key is already added
if ssh-add -l | grep -q "$SSH_KEY_PATH"; then
    echo "✅ SSH key already in agent"
else
    ssh-add "$SSH_KEY_PATH"
    if [ $? -eq 0 ]; then
        echo "✅ SSH key added to agent"
    else
        echo "⚠️  Could not add key to agent (might need manual setup)"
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
    echo "Testing SSH connection..."
    ssh -T git@github.com 2>&1 | head -3
    
    echo ""
    echo "✅ Setup complete!"
    echo ""
    echo "Now you can push without password:"
    echo "  ./push_to_github.sh"
    echo "Or manually:"
    echo "  git push -u origin main"
else
    echo "❌ Failed to update remote URL"
    exit 1
fi
