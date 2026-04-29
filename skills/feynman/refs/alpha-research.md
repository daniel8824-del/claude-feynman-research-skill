---
name: alpha-research
description: Search, read, and query research papers via the `alpha` CLI (alphaXiv-backed). Use when the user asks about academic papers, wants to find research on a topic, needs to read a specific paper, ask questions about a paper, inspect a paper's code repository, or manage paper annotations.
args: <query or paper id>
---

# Alpha Research CLI — `/feynman alpha-research <query>`

원본: `getcompanion-ai/feynman/skills/alpha-research/SKILL.md` 의 완전 이식. `alpha` CLI를 bash로 호출.

---

## Commands

| Command | Description |
|---|---|
| `alpha search "<query>"` | 논문 검색. 기본 `--mode semantic`. `--mode keyword` (정확 키워드), `--mode agentic` (broader retrieval). |
| `alpha get <arxiv-id-or-url>` | 논문 내용 + 로컬 annotation fetch |
| `alpha get --full-text <arxiv-id>` | AI report 대신 raw full text |
| `alpha ask <arxiv-id> "<question>"` | 논문 PDF에 대한 질문 |
| `alpha code <github-url> [path]` | 논문의 GitHub repo 파일 읽기. `/` 는 overview |
| `alpha annotate <paper-id> "<note>"` | 논문에 persistent annotation 저장 |
| `alpha annotate --clear <paper-id>` | annotation 제거 |
| `alpha annotate --list` | 모든 annotation 리스트 |

## Auth

- `alpha login` — alphaXiv 인증 (alphaXiv 계정 로그인 필요)
- `feynman alpha status` 또는 `alpha status` — 상태 확인

## Examples

```bash
alpha search "transformer scaling laws"
alpha search --mode agentic "efficient attention mechanisms for long context"
alpha get 2106.09685
alpha ask 2106.09685 "What optimizer did they use?"
alpha code https://github.com/karpathy/nanoGPT src/model.py
alpha annotate 2106.09685 "Key paper on LoRA - revisit for adapter comparison"
```

---

## When to use

- **Academic paper** 검색·읽기·Q&A → `alpha`
- **Current topics** (제품·릴리스·docs) → web search tools (Brave / Firecrawl)
- **Mixed topics** → 둘 조합

---

## 파일 저장 (원한다면)

단순 검색·탐색이면 inline으로 충분. artifact 저장 시 slug → lowercase-hyphens ≤ 5 words.

```
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-alpha.md
```

Frontmatter `source_type: alpha_research`. 본문 최상단 callout 3개 (MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점
> [!tip] 한 줄 통찰 (eli5)
```
그 아래: 검색 쿼리, 상위 N편 요약 (각 논문에 arXiv URL), 핵심 발견, Sources URL 리스트 (MANDATORY).

### 저장한 경우:
```bash
qmd update && qmd embed
```

---

## 원본 참조
- `skills/alpha-research/SKILL.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/skills/alpha-research/SKILL.md
- alpha-hub CLI: https://github.com/getcompanion-ai/alpha-hub
- alphaXiv: https://alphaxiv.org
