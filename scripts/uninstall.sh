#!/usr/bin/env bash
# Quits Casement and removes it from ~/Applications.
# Turn off "Launch at login" in the panel first, or remove it in System Settings → General → Login Items.
set -euo pipefail
pkill -x Casement 2>/dev/null || true
rm -rf ~/Applications/Casement.app
echo "Uninstalled Casement. You can also remove it from Privacy & Security → Accessibility."
