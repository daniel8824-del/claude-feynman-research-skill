# Feynman Agent Instructions

## Purpose

This repository packages a portable Feynman research workflow for coding agents. Use it when the user asks for academic research, paper review, source-grounded summaries, citation checks, paper/code audits, alphaXiv-style research, or Feynman CLI handoff.

## Entry Point

Before doing Feynman-style research work, read:

1. `skills/feynman/SKILL.md`
2. The relevant `skills/feynman/refs/<workflow>.md` file
3. `skills/feynman/refs/cli-handoff.md` when the task is large enough to delegate to the Feynman CLI

The skill is the source of truth. This file is only the cross-agent adapter for Codex, Antigravity, Cursor, and other agents that read `AGENTS.md`.

## Core Rules

- URL or it did not happen: claims need directly accessible sources.
- Never fabricate papers, repos, benchmarks, citations, or command results.
- Do not extrapolate from unread content. Label anything inferred, blocked, or unverified.
- Preserve caveats, disagreements, and negative results.
- Run a verifier pass before presenting final claims.
- For numbers, tables, figures, and benchmarks, keep provenance back to a URL, artifact path, or command output.
- Prefer one durable final Markdown artifact unless the user asks for multiple files.

## Feynman CLI

Install Feynman first if CLI handoff is needed:

```bash
curl -fsSL https://feynman.is/install | bash
```

Windows PowerShell:

```powershell
irm https://feynman.is/install.ps1 | iex
```

npm alternative:

```bash
npm install -g @companion-ai/feynman
```

Use ChatGPT/Codex subscription OAuth through the `openai-codex` provider:

```bash
feynman model login openai-codex
feynman model set openai-codex/gpt-5.4
feynman model list
feynman status
```

If prompted for a redirect URL or auth code, paste the full callback URL:

```text
http://localhost:1455/auth/callback?code=...&state=...
```

## Workflow Map

| Need | Read | CLI |
|---|---|---|
| Literature review | `refs/literature-review.md` | `feynman lit` |
| Deep research | `refs/deep-research.md` | `feynman deepresearch` |
| Paper draft | `refs/paper-writing.md` | `feynman draft` |
| Peer review | `refs/peer-review.md` | `feynman review` |
| Source comparison | `refs/source-comparison.md` | `feynman compare` |
| Paper/code audit | `refs/paper-code-audit.md` | `feynman audit` |
| Summarize source | `refs/summarize.md` | `feynman summarize` |
| Replication plan | `refs/replicate.md` | `feynman replicate` |
| Iterative research | `refs/autoresearch.md` | `feynman autoresearch` |
| Topic watch | `refs/watch.md` | `feynman watch` |
| Plain-language explanation | `refs/eli5.md` | inline |
| Figure/table planning | `refs/visualization.md` | internal |

## Verification

Before saying work is complete, verify the actual files or outputs involved:

- Use `rg`, `git diff`, `stat`, or a direct file read for repository edits.
- Use `feynman status` or relevant output paths after CLI handoff.
- State any checks that could not be run.
