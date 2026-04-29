# Antigravity / Gemini Adapter

This repository uses `AGENTS.md` as the shared cross-agent instruction file. Treat `AGENTS.md` plus `skills/feynman/SKILL.md` as the source of truth.

## Antigravity Notes

- Use Feynman work as an artifact-driven workflow: plan, collect evidence, verify, then produce the durable Markdown result.
- When running parallel agents, split by role: research, writing, verification, and review.
- Do not let parallel outputs merge into a final answer until the verifier pass checks URLs, citations, and result provenance.
- If the task requires long-running research, use the Feynman CLI commands listed in `AGENTS.md`.
- Keep blocked states explicit instead of replacing missing evidence with confident prose.

## Files to Read

1. `AGENTS.md`
2. `skills/feynman/SKILL.md`
3. The relevant `skills/feynman/refs/*.md` workflow file
