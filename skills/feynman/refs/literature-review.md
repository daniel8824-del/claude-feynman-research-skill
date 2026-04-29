---
name: literature-review
description: Run a literature review on a topic using paper search and primary-source synthesis. Use when the user asks for a lit review, paper survey, state of the art, or academic landscape summary on a research topic.
args: <topic>
section: Research Workflows
---

# Literature Review — `/feynman literature-review <topic>`

원본: `getcompanion-ai/feynman/prompts/lit.md` 의 완전 이식. Pi 런타임 4-에이전트(researcher/writer/verifier/reviewer)는 `~/.claude/agents/feynman-{researcher,writer,verifier,reviewer}.md` 로 CC custom agent 형태로 이식되어 있다.

**Execution contract**: 이것은 실행 요청이다. 워크플로우를 "설명"하거나 "계획만" 내놓고 끝내지 말 것. 첫 액션은 디렉토리 생성 + Plan 파일 쓰기.

---

## Slug 도출

주제에서 slug 도출: lowercase, hyphens, no filler words, **≤ 5 words**. 이 run의 모든 파일은 이 slug를 접두어로 사용. (예: "파인만 양자역학 리뷰" → `feynman-quantum-mechanics-review`)

---

## Workflow (6단계)

### 1. **Plan** (lead, Claude 직접)

범위를 정리: 핵심 질문, 검색할 소스 타입(papers / web / repos), 시간 범위, 예상 섹션, **task ledger** + **verification log**.

산출 경로 (`/feynman` 직접 호출 기준):
```
10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}.md
```

(`/seteuk:*` 경유는 `40_Study/{student}/.../{sub-skill}/.plans/{date}-{slug}.md`)

Plan 작성 후 **사용자에게 간단히 요약하고 즉시 다음 단계로 진행**. 사용자가 명시적으로 "plan 리뷰하자"고 요청하지 않았다면 확인·대기 금지.

### 2. **Gather** (researcher = `feynman-researcher`)

조사 범위가 넓어 delegated paper triage가 이득일 때 researcher 에이전트 호출. 좁은 주제면 lead가 직접 검색.

Researcher 호출 예시:
```
Agent({
  subagent_type: "feynman-researcher",
  description: "Gather evidence for <topic>",
  prompt: "...task brief + 출력 경로 지시..."
})
```

**Researcher에 전달할 integrity 원칙**:
- URL 없는 항목은 증거 테이블에 넣지 않는다.
- 존재 미확인 논문·repo는 언급 금지.
- 직접 읽지 않은 자료는 내용 추정 금지.
- `done / blocked / superseded / needs follow-up` 상태를 명시.
- 수치·표·벤치마크에 provenance (URL 또는 아티팩트 경로) 필수.

Researcher 출력 경로:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-research-web.md
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-research-papers.md
(또는 주제별 분할)
```

할당된 질문을 조용히 건너뛰지 말 것. `done / blocked / superseded` 중 하나로 반드시 표기.

### 3. **Synthesize** (writer = `feynman-writer`, 또는 lead 직접 작성)

수집된 research 파일들을 기반으로 초안 작성. 다음을 **분리**:
- **Consensus** — 다수 소스가 동의하는 주장
- **Disagreements** — 소스 간 충돌
- **Open Questions** — 미해결 이슈

유용할 때 다음 실험 또는 후속 독서 제안 가능.

정량 비교에는 `pi-charts` (없으면 Mermaid·표로 대체). 분류·파이프라인에는 Mermaid 다이어그램. **근거 있는 경우만**.

**중요**: writer는 **인용(citation)을 넣지 않는다**. 그건 verifier의 몫. writer의 출력은 "evidence-traceable but uncited" 초안.

초안 저장 경로:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-draft.md
```

마무리 전 **claim sweep**: 모든 강한 주장이 research 파일에 출처가 있는지, inferred는 inferred로 라벨링되어 있는지 확인.

### 4. **Cite** (verifier = `feynman-verifier`)

`verifier` 에이전트가:
- 모든 factual claim에 inline citation `[1] [2]` 부여
- 모든 URL 검증 (Firecrawl / WebFetch 활용), 데드링크 제거
- 최종 `Sources` 섹션 (번호 매긴 리스트) 구축
- 근거 없는 주장은 출처 확보 또는 삭제
- 숫자·벤치마크·그림·표 provenance 감사 — 미기재면 TODO/삭제

인용판 저장 경로:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-cited.md
```

### 5. **Verify** (reviewer = `feynman-reviewer`)

`reviewer` 에이전트가 `.drafts/{slug}-cited.md`를 adversarial audit 모드로 점검:
- unsupported claims / logical gaps / zombie sections / single-source critical findings 검출
- **FATAL** 이슈 → **delivery 전 반드시 수정** 후 재검증 1회
- **MAJOR** 이슈 → Open Questions 섹션에 기록
- **MINOR** 이슈 → 수용 가능

검증 노트 경로:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-verification.md
```

### 6. **Deliver** (lead)

최종 후보 = `-verification.md` 반영된 버전. 경로:
```
최종: 10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md
사이드카: 10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.provenance.md
```

**Provenance 사이드카 MANDATORY** (포맷은 SKILL.md 참고). 기록:
- date, rounds, sources consulted vs accepted vs rejected, verification status
- 중간 파일 경로 (Plan / Drafts / Cited / Verification)
- 4개 에이전트 호출 ID

최종 산출물 frontmatter는 SKILL.md의 10_Raw 표준 (title / source_type: `literature_review` / author / tags 등).

본문 필수 섹션:
- `> **수집 이유**:` / `> **내 관점**:` / `> **한 줄 통찰**:`
- `## 핵심 요약`
- `## 본문` — Consensus / Disagreements / Open Questions 3축
- `## Sources` — 모든 URL 번호 리스트 (MANDATORY)
- `## Related` — 볼트 wikilink (파일 존재 확인 후)

**Before you stop**: 디스크에서 두 파일(`.md` + `.provenance.md`) 존재 확인. 중간 cited draft만으로 멈추지 말 것.

---

## 저장 후 (MANDATORY)

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/lit.md` 원문: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/lit.md
- `AGENTS.md` repo-wide 규칙: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/AGENTS.md
