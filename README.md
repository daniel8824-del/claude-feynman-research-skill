# Claude Feynman Research Skill

> Feynman CLI installation notes + Daniel's Claude Code research skill package.

This repository has two layers:

1. **Feynman CLI setup** — install the upstream `getcompanion-ai/feynman` research CLI and connect it through ChatGPT/Codex OAuth.
2. **Claude Code skill package** — a Claude Code wrapper that ports the Feynman research workflow into `skills/feynman`, with four custom agents and optional vault handoff.

Original project: <https://github.com/getcompanion-ai/feynman>
Live catalog page: <https://daniel8824-del.github.io/claude-feynman-research-skill/>

---

## Feynman CLI Install

### macOS / Linux

```bash
curl -fsSL https://feynman.is/install | bash
```

### Windows PowerShell

```powershell
irm https://feynman.is/install.ps1 | iex
```

### Node/npm alternative

Use this if Node is already installed and you prefer an npm global package:

```bash
npm install -g @companion-ai/feynman
```

Current package metadata requires Node `>=20.19.0 <25`.

### Verify

```bash
feynman --version
feynman setup
feynman doctor
feynman status
```

---

## ChatGPT / Codex OAuth

Use the `openai-codex` provider when you want ChatGPT/Codex subscription OAuth instead of an OpenAI Platform API key.

```bash
feynman model login openai-codex
feynman model set openai-codex/gpt-5.4
feynman model list
feynman status
```

If the browser callback cannot be captured automatically, Feynman asks for:

```text
Paste redirect URL or auth code
```

Paste the full callback URL from the browser:

```text
http://localhost:1455/auth/callback?code=...&state=...
```

or paste only the `code` value. The full redirect URL is usually safest.

### GPT-5.5 status

As checked on 2026-04-29:

- Feynman CLI `0.2.40` exposes `openai-codex/gpt-5.4` as current/recommended.
- Upstream Pi packages `@mariozechner/pi-ai@0.70.6` and `@mariozechner/pi-coding-agent@0.70.6` include `gpt-5.5` in the model catalog.
- Keep docs and commands on `openai-codex/gpt-5.4` until Feynman publishes a release that exposes `openai-codex/gpt-5.5`.

---

## Claude Code Skill Install

Copy the skill and agents into Claude Code:

```bash
mkdir -p ~/.claude/skills ~/.claude/agents
cp -R skills/feynman ~/.claude/skills/
cp agents/feynman-*.md ~/.claude/agents/
```

Then start a new Claude Code session and use:

```text
/feynman literature-review <topic>
/feynman deep-research <topic>
/feynman paper-writing <topic>
/feynman peer-review <artifact>
/feynman cli-handoff <subcmd>
```

---

## Package Contents

```text
skills/feynman/
  SKILL.md
  SKIPPED.md
  refs/
    literature-review.md
    deep-research.md
    paper-writing.md
    peer-review.md
    source-comparison.md
    paper-code-audit.md
    alpha-research.md
    summarize.md
    replicate.md
    autoresearch.md
    watch.md
    jobs.md
    eli5.md
    visualization.md
    cli-handoff.md
  bin/
    feynman-to-vault.sh

agents/
  feynman-researcher.md
  feynman-writer.md
  feynman-verifier.md
  feynman-reviewer.md
```

The skill preserves Feynman's research posture:

- URL-grounded evidence
- no fabricated sources
- no unread-content extrapolation
- explicit blocked/unverified states
- verifier gate before final claims
- provenance sidecar for figures, numbers, tables, and benchmarks

---

## Optional Vault Handoff

`skills/feynman/bin/feynman-to-vault.sh` copies Feynman CLI markdown outputs and figures into a local vault folder.

Set the target folder first:

```bash
export FEYNMAN_VAULT_DIR="/path/to/your/vault/10_Raw/07_Scholar"
```

Then run:

```bash
~/.claude/skills/feynman/bin/feynman-to-vault.sh <md_path> <slug>
```

The script handles mechanical copying and figure relinking. Claude should still add frontmatter, callouts, and provenance notes after the copy.

---

## Attribution

This package ports and adapts concepts, prompts, and workflow structure from:

- `getcompanion-ai/feynman` — <https://github.com/getcompanion-ai/feynman>
- `@mariozechner/pi-ai` / `@mariozechner/pi-coding-agent`

Feynman is MIT licensed. See [attribution.md](attribution.md) for details.
