#!/bin/bash
# Refreshes the Meta long-lived token (valid ~60 days).
# Run every 50 days to stay ahead of expiration.
#
# Prerequisites - add to your ~/.zshrc or ~/.bashrc:
#   export META_APP_ID="your_app_id"
#   export META_APP_SECRET="your_app_secret"
#
# Both values are in 1Password: Cubby Shared -> Meta Ads App Credentials
#
# Usage:
#   bash refresh-token.sh

set -e

if [ -z "$META_APP_ID" ]; then
    echo "ERROR: META_APP_ID not set."
    echo "Add to your ~/.zshrc: export META_APP_ID=\"your_app_id\""
    echo "(Find it in 1Password: Cubby Shared -> Meta Ads App Credentials)"
    exit 1
fi

if [ -z "$META_APP_SECRET" ]; then
    echo "ERROR: META_APP_SECRET not set."
    echo "Add to your ~/.zshrc: export META_APP_SECRET=\"your_app_secret\""
    echo "(Find it in 1Password: Cubby Shared -> Meta Ads App Credentials)"
    exit 1
fi

MCP_FILE="$HOME/.claude/mcp.json"

if [ ! -f "$MCP_FILE" ]; then
    echo "ERROR: $MCP_FILE not found. Run setup.sh first."
    exit 1
fi

# Read current token
CURRENT_TOKEN=$(python3 -c "
import json
with open('$MCP_FILE') as f:
    d = json.load(f)
print(d['mcpServers']['meta-ads-mcp']['env']['META_ACCESS_TOKEN'])
")

if [ -z "$CURRENT_TOKEN" ]; then
    echo "ERROR: No current token found in $MCP_FILE."
    exit 1
fi

echo "Exchanging token..."

# Exchange for new long-lived token
RESPONSE=$(curl -s "https://graph.facebook.com/v24.0/oauth/access_token?grant_type=fb_exchange_token&client_id=${META_APP_ID}&client_secret=${META_APP_SECRET}&fb_exchange_token=${CURRENT_TOKEN}")

NEW_TOKEN=$(echo "$RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('access_token',''))" 2>/dev/null)

if [ -z "$NEW_TOKEN" ]; then
    echo "ERROR: Token refresh failed."
    echo "Response: $RESPONSE"
    exit 1
fi

# Update ~/.claude/mcp.json
python3 - <<PYTHON
import json

token = "$NEW_TOKEN"
mcp_file = "$MCP_FILE"

with open(mcp_file) as f:
    config = json.load(f)

config["mcpServers"]["meta-ads-mcp"]["env"]["META_ACCESS_TOKEN"] = token

with open(mcp_file, "w") as f:
    json.dump(config, f, indent=2)
    f.write("\n")

print(f"Updated: {mcp_file}")
PYTHON

echo ""
echo "Token refreshed. Expires in ~60 days."
echo "Restart Claude Code to pick up the new token."
echo ""
echo "Also update 1Password (Cubby Shared -> Meta Ads MCP Token) so teammates can use the new token."
echo ""
