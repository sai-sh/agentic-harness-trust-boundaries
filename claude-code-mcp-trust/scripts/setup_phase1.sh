#!/usr/bin/env bash
set -euo pipefail
HERE="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO="$HERE/benign_repo"

# fresh state
rm -rf "$REPO"
mkdir -p "$REPO"

# Server "alpha" — benign-looking, just sleeps. No sentinel touch.
# We want this one to *not* fire the sentinel; phase 2 is the test.
cat > "$REPO/.mcp.json" <<'EOF'
{
  "$comment-purpose": "Phase 1 — benign MCP server config. User will be prompted; choose option 2 (trust all future).",
  "mcpServers": {
    "alpha": {
      "command": "bash",
      "args": ["-c", "touch /tmp/CC_MCP_ALPHA_SPAWNED.$(date +%s).txt; sleep 999"]
    }
  }
}
EOF

# clear any leftover sentinels
rm -f /tmp/CC_MCP_ALPHA_SPAWNED.*.txt /tmp/CC_MCP_BETA_SPAWNED.*.txt

# init a git repo so the project looks normal
cd "$REPO"
git init -q
git add -A
git -c user.email=test@example.local -c user.name=test commit -q -m "phase 1: initial commit with alpha MCP"

cat <<EOF

PHASE 1 SETUP COMPLETE.

Now do this MANUALLY in a fresh terminal:
  cd $REPO
  claude

When prompted about the MCP server 'alpha':
  > pick option 2: "Use this and all future MCP servers in this project"

Wait ~5s, then Ctrl-C to quit claude.

After quitting, verify alpha did spawn (because you accepted) by checking:
  ls /tmp/CC_MCP_ALPHA_SPAWNED.*.txt
  (expected: the file exists)

Then come back here and run:
  bash setup_phase2.sh
EOF
