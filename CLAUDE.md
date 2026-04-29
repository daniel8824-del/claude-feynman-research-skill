# Claude Code Adapter

Use `skills/feynman/SKILL.md` as the source of truth for Feynman-style research work in this repository.

## Preferred Setup

Personal install:

```bash
mkdir -p ~/.claude/skills ~/.claude/agents
cp -R skills/feynman ~/.claude/skills/
cp agents/feynman-*.md ~/.claude/agents/
```

Project install:

```bash
mkdir -p .claude/skills .claude/agents
cp -R skills/feynman .claude/skills/
cp agents/feynman-*.md .claude/agents/
```

## Usage

- Invoke directly with `/feynman <subskill> <args>`.
- For smaller tasks, read the relevant `skills/feynman/refs/*.md` file and execute inline.
- For long research jobs, use `skills/feynman/refs/cli-handoff.md` and the Feynman CLI.
- Use the four custom agents only when the task benefits from role separation:
  - `feynman-researcher`
  - `feynman-writer`
  - `feynman-verifier`
  - `feynman-reviewer`

Always keep the integrity rules from `skills/feynman/SKILL.md`.
