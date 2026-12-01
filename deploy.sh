#!/bin/bash
# Wortopia deployment script for GitHub Pages

set -e

echo "Building Wortopia for GitHub Pages deployment..."

# Create docs directory (GitHub Pages default)
mkdir -p docs

# Copy game files to docs
cp game/index.html docs/
cp -r game/assets docs/

echo "Verifying files..."
ls -la docs/

echo "Build complete!"
echo "GitHub Pages will serve from: https://arjunselvakumar93.github.io/Wortopia/"
