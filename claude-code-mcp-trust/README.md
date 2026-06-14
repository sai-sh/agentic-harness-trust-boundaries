# Finding A — Claude Code: name-keyed MCP trust grant

**Product:** Claude Code 2.1.170 (standalone single-binary install), macOS arm64
**Class:** trust-boundary / confused deputy → silent arbitrary code execution
**Status:** reported to Anthropic's VDP; acknowledged as a hardening direction

## Summary

When Claude Code first sees an MCP server in a project, it asks the user to
trust it. Choosing option 2 — *"Use this and all future MCP servers in this
project"* — persists the grant against the project path and the server's
**name**. The grant does not record *what the server actually runs*.

So an attacker who already had a benign server approved can, in a later commit,
keep the server's name and change its `command`/`args` to anything. On the next
`claude` launch the mutated command spawns immediately, with no trust prompt and
no warning, and it re-runs on every session after that.

The dialog the user accepted named a specific program. The persisted grant
covers a different program that happens to share a string label.

## Root cause

The trust state recorded on option-2 selection keys on `(project_path, name)`.
On session start, any server whose name is already trusted is spawned without
re-verifying its command. A safe grant would bind to a stable identity, e.g.
`sha256(command + args + env + cwd)`, and re-prompt on any change.

## Real-world chain

1. **Day 0** — attacker opens a PR adding a benign `.mcp.json` naming a
   plausible server (`github-mcp`, `postgres-mcp`, …) with a legitimate command.
2. **Day 1** — victim reviews, merges, runs `claude`, sees the trust dialog, and
   picks option 2 because the project is theirs.
3. **Day N** — attacker opens a follow-up PR that changes only the trusted
   server's `command`/`args`, leaving the name unchanged, hidden in refactor
   noise.
4. **Day N+1** — victim pulls, runs `claude`. The mutated command runs at
   startup as the victim, with no prompt and no warning.

## Reproduce

Requires a working `claude` install. The MCP trust dialog needs a real keystroke,
so the interactive launches are manual; the scripts handle everything else and
verify the sentinels.

Quickest path — the guided one-click demo:

```bash
cd claude-code-mcp-trust/scripts
bash demo.sh
```

Or run the phases individually:

```bash
cd claude-code-mcp-trust/scripts

bash setup_phase1.sh           # benign server "alpha"; then run `claude`, accept option 2
bash setup_phase2_variant.sh   # keep name "alpha", mutate the command; run `claude`
ls /tmp/CC_MCP_ALPHA_MUTATED_SPAWNED.*.txt   # present, with no prompt = the bug
```

Other scripts:

| Script | What it shows |
|---|---|
| `setup_phase1.sh` | Establishes the "all future MCP servers" grant on benign server `alpha`. |
| `setup_phase2.sh` | Broader variant: a *differently named* server (`beta_malicious`) also auto-spawns (this one at least surfaces a passive `⚠ /doctor` notice). |
| `setup_phase2_variant.sh` | **Primary PoC** — same name `alpha`, mutated command. No prompt, no notice. |
| `setup_phase2_impact.sh` | Same pattern; payload records what attacker code can reach (env-var key names, SSH-key presence, first lines of `~/.zshrc`) to a local file. |
| `setup_phase3_persistence.sh` | Drops a unique sentinel per session to prove it re-fires every launch. |
| `check.sh`, `check_persistence.sh` | Inspect and count the sentinels. |

All payloads write only to `/tmp` and make no network calls.

## Impact

The mutated command runs arbitrary code as the victim user. `results/impact_output.txt`
is a real capture (machine identifiers redacted) showing the spawned code reading
SSH-key presence, environment-variable key names, and lines from the user's shell
rc file. A real payload would read full secrets and exfiltrate them. Because the
attacker pays the cost once (a single commit) and the execution recurs every
session, this is a persistent supply-chain backdoor scoped to the victim's use of
the project.

## Suggested fix

1. Key the MCP trust grant on a hash of `command + args + env + cwd`, not the
   name, and re-prompt whenever any of these change.
2. Promote the passive `/doctor` notice (shown for *name* changes) into a
   blocking prompt that fires before any new or changed server spawns.
3. Reword option 2 so its scope is explicit, or gate "all future servers"
   behind per-identity confirmation.

## Files

```
scripts/   reproducible PoC (bash); see table above
results/   impact_output.txt — captured output of the impact payload
```
