---
name: watch
description: "주제·회사·논문 영역·제품 표면에 대한 recurring/deferred 리서치 감시 설정. Pi 원본(prompts/watch.md) 이식. schedule_prompt 대신 CC /schedule 스킬 + cron으로 구현."
args: "<topic>"
section: Research Workflows
---

# Watch — `/feynman watch <topic>`

원본: `getcompanion-ai/feynman/prompts/watch.md` 의 완전 이식.

---

## Slug 도출
watch 주제에서 lowercase, hyphens, no filler, ≤ 5 words.

---

## Daniel 볼트 저장 경로

| 산출물 | 경로 |
|---|---|
| Watch plan | `10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}-watch.md` |
| Baseline artifact | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-baseline.md` |
| Recurring update | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-update-{YYYY-MM-DD}.md` (매 sweep) |
| Provenance | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-baseline.provenance.md` |

---

## Workflow

### 1. Plan
Watch 계획 작성 — `.plans/{slug}-watch.md`에:
- **무엇을 감시하나** (arXiv 영역, 회사 페이지, 제품 docs 등)
- **어떤 신호가 중요한가** (새 논문, 벤치마크 업데이트, 버전 릴리스, 가격 변동)
- **meaningful change 기준** (noise threshold — 사소한 typo fix 등 제외)
- **체크 빈도** (daily / weekly / on-demand)

사용자에게 짧게 요약 후 즉시 진행. 명시적 plan 리뷰 요청 없는 한 대기 금지.

### 2. Baseline sweep

현재 상태를 완전히 scan하고 **하나의 baseline artifact** 저장:
`10_Raw/07_Scholar/{date}-{slug}-baseline.md`

최상단 callout 3개 (Daniel MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점 (watch 관점 — 왜 이 주제를 감시하는가)
> [!tip] 한 줄 통찰 (eli5)
```

본문:
- `## 감시 대상` (URL, arXiv 쿼리, 기업명)
- `## Baseline 상태` (오늘 시점 스냅샷)
- `## 주목할 신호` (meaningful change 기준)
- `## Sources` — 모든 URL (MANDATORY)

### 3. Recurring schedule 설정

Pi 원본은 `schedule_prompt` tool 사용. CC에서의 구현 선택지:

| 방법 | 설명 | 자족성 |
|---|---|---|
| **CC `/schedule` 스킬** | Claude Code 기본 스킬로 routine 등록 | 🟢 CC 네이티브 (OMC 아님) |
| **cron + shell script** | `crontab -e` → feynman-to-vault 같은 스크립트 실행 | 🟢 완전 자족 |
| **Pi CLI `feynman watch`** | Pi runtime이 schedule_prompt 관리 | 🟠 `cli-handoff` 경유 |

**추천 (자족성 우선)**:
```bash
# crontab 예 — 매주 월요일 09:00 feynman lit 재실행
0 9 * * 1 "$(command -v feynman)" lit "<topic>" && \
  ~/.claude/skills/feynman/bin/feynman-to-vault.sh <output> <slug>-update-$(date -u +\%Y-\%m-\%d)
```

### 4. Sweep 반복 시 (cron 트리거 후)

각 sweep마다 `{date}-{slug}-update-{sweep-date}.md` 생성:
- baseline과 비교 diff
- 새 신호 / 변경 / 소멸
- 다음 sweep 일정

### 5. BLOCKED 케이스
소스 접근 불가 / 주제 고갈 시: update artifact에 `## Status: BLOCKED` 명시, 무엇이 실패했는지 구체 기술.

---

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/watch.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/watch.md
- Pi CLI 서브커맨드: `feynman watch <topic>` (pi-schedule-prompt 의존 — cli-handoff 경유)
- CC 대체: `/schedule` 스킬 (CC 네이티브, OMC 아님) 또는 cron
