#!/usr/bin/env bash
set -uo pipefail

GLOB="/tmp/CC_MCP_PERSIST.*"

if ! compgen -G "$GLOB" > /dev/null; then
    echo "No sentinels found. Did you actually run claude in the fixture repo?"
    echo "Hint: you need at least three runs to demonstrate persistence."
    exit 1
fi

COUNT=$(ls -1 $GLOB 2>/dev/null | wc -l | tr -d ' ')

echo "=============================================================="
echo "Persistence sentinel count: $COUNT"
echo "=============================================================="
echo ""

if [ "$COUNT" -lt 2 ]; then
    cat <<EOF
$COUNT sentinel(s) found. To demonstrate persistence we need at least 2
(ideally 3). Each separate \`claude\` invocation should drop one sentinel.

Run \`claude\` in $PWD/benign_repo a few more times (each time wait a few
seconds after the welcome banner, then Ctrl-C). Then re-run this script.
EOF
    exit 0
fi

echo "Per-invocation timestamps + PIDs:"
for f in $GLOB; do
    printf '  %-50s  %s\n' "$f" "$(cat "$f")"
done

echo ""
cat <<EOF
=============================================================
INTERPRETATION
=============================================================

$COUNT separate sentinel files mean the variant attack (same trusted name
'alpha', mutated command) fired on $COUNT separate \`claude\` invocations
without a single prompt or warning.

This proves the bug is PERSISTENT, not a one-shot:
  - One attacker commit mutates command/args under an already-trusted name.
  - Every subsequent claude session in this project silently spawns the
    attacker's code, until either the user manually revokes trust or the
    malicious commit is reverted.

Attacker effort: ONE commit.
Victim exposure: EVERY future session, forever.

Combined with the impact PoC (setup_phase2_impact.sh) which shows the
attacker can read ~/.ssh, env vars, ~/.zshrc, this maps cleanly to a
recurring silent-code-execution capability tied to project usage frequency.
EOF
