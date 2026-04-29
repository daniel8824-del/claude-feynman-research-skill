---
name: paper-writing
description: Turn research findings into a polished paper-style draft with equations, sections, and explicit claims. Use when the user asks to write a paper, draft a report, write up findings, or produce a technical document from collected research.
args: <topic>
section: Research Workflows
---

# Paper Writing — `/feynman paper-writing <topic>`

원본: `getcompanion-ai/feynman/prompts/draft.md` 의 완전 이식.

---

## Slug 도출
lowercase, hyphens, no filler, ≤ 5 words. 이 run의 모든 파일의 접두어.

---

## Requirements

### 1. **Outline (Plan)** — lead 직접

쓰기 시작 전 초안 구조를 정리:
- 제안 제목
- 섹션 구조
- 핵심 주장(key claims)
- 인용할 소스 자료 (이미 수집된 research 파일 경로 또는 URL)
- **critical claims / figures / calculations 각각의 verification log**

저장 경로:
```
10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}.md
```

사용자에게 짧게 요약 후 즉시 다음 단계. 사용자가 명시적으로 "outline 리뷰"를 요청하지 않았으면 확인·대기 금지.

### 2. **Draft** — `writer` 에이전트 (`feynman-writer`)

이미 수집된 노트에서 초안 생성. writer 에이전트 호출 시 다음 원칙 전달:
- **Evidence-bound**: 공급된 research 파일에 없는 주장·도구·소스 도입 금지.
- **Preserve caveats**: 불확실성·의견 충돌 매끄럽게 제거 금지.
- **Surface gaps**: 미해결 질문·충돌 증거 드러낼 것.
- **No draft-to-fact promotion**: tentative / inferred / awaiting-verification 결과는 그대로 라벨링.
- **No aesthetic laundering**: 표·그림·요약이 근거보다 깔끔해 보이게 만들지 말 것.
- **Provenance rule**: 누락 결과는 gap 또는 TODO로. 그럴듯한 데이터 날조 금지.
- **인용은 넣지 않음** — verifier의 몫.
- **Sources 섹션 만들지 않음** — verifier가 만든다.

Draft 저장:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-draft.md
```

### 3. **Cite + Verify** — `verifier` 에이전트 (`feynman-verifier`)

verifier가 `.drafts/{slug}-draft.md`에 inline citation 부여 + URL 검증 + Sources 섹션 생성. 출력:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-cited.md
```

### 4. **Deliver** — lead

논문 초안 최종 저장 (paper-style이므로 10_Raw 경로 유지):
```
최종: 10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md
사이드카: 10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.provenance.md
```

(원본은 `papers/<slug>.md` 로 분리하나, Daniel은 10_Raw/07_Scholar/ 단일 경로 사용. `source_type: paper_writing` 로 구분)

---

## 초안 요구 섹션 (최소)

- **Title**
- **Abstract**
- **Problem statement**
- **Related work**
- **Method / Synthesis**
- **Evidence / Experiments**
- **Limitations**
- **Conclusion**
- **Sources** (MANDATORY, verifier 생성)

LaTeX는 수식이 의미 있을 때만 사용. 깨끗한 Markdown + KaTeX.

---

## 시각화 원칙

- **pi-charts** (Mermaid로 대체 가능): source-backed 정량 데이터·벤치마크·비교에만.
- **Mermaid**: 아키텍처·파이프라인은 구조가 소스로 뒷받침될 때만.
- 모든 figure에 **provenance 포함 caption** 필수.
- 근거 없는 데이터로 차트 생성 금지.

---

## Pre-delivery Sweep (MANDATORY)

초안 확정 전:
- 근거보다 강한 어조 claim → 약화 또는 삭제
- tentative 결과 → tentative로 명시
- 미지원 수치 → verifier가 발견하기 전에 먼저 제거

---

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/draft.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/draft.md
