---
name: eli5
description: Explain research, papers, or technical ideas in plain English with minimal jargon, concrete analogies, and clear takeaways. Use when the user says "ELI5 this", asks for a simple explanation of a paper or research result, wants jargon removed, or asks what something technically dense actually means.
args: <concept or paper>
---

# ELI5 — `/feynman eli5 <concept>`

원본: `getcompanion-ai/feynman/skills/eli5/SKILL.md` 의 완전 이식.

---

## 입력 해석

- 사용자가 **특정 논문**(arXiv id / DOI / paper URL)을 명시하면 `alpha` CLI 먼저:
  ```bash
  alpha get <arxiv-id>       # AI report + annotation
  alpha ask <arxiv-id> "..." # 특정 질문
  ```
- **주제만** 준 경우 representative 논문 1-3편 식별 후 가장 명확하거나 중요한 것 중심으로 설명 앵커.

---

## 6섹션 고정 구조

답변은 아래 6섹션으로 구성:

### `One-Sentence Summary`
논문·개념의 핵심을 **한 문장**으로.

### `Big Idea`
이 연구·개념이 왜 존재하는가? 어떤 문제를 해결하려 하나? 한 문단.

### `How It Works`
메커니즘을 **짧은 문장 + 구체적인 단어**로. 비전공자도 따라올 수 있게. 수식은 절대 필요할 때만.

### `Why It Matters`
실용적 함의·응용. 왜 이 결과에 관심을 가져야 하는지.

### `What To Be Skeptical Of`
논문이 실제로 보여준 것과 **해석·추측**을 구분. 한계·반론·아직 증명 안 된 부분 명시.

### `If You Remember 3 Things`
딱 3개 bullet. 초보자가 이것만은 가져가게.

---

## Guidelines

- 짧은 문장. 구체적 단어.
- Jargon은 **즉시 정의**하거나 제거.
- 약한 비유 여러 개보다 **한 개의 좋은 비유**.
- 논문이 실제 보여준 것 vs 해석·추측을 분리.
- **설명은 inline으로 유지**. 사용자가 명시적으로 "파일로 저장해" 요청한 경우만 artifact 생성.

---

## 파일 저장 (사용자가 요청한 경우만)

저장 요청 시 slug 도출 → lowercase-hyphens ≤ 5 words.

```
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md
```

Frontmatter `source_type: eli5`. 본문 최상단 callout 3개 (MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점
> [!tip] 한 줄 통찰 (eli5)
```
그 아래 위 6섹션 + Sources URL 리스트 (MANDATORY).

Provenance는 간단 형식 (inline eli5는 paper 1-3개 수준이라 간소).

### 저장한 경우에만:
```bash
qmd update && qmd embed
```

---

## 원본 참조
- `skills/eli5/SKILL.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/skills/eli5/SKILL.md
