#!/bin/bash
# Installs the `ipad` command by linking ~/.local/bin/ipad to this repo's
# bin/ipad, so `git pull` here updates it. Safe to run again.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"
TARGET="$BIN/ipad"

chmod +x "$REPO/bin/ipad"
mkdir -p "$BIN"

if [ -e "$TARGET" ] && [ ! -L "$TARGET" ]; then
  mv "$TARGET" "$TARGET.bak"
  echo "Moved the existing $TARGET to $TARGET.bak"
fi
ln -sfn "$REPO/bin/ipad" "$TARGET"
echo "Linked $TARGET -> $REPO/bin/ipad"

case ":$PATH:" in
  *":$BIN:"*) ;;
  *)
    RC="$HOME/.zshrc"
    [ "${SHELL##*/}" = bash ] && RC="$HOME/.bash_profile"
    if ! grep -q 'HOME/.local/bin' "$RC" 2>/dev/null; then
      printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$RC"
      echo "Added ~/.local/bin to PATH in $RC. Open a new terminal (or: source $RC)."
    fi
    ;;
esac

echo "Done. Next: ipad doctor"
