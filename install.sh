#!/bin/bash
# Install dcc — Docker Claude Code
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/abnerCrack/dcc/main/install.sh | bash
#   or: git clone ... && ./install.sh
set -e

REPO="abnerCrack/dcc"
BRANCH="main"
BASE_URL="https://raw.githubusercontent.com/$REPO/$BRANCH"
DCC_DIR="$HOME/.dcc"
BIN_DIR="$HOME/.local/bin"

FILES="Dockerfile entrypoint.sh dcc"

echo "Installing dcc — Docker Claude Code"
echo ""

# --- Download files from GitHub ---
mkdir -p "$DCC_DIR"

for f in $FILES; do
  if [ -f "$DCC_DIR/$f" ] && [ -d "$DCC_DIR/.git" ]; then
    # Already cloned via git, skip download
    continue
  fi
  echo "  Downloading $f..."
  curl -fsSL "$BASE_URL/$f" -o "$DCC_DIR/$f"
done

chmod +x "$DCC_DIR/dcc" "$DCC_DIR/entrypoint.sh"

# --- Link to PATH ---
mkdir -p "$BIN_DIR"
ln -sf "$DCC_DIR/dcc" "$BIN_DIR/dcc"

# --- Create workspace ---
mkdir -p "$HOME/ClaudeCode"
touch "$HOME/.claude.json" 2>/dev/null || true

# --- Check PATH ---
if ! echo "$PATH" | tr ':' '\n' | grep -q "$BIN_DIR"; then
  SHELL_RC="$HOME/.bashrc"
  [ -n "$ZSH_VERSION" ] || [ -f "$HOME/.zshrc" ] && SHELL_RC="$HOME/.zshrc"
  echo ""
  echo "  Add to $SHELL_RC:"
  echo "    export PATH=\"$BIN_DIR:\$PATH\""
  echo ""
fi

# --- Build Docker image ---
echo "  Building dcc image..."
docker build -t dcc:latest "$DCC_DIR"

echo ""
echo "Done! Next steps:"
echo ""
if [ ! -f "$DCC_DIR/.env" ]; then
  echo "  1. Add credentials:"
  echo "     echo 'ANTHROPIC_API_KEY=sk-ant-...' > $DCC_DIR/.env"
  echo "     # or"
  echo "     echo 'CLAUDE_CODE_OAUTH_TOKEN=...' > $DCC_DIR/.env"
  echo ""
  echo "  2. Run:"
  echo "     dcc"
else
  echo "  Run:"
  echo "    dcc"
fi
echo ""
