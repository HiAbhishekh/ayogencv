#!/bin/bash
cd /Users/abhishekwasekar/Documents/ayovendor
git add .
git commit -m "Update code: $(date '+%Y-%m-%d %H:%M:%S')"
git push -u origin main
echo "✅ Code pushed successfully!"
