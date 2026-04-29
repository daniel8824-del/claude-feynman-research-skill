---
name: feynman
description: Use when doing paper-based research, literature review, peer review, paper writing, source comparison, paper/code audit, deep research, ELI5, alphaXiv search, or Feynman CLI handoff.
compatibility: Works as an Agent Skill for Claude Code and as referenced workflow content for Codex, Antigravity, Cursor, and other agents that read AGENTS.md-style instructions. CLI handoff requires Feynman CLI.
user-invocable: true
triggers:
  force:
    - "/feynman"
    - "feynman"
  suggest:
    - "논문 리뷰"
    - "문헌 검토"
    - "학술 리서치"
    - "arxiv"
    - "paper review"
    - "eli5"
    - "논문 감사"
    - "심층 리서치"
---

# feynman — Academic Research Workflow Wrapper

원본 `getcompanion-ai/feynman` (feynman.is, MIT License) 포팅. 본질은 *"Every output is source-grounded — claims link to papers, docs, or repos with direct URLs."*

## 범용 에이전트 사용

이 스킬은 Claude Code 전용 지침이 아니라 Agent Skills 구조의 본문을 기준으로 만든 범용 research playbook이다.

| 환경 | 진입점 |
|---|---|
| Claude Code | `~/.claude/skills/feynman/SKILL.md` 또는 `.claude/skills/feynman/SKILL.md` |
| Codex | repo root `AGENTS.md`에서 이 파일을 읽도록 지시 |
| Antigravity | repo root `AGENTS.md` + `GEMINI.md`에서 이 파일을 읽도록 지시 |
| Cursor | `.cursor/rules/feynman-research.mdc`에서 이 파일을 읽도록 지시 |

Claude Code가 아닌 환경에서는 `/feynman ...` slash command가 없을 수 있다. 그 경우에도 같은 workflow 이름을 자연어로 요청하고, 에이전트는 아래 표의 `refs/<name>.md` 파일을 읽어 실행한다.

## 워크플로우 refs (15개)

`refs/`에 원본 `prompts/*.md` + `skills/*/SKILL.md` 본문과 adapter 고유 handoff 패턴이 이식되어 있다. 에이전트가 요청 맥락에 따라 적절한 `refs/<name>.md` 파일을 읽은 뒤 해석해서 실행한다.

| 서브스킬 | 호출 | 원본 대응 | Pi CLI 서브커맨드 |
|---|---|---|---|
| `literature-review` | `/feynman literature-review <topic>` | `/lit` | `feynman lit <topic>` |
| `paper-writing` | `/feynman paper-writing <topic>` | `/draft` | `feynman draft <topic>` |
| `peer-review` | `/feynman peer-review <artifact>` | `/review` | `feynman review <artifact>` |
| `source-comparison` | `/feynman source-comparison <sources>` | `/compare` | `feynman compare <topic>` |
| `paper-code-audit` | `/feynman paper-code-audit <paper+repo>` | `/audit` | `feynman audit <item>` |
| `deep-research` | `/feynman deep-research <topic>` | `/deepresearch` | `feynman deepresearch <topic>` |
| `eli5` | `/feynman eli5 <concept>` | `skills/eli5` | (inline용, Pi 호출 거의 불필요) |
| `alpha-research` | `/feynman alpha-research <query>` | `skills/alpha-research` | (`alpha` CLI 직접) |
| `summarize` | `/feynman summarize <source>` | `prompts/summarize.md` | `feynman summarize <source>` |
| `replicate` | `/feynman replicate <paper>` | `prompts/replicate.md` | `feynman replicate <paper>` |
| `autoresearch` | `/feynman autoresearch <idea>` | `prompts/autoresearch.md` | `feynman autoresearch <idea>` |
| `watch` | `/feynman watch <topic>` | `prompts/watch.md` | `feynman watch <topic>` |
| `jobs` | `/feynman jobs` | `prompts/jobs.md` | (상태 조회, agent 세션 내부) |
| **`visualization`** | (ref만 — 다른 서브스킬에서 참조) | `.feynman/agents/writer.md` Visuals | (feynman 내부 자족) |
| **`cli-handoff`** | `/feynman cli-handoff <subcmd>` | — (adapter 고유) | **Pi CLI subprocess 호출 + 볼트 이관 통합** |

**규모 판단 원칙**: 짧은 리뷰·검색·이관은 **서브스킬 + lead 직접 + `feynman-*` custom agent**. 대규모(arXiv 100편+, 50KB+, 장시간, 멀티모델 체인)는 **`cli-handoff` 경유로 Pi CLI 호출** 후 `bin/feynman-to-vault.sh`로 산출물 이관.

## 4-에이전트 (Pi 원본 그대로 이식)

Claude Code에서는 `~/.claude/agents/` 아래 custom agent로 등록되어 Task 도구로 호출 가능하다. Codex, Antigravity, Cursor에서는 같은 역할을 병렬 작업 지시나 세션 분리로 흉내 낸다.

| 에이전트 | 역할 | 호출 |
|---|---|---|
| `feynman-researcher` | 증거 수집 (URL-grounded, 병렬 queries) | `Agent(subagent_type="feynman-researcher", ...)` |
| `feynman-writer` | 초안 작성 (citation 안 붙임, verifier가 후처리) | `Agent(subagent_type="feynman-writer", ...)` |
| `feynman-verifier` | Citation 부여 + URL 검증 + Sources 섹션 + result provenance audit | `Agent(subagent_type="feynman-verifier", ...)` |
| `feynman-reviewer` | Peer review FATAL/MAJOR/MINOR + inline annotations | `Agent(subagent_type="feynman-reviewer", ...)` |

Pi 원본 `.feynman/agents/{researcher,writer,verifier,reviewer}.md` 본문 그대로 + CC YAML 헤더(name, description, tools, model).

## Integrity Commandments (원본 에이전트 공통 원칙)

원본 `.feynman/SYSTEM.md` + agent 프롬프트에서 추출한 12개 원칙.

1. **URL or it didn't happen.** 증거는 직접 접근 가능한 URL 필수.
2. **Never fabricate sources.** 존재 미확인 논문·repo 금지.
3. **Never extrapolate unread contents.** 직접 읽지 않은 자료 내용 추정 금지.
4. **Preserve caveats and disagreements.** 불확실성 매끄럽게 제거 금지.
5. **No aesthetic laundering.** 표·그림이 근거보다 깔끔하면 TODO 또는 BLOCKED.
6. **No fake certainty.** "verified / confirmed / checked / reproduced"는 실제 해당 검증을 수행했고 supporting source·artifact·command output을 가리킬 수 있을 때만.
7. **Result-provenance sweep.** 모든 수치·표·그림·벤치마크에 URL/노트/스크립트 매핑.
8. **Status labels match evidence.** verified/unverified/inferred/blocked 라벨 정확히.
9. **BLOCKED 산출물 원칙.** 실패 시 중단 대신 `Blocked / Unverified / not run` 라벨로 partial 산출물 저장. chat-only로 끝내지 말 것.
10. **편집 후 on-disk 검증 필수.** "수정 완료" 주장 전 read / rg / grep / diff / stat로 실제 디스크 파일 확인. 실패 시 재시도.
11. **Canonical 아티팩트 1개 원칙.** 사용자 명시 요청 없는 한 워크플로우별 **한 개**의 durable Markdown 산출물만 생성. 중간 파일은 `.plans/` · `.drafts/` · `.notes/` 에 격리.
12. **One issue found ≠ done searching.** verification pass에서 문제 하나 발견 후에도 계속 검사. branch 전체가 blocked인 경우에만 중단.

## Optional Vault Storage Convention

이 저장 규약은 Daniel vault profile이다. 범용 사용자는 `FEYNMAN_VAULT_DIR` 또는 자기 프로젝트의 research output root로 치환해서 쓰면 된다.

### (A) `/feynman` 직접 호출 → `10_Raw/07_Scholar/`
```
.plans/{YYYY-MM-DD}-{slug}.md
.drafts/{YYYY-MM-DD}-{slug}-{research-*|draft|cited|verification}.md
{YYYY-MM-DD}-{slug}.md              ← 최종
{YYYY-MM-DD}-{slug}.provenance.md   ← 사이드카
```

### (B) `/seteuk:*` wrapper 경유 → 학생 KB
```
40_Study/{student}/knowledge_bases/{과목}/{단원}/{sub-skill}/...
```

### Slug 규칙
lowercase, hyphens, no filler, ≤ 5 words.

### Frontmatter (10_Raw 표준)
```yaml
title / source_type / source_url / author / created / confidence / last_reinforced / tags
```
본문 필수 callout: `수집 이유` / `내 관점` / `한 줄 통찰` (Daniel vault profile).

### 저장 후, `qmd`를 쓰는 환경이면
```bash
qmd update && qmd embed
```

## 에이전트 호출

필요 시 lead agent가 상황을 보고 역할 분리를 선택한다. 전면 강제 아님. **네 역할은 Pi 원본 프롬프트 그대로 이식된 feynman-* custom agents**:
- 외부 대량 수집 → `feynman-researcher`
- 독립 peer-review → `feynman-reviewer`
- 장편 집필 context 포화 → `feynman-writer`
- Citation 부여 + URL 검증 + result-provenance audit → `feynman-verifier` (MANDATORY gate)
- 짧은 작업·URL 1~2개 검증 → lead 직접 (에이전트 호출 없이)

**대규모 자율 연구 (50KB+, arXiv 100편+)** 는 원본 Pi CLI 사용:
```bash
# 설치 (권장: standalone installer 또는 npm 설치)
curl -fsSL https://feynman.is/install | bash
# 또는 npm install -g @companion-ai/feynman

# agent 세션 내에서 직접 호출:
feynman lit "<topic>"          # bash 도구로 실행
feynman deepresearch "<topic>"
feynman draft "<topic>"
# ... 완료 후 아래 스크립트로 볼트 이관
~/.claude/skills/feynman/bin/feynman-to-vault.sh <md_path> <slug>
```

전체 패턴: `refs/cli-handoff.md` 참조.

## Data Source Chain

1. **Tier 1 — 볼트 (무료, 항상 먼저)**: `qmd-search`
2. **Tier 2 — 학술 특화**: alphaXiv (`alpha` CLI), 네이버 doc API, PubMed, Exa
3. **Tier 3 — 범용 웹**: Brave Search, Firecrawl scrape
4. **Tier 4 — 특정 URL**: WebFetch / Firecrawl

API 키 (`~/.env`): EXA_API_KEY / NAVER_CLIENT_ID+SECRET / FIRECRAWL_API_KEY / alpha CLI 로그인.

## 제외된 서브스킬

Pi 원본 skills 19개 중 외부 인프라 5개를 제외하고, 공개 research workflow와 adapter 고유 handoff를 합쳐 **15개 refs/** 로 제공한다. 제외 항목(modal-compute, runpod-compute, docker, preview, contributing)은 외부 인프라·Pi 전용이라 `SKIPPED.md`에서 분류했다. 대규모 연산 필요 시 `cli-handoff.md` 경유로 Pi CLI 직접 호출.

## 활용 맥락

- 연구 브리프, 강의 준비, 논문 리뷰, 소논문 초안, 블로그/리포트 작성

## 원본

- https://github.com/getcompanion-ai/feynman (MIT)
- https://feynman.is
- 원본 prompts 전문: `prompts/{lit,draft,review,compare,audit,deepresearch}.md`
- 원본 에이전트 프롬프트: `.feynman/agents/{researcher,writer,verifier,reviewer}.md`
