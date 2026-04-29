---
name: peer-review
description: Simulate an AI research peer review with likely objections, severity, and a concrete revision plan. Use when the user asks for a peer review, critical review of a paper or draft, reviewer feedback, or severity-scored critique.
args: <artifact>
section: Research Workflows
---

# Peer Review — `/feynman peer-review <artifact>`

원본: `getcompanion-ai/feynman/prompts/review.md` 의 완전 이식.

**Execution contract**: 이것은 실행 요청이다. 프로토콜을 설명하거나 "이렇게 할 것이다" 하고 멈추지 말 것. 도구로 실행하고 디스크에 파일 생성.

---

## Slug 도출
artifact 이름에서 lowercase, hyphens, no filler, ≤ 5 words.

---

## Required Artifacts

모든 run은 디스크에 다음 파일을 남긴다:
- Plan: `10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}-review-plan.md`
- Evidence notes: `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-review-evidence.md`
- **Final review**: `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-review.md`
- Provenance: `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-review.provenance.md`

---

## Workflow

### 1. 디렉토리 준비
`.plans/`, `.drafts/`, `10_Raw/07_Scholar/` 경로 생성.

### 2. Plan 작성
`.plans/{slug}-review-plan.md` 에:
- artifact identifier + source type (arXiv ID, URL, local file, PDF, Markdown 등)
- **Review criteria**: novelty / empirical rigor / baselines / reproducibility / claims validity / figures·tables / metrics / related work / writing quality
- **Verification checks**: claims / figures / reported metrics / data·code availability / linked artifacts 각각의 검증 계획

계획 후 즉시 다음 단계. 확인·대기 금지 (명시 요청 없는 한).

### 3. Inspect the artifact

- **Local file**: Read 도구로 직접 읽기.
- **PDF**: 가용한 PDF 파싱 도구 사용. 실패 시 대체 추출 시도. 여전히 실패하면 **failure를 기록**하고 blocked/partial 리뷰 아티팩트를 생성 (건너뛰지 말 것).
- **arXiv ID / URL**: 직접 fetch. URL 기록.
- **Linked code / datasets / supplements**: 접근 가능하고 리뷰에 중요하면 inspect.

### 4. Evidence notes

**최종 리뷰 작성 전** `.drafts/{slug}-review-evidence.md` 에:
- quoted/paraphrased claims
- observed methods
- reported metrics
- baseline comparisons
- reproducibility facts
- 검사한 모든 경로·URL

### 5. (Optional) Subagent 위임

artifact가 크고 decomposition이 이득이면:
- `researcher` (= `feynman-researcher`) — 링크된 코드·논문 wider context 수집
- `reviewer` (= `feynman-reviewer`) — peer review 본체 수행

**주의**: "subagent를 spawn했다"고만 말하지 말 것. 실제 `Agent()` 호출하거나 직접 수행. 둘 다 하지 않으면 거짓.

subagent 미사용이 overhead만 늘리는 경우에는 lead-owned 리뷰가 낫다.

### 6. Final review

정확히 하나의 최종 리뷰 아티팩트를 `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-review.md` 에 저장. 본문 최상단 callout 3개 (MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점 (reviewer 관점 — venue 적합성, 약점 심각도 판단)
> [!tip] 한 줄 통찰 (eli5)
```
그 아래 섹션 순서:

- **Summary Assessment**
- **Strengths**
- **Critical Issues (FATAL)**
- **Major Issues**
- **Minor Issues**
- **Reproducibility and Verification**
- **Inline Annotations** — 인용문 + 비평 주석. 가능하면 섹션·claim·figure·table 참조
- **Recommendation** — Accept / Minor Revisions / Major Revisions / Reject (venue가 암시되면 명시)
- **Sources** — 리뷰 중 추가로 조사한 URL 모두

### 7. BLOCKED 케이스 처리

artifact를 파싱 못 하거나 critical evidence 접근 불가면, 그래도 `{slug}-review.md`를 작성. `Verification: BLOCKED` 라벨 붙이고 **무엇이 실패했는지** 설명. **blocked checks**와 **실제 paper weaknesses**를 구분.

### 8. 디스크 확인

응답 전 디스크에서 `{slug}-review.md` 존재 확인. 없으면 즉시 blocked 리뷰 아티팩트로 생성.

### 9. 금지 사항

- planning-only chat으로 끝내기 금지
- "다음에 뭐할까?" 묻기 금지
- `{slug}-review.md`가 존재하지 않는데 "리뷰 완료"라고 주장 금지

---

## Reviewer 에이전트 프롬프트 원칙

`feynman-reviewer` custom agent(Pi 원본 `.feynman/agents/reviewer.md` 이식본)의 원칙 요약 — 필요 시 호출 프롬프트에 재확인 전달:

- 모든 positive claim은 구체적 증거 연결.
- 검출 대상:
  - missing/weak baselines, missing ablations
  - evaluation mismatches, unclear novelty claims
  - weak related-work positioning
  - insufficient statistical evidence
  - benchmark leakage / contamination risks
  - under-specified implementation
  - claims that outrun experiments
  - zombie sections (earlier draft 잔재)
  - notation drift / terminology inconsistency
  - "verified/confirmed"인데 실제 check 없는 경우
- FATAL / MAJOR / MINOR 로 분리.
- 불확실성 보존. venue에 따라 passable이면 명시.
- 첫 major 문제에서 멈추지 말 것.
- 모든 weakness는 구체 passage 인용. inline annotation은 원문 인용 필수.

---

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/review.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/review.md
- `.feynman/agents/reviewer.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/.feynman/agents/reviewer.md
