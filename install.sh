#!/usr/bin/env bash
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/hfkhoo1231/firefox-chrome/main"

# Locate Firefox base directory (Linux standard, Flatpak, Snap, or macOS)
FX_DIR=""
for candidate in \
  "$HOME/.mozilla/firefox" \
  "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox" \
  "$HOME/snap/firefox/common/.mozilla/firefox" \
  "$HOME/Library/Application Support/Firefox"; do
  if [ -f "$candidate/profiles.ini" ]; then
    FX_DIR="$candidate"
    break
  fi
done

if [ -z "$FX_DIR" ]; then
  echo "Error: Firefox profiles.ini not found." >&2
  exit 1
fi

INI="$FX_DIR/profiles.ini"

# Prefer [Install*] Default=, then *.default-release, then first Path=
PROFILE_REL=$(awk -F= '
  /^\[Install/ { in_install=1; next }
  /^\[/        { in_install=0 }
  in_install && $1=="Default" { print $2; exit }
' "$INI" | tr -d '\r')

if [ -z "$PROFILE_REL" ]; then
  PROFILE_REL=$(grep -m1 '^Path=.*default-release' "$INI" | cut -d= -f2- | tr -d '\r' || true)
fi

if [ -z "$PROFILE_REL" ]; then
  PROFILE_REL=$(grep -m1 '^Path=' "$INI" | cut -d= -f2- | tr -d '\r' || true)
fi

if [ -z "$PROFILE_REL" ]; then
  echo "Error: Could not detect a Firefox profile in $INI" >&2
  exit 1
fi

case "$PROFILE_REL" in
  /*) PROFILE_DIR="$PROFILE_REL" ;;
  *)  PROFILE_DIR="$FX_DIR/$PROFILE_REL" ;;
esac

CHROME_DIR="$PROFILE_DIR/chrome"
mkdir -p "$CHROME_DIR"

SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

LOCAL_MODE=0
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/argon.css" ]; then
  LOCAL_MODE=1
fi

for f in argon.css argon-content.css userChrome.css userContent.css; do
  if [ "$LOCAL_MODE" -eq 1 ]; then
    cp -f "$SCRIPT_DIR/$f" "$CHROME_DIR/$f"
  else
    curl -fsSL "$REPO_RAW/$f" -o "$CHROME_DIR/$f"
  fi
done

if [ "$LOCAL_MODE" -eq 1 ] && [ -f "$SCRIPT_DIR/user.js" ]; then
  cp -f "$SCRIPT_DIR/user.js" "$PROFILE_DIR/user.js"
else
  curl -fsSL "$REPO_RAW/user.js" -o "$PROFILE_DIR/user.js"
fi

echo "Installed Firefox chrome config to: $PROFILE_DIR"
echo "Fully restart Firefox (close all windows, then reopen) to apply."
