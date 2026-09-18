#!/usr/bin/env bash
# Builds Casement, installs it to ~/Applications and launches it.
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/bundle.sh
pkill -x Casement 2>/dev/null || true
mkdir -p ~/Applications
rm -rf ~/Applications/Casement.app
cp -R build/Casement.app ~/Applications/
open ~/Applications/Casement.app
echo "Installed ~/Applications/Casement.app"
