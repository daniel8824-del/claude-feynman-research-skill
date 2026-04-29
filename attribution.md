# Attribution

This repository is an integration and documentation package for Claude Code.

## Upstream

### getcompanion-ai/feynman

- URL: <https://github.com/getcompanion-ai/feynman>
- Site: <https://feynman.is>
- License: MIT
- Role: research-first CLI, prompts, workflows, and agent principles

### Pi runtime packages

- `@mariozechner/pi-ai`
- `@mariozechner/pi-coding-agent`
- Role: model catalog, OAuth providers, coding agent runtime, OpenAI Codex provider support

## Local Adaptation

This repository adapts the Feynman research workflow for Claude Code:

- `skills/feynman/SKILL.md` as the Claude Code entrypoint
- `skills/feynman/refs/*.md` as sub-workflow references
- `agents/feynman-*.md` as Claude Code custom agents
- `bin/feynman-to-vault.sh` as an optional vault handoff helper

The adaptation keeps the core research integrity rules: direct URLs, source-grounded claims, blocked/unverified labels, and final verification before publication.
