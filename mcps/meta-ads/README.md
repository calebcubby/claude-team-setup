# Meta Ads MCP - Cubby Setup

Gives Claude Code direct access to Cubby's Meta Ads account. Ask Claude to pull campaign performance, analyze ad creative, check spend pacing, or run audits — all from the terminal.

Built on [meta-ads-mcp](https://github.com/pipeboard-co/meta-ads-mcp) by Pipeboard.

---

## Prerequisites

- Mac (Apple Silicon or Intel)
- Python 3 (`python3 --version` to check)
- Homebrew (`brew --version` to check)
- Claude Code installed

---

## Setup (one-time, ~2 min)

**Step 1 - Get the token**

Open 1Password and find: `Cubby Shared -> Meta Ads MCP Token`

Copy the token. It's a long string starting with `EAA...`

**Step 2 - Run the installer**

From this repo root:

```bash
bash mcps/meta-ads/setup.sh
```

The script will install the package and prompt you to paste the token. Input is hidden.

**Step 3 - Restart Claude Code**

Quit and reopen Claude Code. The MCP loads on startup.

**Step 4 - Test it**

In Claude Code, type:
```
List my active Meta ad campaigns with spend and CPA from the last 30 days
```

If you see campaign data, you're live.

---

## Token Expiration

The token lasts ~60 days. When it expires, Claude will return auth errors.

Whoever refreshes it (usually Caleb):

1. Add to your `~/.zshrc`:
   ```bash
   export META_APP_ID="your_app_id"
   export META_APP_SECRET="your_app_secret"
   ```
   Both are in 1Password: `Cubby Shared -> Meta Ads App Credentials`

2. Run:
   ```bash
   source ~/.zshrc
   bash mcps/meta-ads/refresh-token.sh
   ```

3. Update 1Password with the new token so teammates can re-run setup.sh

---

## Troubleshooting

**"meta-ads-mcp: command not found" after install**

Find where pip put the binary:
```bash
pip3 show meta-ads-mcp | grep Location
```
Then look in that directory's `../bin/` folder. Re-run `setup.sh` — it auto-detects the path.

**"Invalid OAuth access token" in Claude**

Token expired. Follow the refresh steps above.

**MCP not showing up in Claude**

Check that `~/.claude/mcp.json` has a `meta-ads-mcp` entry:
```bash
cat ~/.claude/mcp.json
```
If missing, re-run `setup.sh`. If present, restart Claude Code.

**Setup wrote the wrong binary path**

Edit `~/.claude/mcp.json` directly and update the `command` field to the correct binary path, then restart Claude Code.
