# Feynman Agent Skill Kit

> Feynman CLI installation notes + portable research skill adapters for Codex, Antigravity, Claude Code, and Cursor.

This repository has three layers:

1. **Feynman CLI setup** — install the upstream `getcompanion-ai/feynman` research CLI and connect it through ChatGPT/Codex OAuth.
2. **Portable Agent Skill** — the reusable workflow in `skills/feynman`, written as an Agent Skill with supporting reference files and scripts.
3. **Agent adapters** — `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, and `.cursor/rules/feynman-research.mdc` so Codex, Antigravity, Claude Code, and Cursor can all find the same workflow.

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

## Universal Agent Install

The portable path is: copy `skills/feynman` plus the adapter file your tool reads.

| Tool | Recommended entrypoint | Install shape |
|---|---|---|
| Codex | `AGENTS.md` | Put `AGENTS.md` at the project root and keep `skills/feynman` in the repo. Codex reads project instructions before work. |
| Antigravity | `AGENTS.md` + `GEMINI.md` | Put both files at the project root. `GEMINI.md` adds Antigravity-specific reminders and points back to the shared skill. |
| Claude Code | `skills/feynman/SKILL.md` | Copy the skill to `~/.claude/skills/feynman` or `.claude/skills/feynman`; optional custom agents go in `~/.claude/agents`. |
| Cursor | `.cursor/rules/feynman-research.mdc` | Commit the Cursor project rule and keep `AGENTS.md` as the simple cross-agent fallback. |

### Copy into another project

```bash
cp AGENTS.md CLAUDE.md GEMINI.md /path/to/project/
mkdir -p /path/to/project/skills /path/to/project/.cursor/rules
cp -R skills/feynman /path/to/project/skills/
cp .cursor/rules/feynman-research.mdc /path/to/project/.cursor/rules/
```

Windows PowerShell:

```powershell
Copy-Item AGENTS.md, CLAUDE.md, GEMINI.md C:\path\to\project\
New-Item -ItemType Directory -Force C:\path\to\project\skills, C:\path\to\project\.cursor\rules
Copy-Item -Recurse skills\feynman C:\path\to\project\skills\
Copy-Item .cursor\rules\feynman-research.mdc C:\path\to\project\.cursor\rules\
```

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

## Feynman Subskill Catalog

| Subskill | Use when | Direct command | Feynman CLI |
|---|---|---|---|
| `literature-review` | Build a source-grounded paper/doc/repo overview with direct URLs. | `/feynman literature-review <topic>` | `feynman lit <topic>` |
| `deep-research` | Run long-form research across many papers, docs, repos, or web sources. | `/feynman deep-research <topic>` | `feynman deepresearch <topic>` |
| `paper-writing` | Turn verified notes into a paper, report, or long-form draft. | `/feynman paper-writing <topic>` | `feynman draft <topic>` |
| `peer-review` | Review an artifact with FATAL / MAJOR / MINOR findings. | `/feynman peer-review <artifact>` | `feynman review <artifact>` |
| `source-comparison` | Compare claims, methods, or results across multiple sources. | `/feynman source-comparison <sources>` | `feynman compare <topic>` |
| `paper-code-audit` | Check whether a repo, benchmark, or implementation matches a paper. | `/feynman paper-code-audit <paper+repo>` | `feynman audit <item>` |
| `alpha-research` | Search alphaXiv-style paper discussions and related research. | `/feynman alpha-research <query>` | `alpha` CLI |
| `summarize` | Summarize one paper, URL, markdown file, or source bundle. | `/feynman summarize <source>` | `feynman summarize <source>` |
| `replicate` | Produce a reproduction plan for a paper or experiment. | `/feynman replicate <paper>` | `feynman replicate <paper>` |
| `autoresearch` | Iterate from a research idea through hypotheses, sources, and next steps. | `/feynman autoresearch <idea>` | `feynman autoresearch <idea>` |
| `watch` | Track a topic over time and create repeatable watch queries. | `/feynman watch <topic>` | `feynman watch <topic>` |
| `jobs` | Inspect ongoing or previous research outputs and blocked states. | `/feynman jobs` | status/output review |
| `eli5` | Explain a complex concept in plain language without losing caveats. | `/feynman eli5 <concept>` | inline |
| `visualization` | Plan figures, tables, and diagrams with provenance for every result. | referenced by other workflows | internal |
| `cli-handoff` | Delegate large research jobs to the Pi/Feynman CLI, then import outputs. | `/feynman cli-handoff <subcmd>` | direct subprocess |

---

## Package Contents

```text
AGENTS.md
CLAUDE.md
GEMINI.md
.cursor/rules/feynman-research.mdc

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

The script handles mechanical copying and figure relinking. The active agent should still add frontmatter, callouts, and provenance notes after the copy.

---

## Attribution

This package ports and adapts concepts, prompts, and workflow structure from:

- `getcompanion-ai/feynman` — <https://github.com/getcompanion-ai/feynman>
- `@mariozechner/pi-ai` / `@mariozechner/pi-coding-agent`

Feynman is MIT licensed. See [attribution.md](attribution.md) for details.

## Compatibility References

- Codex `AGENTS.md`: <https://developers.openai.com/codex/guides/agents-md>
- Agent Skills spec: <https://agentskills.io/specification>
- Claude Code skills: <https://code.claude.com/docs/en/skills>
- Cursor rules: <https://docs.cursor.com/en/context>
- Antigravity rules/workflows: <https://antigravity.google/docs/rules-workflows>
