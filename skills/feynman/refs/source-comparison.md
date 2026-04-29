---
name: source-comparison
description: Compare multiple sources on a topic and produce a source-grounded matrix of agreements, disagreements, and confidence. Use when the user asks to compare papers, tools, approaches, frameworks, or claims across multiple sources.
args: <topic or sources>
section: Research Workflows
---

# Source Comparison — `/feynman source-comparison <topic>`

원본: `getcompanion-ai/feynman/prompts/compare.md` 의 완전 이식.

---

## Slug 도출
비교 주제에서 lowercase, hyphens, no filler, ≤ 5 words.

---

## Requirements

### 1. **Plan** — lead 직접

시작 전 비교 계획 정리:
- 비교 대상 소스 (몇 개 / 어디서)
- 평가 차원 (dimensions): claim · evidence type · caveats · confidence · 추가 axes
- 예상 출력 구조 (매트릭스 + 요약)

저장:
```
10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}.md
```

사용자에게 짧게 요약 후 즉시 다음 단계. 확인·대기 금지 (명시 요청 없는 한).

### 2. **Gather** — `researcher` (`feynman-researcher`)

비교 대상 범위가 넓으면 researcher 에이전트로 소스 자료 수집. 좁으면 lead가 직접.

Researcher 출력:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-research-*.md
```

### 3. **Build matrix** — lead (writer 에이전트 선택적)

비교 매트릭스 구축. 최소 열:
| Source | Key claim | Evidence type | Caveats | Confidence |

정량 지표 포함이면 **pi-charts**(없으면 표·Mermaid로 대체). 방법·아키텍처 비교는 **Mermaid**. 오직 증거 있을 때만.

**Agreement / Disagreement / Uncertainty 3축 구분**을 매트릭스 하단 또는 별도 섹션에.

초안 저장:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-draft.md
```

### 4. **Cite + Verify** — `verifier` (`feynman-verifier`)

verifier가 모든 소스 URL 검증 + inline citation 부여 + Sources 섹션 생성.

출력:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-cited.md
```

### 5. **Deliver** — lead

최종:
```
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.provenance.md
```

최종 파일 frontmatter는 `source_type: source_comparison`.

본문 최상단 callout 3개 (MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점
> [!tip] 한 줄 통찰 (eli5)
```
선택 추가: `> **Gold Out:**` 블록 (비교 결과 핵심 추출).

그 아래 섹션:
- `## 핵심 요약`
- `## 본문` — 매트릭스 + Agreement/Disagreement/Uncertainty
- `## Sources` — 모든 URL 번호 리스트 (MANDATORY)
- `## Related`

---

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/compare.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/compare.md
