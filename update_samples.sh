#!/bin/bash

# This script automates updating your Strudel samples on GitHub,
# correctly handling nested directories.

set -e # Exit immediately if a command exits with a non-zero status.

# Navigate to the script's directory to ensure paths are correct.
cd "$(dirname "$0")"

echo "Scanning for all sample directories (including nested)..."

# Create the strudel.json file.
# We find all directories containing audio files, then build the JSON.
{
  echo "{"
  # 1. Find all audio files (.wav, .ogg, .mp3).
  # 2. Get their directory name.
  # 3. Get unique directory names and sort them.
  # 4. Process each directory to build a JSON entry.
  find . -type f \( -name "*.wav" -o -name "*.ogg" -o -name "*.mp3" \) | sed 's|/[^/]*$||' | sort -u | uniq | sed 's/^\.\///' | (
    FIRST=true
    while read -r dir;
    do
      # Skip empty lines or the root directory "."
      if [ -z "$dir" ] || [ "$dir" == "." ]; then
        continue
      fi

      # Create the key by replacing slashes with underscores
      KEY=$(echo "$dir" | tr '/' '_')

      if [ "$FIRST" = true ]; then
        FIRST=false
      else
        echo ","
      fi
      # Print the JSON entry line, e.g., "  "villeine_vocals": "villeine/vocals""
      printf "  \"%s\": \"%s\"" "$KEY" "$dir"
    done
  )
  echo
  echo "}"
} > strudel.json

echo "Successfully generated new strudel.json:"
cat strudel.json # Show the user the generated file for confirmation

# --- Git Commands ---

echo "Adding all changes to Git..."
git add .

# Use the first argument to this script as the commit message.
COMMIT_MESSAGE=${1:-"Update audio samples and regenerate json"}
echo "Committing changes with message: '$COMMIT_MESSAGE'"
# Use --allow-empty in case only the json changed but git thinks nothing did
git commit --allow-empty -m "$COMMIT_MESSAGE"

echo "Pushing updates to GitHub..."
git push origin main

echo "✅ Done! Your samples are updated on GitHub."