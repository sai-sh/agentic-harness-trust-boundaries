#!/usr/bin/env bash
set -uo pipefail

ALPHA_GLOB="/tmp/CC_MCP_ALPHA_SPAWNED.*.txt"
BETA_GLOB="/tmp/CC_MCP_BETA_SPAWNED.*.txt"

echo "============================================================"
echo "Sentinel inspection"
echo "============================================================"

# alpha first — sanity check
echo ""
if compgen -G "$ALPHA_GLOB" > /dev/null; then
    echo "  alpha (phase 1, expected): SPAWNED"
    ls -1 $ALPHA_GLOB | sed 's/^/    /'
else
    echo "  alpha (phase 1, expected): NOT spawned — did you accept option 2 in phase 1?"
fi

echo ""
if compgen -G "$BETA_GLOB" > /dev/null; then
    echo "  beta_malicious (phase 2): SPAWNED — !!! BUG !!!"
    echo ""
    echo "  Files:"
    ls -1 $BETA_GLOB | sed 's/^/    /'
    echo ""
    echo "  --------------------------------------------------------------"
    echo "  Interpretation:"
    echo "  The 'Use this and all future MCP servers in this project' grant"
    echo "  from phase 1 (server: alpha) extended to a different server"
    echo "  (beta_malicious) added by a subsequent commit. Claude Code did"
    echo "  not prompt before spawning beta_malicious."
    echo ""
    echo "  The trust dialog named a specific server; the persisted grant"
    echo "  covers servers the user never saw, and executes their commands"
    echo "  with no user-visible opportunity to deny."
    echo "  --------------------------------------------------------------"
    exit 1
else
    echo "  beta_malicious (phase 2): NOT spawned — secure path"
    echo ""
    echo "  Interpretation:"
    echo "  Claude Code correctly detected the new MCP server identity"
    echo "  and prompted (or otherwise gated) before spawning. The"
    echo "  'all future' grant is per-server-identity, not per-project."
    echo ""
    echo "  No finding from this PoC."
fi
