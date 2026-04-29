---
name: paper-code-audit
description: Compare a paper's claims against its public codebase and identify mismatches, omissions, and reproducibility risks. Use when the user asks to audit a paper, check code-claim consistency, verify reproducibility of a specific paper, or find mismatches between a paper and its implementation.
args: <paper + repo>
section: Research Workflows
---

# Paper-Code Audit — `/feynman paper-code-audit <paper+repo>`

원본: `getcompanion-ai/feynman/prompts/audit.md` 의 완전 이식.

---

## Slug 도출
audit 대상에서 lowercase, hyphens, no filler, ≤ 5 words.

---

## Requirements

### 1. **Plan** — lead 직접

audit 계획 정리:
- 대상 논문 (arXiv ID / URL)
- 대상 repo (GitHub URL)
- 체크할 claims 목록 (methods / defaults / metrics / data handling)
- 각 claim에 매핑할 repo 파일·함수 추정

저장:
```
10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}.md
```

사용자에게 짧게 요약 후 즉시 다음 단계.

### 2. **Gather** — `researcher` (`feynman-researcher`)

audit가 non-trivial하면 researcher 에이전트 사용:
- 논문 본문 요약 + claim table
- repo 파일 구조 + 핵심 함수 위치

`alpha code <github-url>` 명령으로 repo 코드 직접 읽기 가능.

출력:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-research-paper.md
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-research-code.md
```

### 3. **Audit matrix** — lead (writer 에이전트 선택적)

각 claim을 코드와 비교:

| Claim | Paper 기술 | Code 구현 | Match / Mismatch | Severity | Note |
|---|---|---|---|---|---|

핵심 검사:
- **Claimed methods vs actual code** — 알고리즘·손실함수·아키텍처 일치?
- **Defaults** — 하이퍼파라미터가 논문·코드에서 일관?
- **Metrics** — 보고 지표 계산식이 코드와 일치?
- **Data handling** — 전처리·분할·증강이 논문 기술과 일치?

**Call out**:
- Missing code (논문 claim이 있지만 공개 코드에 없음)
- Mismatches (기술과 구현 불일치)
- Ambiguous defaults (기본값 명시 안 됨)
- Reproduction risks (환경·시드·데이터 의존성)

초안:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-draft.md
```

### 4. **Cite + Verify** — `verifier` (`feynman-verifier`)

verifier가:
- 모든 repo URL, 논문 URL 검증
- 각 claim 인용 부여
- 데드링크 제거

출력:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-cited.md
```

### 5. **Deliver** — lead

최종:
```
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md (또는 {slug}-audit.md)
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.provenance.md
```

Frontmatter: `source_type: paper_code_audit`.

본문 최상단 callout 3개 (MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점 (auditor 관점 — reproduction risk 판단 근거)
> [!tip] 한 줄 통찰 (eli5)
```

그 아래 섹션:
- `## 핵심 요약` — audit 결과 1~2문장 요약 (Match 몇 개 / Mismatch 몇 개 / Missing 몇 개)
- `## 본문` — audit matrix + 주요 발견
- `## Reproduction risk assessment`
- `## Sources` — 논문 URL + repo URL + 참조 파일 경로

---

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/audit.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/audit.md
