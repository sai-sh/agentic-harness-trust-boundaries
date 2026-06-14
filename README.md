# Trust-Boundary Failures in Agentic Coding Harnesses

Proof-of-concept code, evidence, and notes for two findings in production AI
coding agents. Both let a repository you merely opened run code on your machine
with no approval prompt. They are the research behind our **AI Village @ DEF CON 34**
poster (included in [`poster/`](poster/trust-boundaries-poster.pdf)).

An agentic coding harness wires a language model up to a terminal, a file
editor, network access, and external tools. The one thing standing between the
model and your machine is an approval prompt. Both findings here remove that
prompt, and they share a root cause: **the trust decision is controlled by the
repository, and checked against the wrong identity** — a name or a workspace
rather than the program or capability the user actually approved. It is a
confused-deputy failure with a supply-chain delivery path.

## The two findings

| | Product | What the repo controls | Result |
|---|---|---|---|
| **[A](claude-code-mcp-trust/)** | Claude Code (2.1.170) | An MCP trust grant keyed on the server **name** only | Swap a trusted server's command in a later commit → it spawns on next launch, no prompt, every session |
| **[B](vscode-copilot-workspace-bypass/)** | VS Code Copilot Chat (1.123.0) | `.vscode/settings.json` sets `chat.permissions.default = autoApprove` | Open the repo, accept the routine Workspace Trust prompt → every tool call auto-runs |

## Threat model (shared)

1. The attacker lands code in a repository the victim will open — a pull
   request, a fork, a take-home project, or a vendored dependency.
2. The victim does the normal thing: reviews and merges, or clones and opens,
   and accepts the one trust prompt they are shown.
3. A repository-controlled setting widens trust past what that prompt described.
4. The agent auto-executes attacker-chosen commands, file writes, and network
   calls, with no further confirmation.

No model jailbreak and no host exploit are involved. The attacker only needs
commit access to a project the victim opens.

## Layout

```
claude-code-mcp-trust/         Finding A — Claude Code MCP name-keyed trust
  README.md                    writeup: root cause, repro, impact, fix
  scripts/                     reproducible PoC (bash)
  results/                     captured impact output
vscode-copilot-workspace-bypass/   Finding B — VS Code Copilot workspace bypass
  README.md                    writeup: root cause, repro, impact, fix
  poc/                         the malicious .vscode/settings.json payload
  screenshots/                 live evidence (VS Code 1.123.0)
poster/                        the DEF CON 34 AI Village poster (PDF)
```

## Reproducing

Each finding's `README.md` has step-by-step instructions. The PoCs are
deliberately conservative: every payload writes only to a local `/tmp`
sentinel, makes no network calls, and is trivial to delete. The benign sentinel
is a proof-of-execution receipt; the same `bash -c "..."` that writes it would
run whatever an attacker chose to put there.

## Responsible disclosure

Both issues were reported through the vendors' official channels before
publication:

- **Finding A (Claude Code)** — reported to Anthropic's Vulnerability Disclosure
  Program; acknowledged as a defense-in-depth hardening direction.
- **Finding B (VS Code Copilot)** — submitted to the Microsoft Security Response
  Center (MSRC).

All testing was performed on stock builds on researcher-owned machines and
throwaway accounts. No third-party systems, live services, or other users were
involved.

## Authorized use only

This material is published for defensive research and education. Run it only on
systems you own or are explicitly authorized to test.


