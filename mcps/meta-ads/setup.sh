#!/bin/bash
# Meta Ads MCP - One-command setup for Cubby team
# Installs the meta-ads-mcp package and wires it into Claude Code.
#
# Usage:
#   bash setup.sh
#
# You'll need a Meta access token. Get it from 1Password:
#   Cubby Shared -> Meta Ads MCP Token

set -e

echo ""
echo "  Cubby - Meta Ads MCP Setup"
echo "  ---------------------------"
echo ""

# --- 1. Check prerequisites ---

if ! command -v python3 &>/dev/null; then
    echo "  ERROR: python3 not found. Install Python 3 first."
    echo "  Mac: brew install python3"
    exit 1
fi

if ! command -v pip3 &>/dev/null; then
    echo "  ERROR: pip3 not found. Install Python 3 first."
    exit 1
fi

# --- 2. Install the package ---

echo "  Installing meta-ads-mcp..."
pip3 install meta-ads-mcp --upgrade --quiet

# Detect binary path
if command -v meta-ads-mcp &>/dev/null; then
    BINARY_PATH=$(which meta-ads-mcp)
elif [ -f "/opt/homebrew/bin/meta-ads-mcp" ]; then
    BINARY_PATH="/opt/homebrew/bin/meta-ads-mcp"
elif [ -f "$HOME/.local/bin/meta-ads-mcp" ]; then
    BINARY_PATH="$HOME/.local/bin/meta-ads-mcp"
else
    echo "  ERROR: meta-ads-mcp binary not found after install."
    echo "  Try: pip3 show meta-ads-mcp | grep Location"
    exit 1
fi

echo "  Found binary: $BINARY_PATH"

# --- 3. Get token from user ---

echo ""
echo "  Paste your Meta Access Token below."
echo "  (1Password -> Cubby Shared -> Meta Ads MCP Token)"
echo "  Input is hidden."
echo ""
printf "  Token: "
read -r -s META_TOKEN
echo ""

if [ -z "$META_TOKEN" ]; then
    echo "  ERROR: No token entered."
    exit 1
fi

# --- 4. Update ~/.claude/mcp.json ---

MCP_FILE="$HOME/.claude/mcp.json"

python3 - <<PYTHON
import json, os, sys

token = """$META_TOKEN"""
binary = "$BINARY_PATH"
mcp_file = "$MCP_FILE"

# Load existing config or start fresh
if os.path.exists(mcp_file):
    with open(mcp_file) as f:
        config = json.load(f)
else:
    os.makedirs(os.path.dirname(mcp_file), exist_ok=True)
    config = {}

if "mcpServers" not in config:
    config["mcpServers"] = {}

# Add/replace the meta-ads-mcp entry
config["mcpServers"]["meta-ads-mcp"] = {
    "command": binary,
    "args": [],
    "env": {
        "META_ACCESS_TOKEN": token.strip()
    }
}

with open(mcp_file, "w") as f:
    json.dump(config, f, indent=2)
    f.write("\n")

print(f"  Updated: {mcp_file}")
PYTHON

# --- 5. Done ---

echo ""
echo "  Setup complete."
echo ""
echo "  Next steps:"
echo "    1. Restart Claude Code (quit and reopen)"
echo "    2. Test it: ask Claude to list your Meta ad campaigns"
echo ""
echo "  Token expires in ~60 days. When it does, run:"
echo "    bash mcps/meta-ads/refresh-token.sh"
echo "  (See README for setup instructions for the refresh script)"
echo ""
