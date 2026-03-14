#!/bin/bash
# Install dcc — Docker Claude Code
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Create workspace
mkdir -p "$HOME/ClaudeCode"

# Ensure .claude.json exists (Claude Code may expect it)
touch "$HOME/.claude.json" 2>/dev/null || true

# Link dcc to PATH
INSTALL_DIR="$HOME/.local/bin"
mkdir -p "$INSTALL_DIR"
chmod +x "$SCRIPT_DIR/dcc"
ln -sf "$SCRIPT_DIR/dcc" "$INSTALL_DIR/dcc"

# Check PATH
if ! echo "$PATH" | tr ':' '\n' | grep -q "$INSTALL_DIR"; then
  echo ""
  echo "Add to your shell profile (~/.zshrc or ~/.bashrc):"
  echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
  echo ""
fi

# Build Docker image
echo "Building dcc image..."
docker build -t dcc:latest "$SCRIPT_DIR"

echo ""
echo "Installed! Next steps:"
echo ""
echo "  1. Add credentials:"
echo "     echo 'ANTHROPIC_API_KEY=sk-ant-...' > $SCRIPT_DIR/.env"
echo "     # or"
echo "     echo 'CLAUDE_CODE_OAUTH_TOKEN=...' > $SCRIPT_DIR/.env"
echo ""
echo "  2. Run:"
echo "     dcc"
echo ""
