---
name: deep-research
description: Run a thorough, source-heavy investigation on a topic and produce a durable research brief with inline citations. Use when the user asks for deep research, a comprehensive analysis, an in-depth report, or a multi-source investigation.
args: <topic>
section: Research Workflows
---

# Deep Research — `/feynman deep-research <topic>`

원본: `getcompanion-ai/feynman/prompts/deepresearch.md` 의 완전 이식 (7단계 워크플로우, feynman 서브스킬 중 가장 엄격).

**Execution contract**: 이것은 실행 요청이다. 워크플로우를 설명하거나 "이렇게 할 것이다" 하고 멈추지 말 것. 첫 action은 **Plan 파일 쓰기** 포함 tool call.

---

## Required Artifacts

Slug: lowercase, hyphens, no filler, **≤ 5 words**.

모든 run은 디스크에 다음 파일을 남긴다:
```
10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}.md
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-draft.md
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-cited.md
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md                ← 최종
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.provenance.md     ← MANDATORY
```

사용자 plan 승인 후 **capability가 실패해도** degraded mode로 계속 진행. 최종 output + provenance는 반드시 기록(BLOCKED/partial이어도 OK). **plan 승인 후 chat-only로 끝내지 말 것.** 검증 완료 불가 시 `Verification: BLOCKED` 사용.

---

## Step 1: Plan

`10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}.md` 즉시 생성. plan은 다음을 포함:
- **Key questions**
- **Evidence needed**
- **Scale decision** (direct search vs subagent)
- **Task ledger**
- **Verification log**
- **Decision log**

**Scale decision**은 owner 할당 전에 먼저. "what is X" 형태의 narrow 주제면 **lead-owned direct search only**. researcher subagent 할당 금지.

Plan 쓴 후 **정지하고 사용자 확인 대기**. plan을 짧게 요약하고 묻기:

> `이 deep research 플랜으로 진행할까요? 계속하려면 "yes", 수정할 부분이 있으면 말씀해주세요.`

**확인 전에는** 검색·소스 fetch·subagent spawn·draft·cite·review·deliver 모두 금지. 수정 요청 시 Plan 파일 먼저 업데이트 후 재확인.

---

## Step 2: Scale

**Direct search** 사용 조건:
- Single fact 또는 narrow question ("what is X" explainer 포함)
- 3-10 tool call로 답할 수 있는 수준

"what is X" explainer 주제는 사용자가 **명시적으로** comprehensive coverage / current landscape / benchmarks / production deployment를 요청하지 않는 한 **researcher subagent 금지**. 단순 explainer를 multi-agent survey로 부풀리지 말 것.

**Subagent 사용** 조건 (명확히 도움 될 때만):
- 2-3 항목 직접 비교: `feynman-researcher` × 2
- Broad survey / multi-faceted: × 3-4
- Complex multi-domain: × 4-6

---

## Step 3: Gather Evidence

현재 tool set에 **보이는 tool 이름만** 호출. 웹 검색은 Brave MCP (`mcp__brave-search__brave_web_search`) 또는 Firecrawl. 존재하지 않는 `google:search` 등 호출 금지.

PDF 파싱은 crash-prone이라 본 워크플로우에서 회피. 사용자가 명시적으로 PDF 추출을 요청하지 않는 한 `.pdf` URL 직접 fetch 금지. **metadata, abstract, HTML, 공식 docs, 웹 스니펫 우선**. PDF만 있으면 검색 메타의 PDF URL을 인용하고 full-text PDF parsing을 **BLOCKED**로 표시.

### Direct search 선택 시:
- researcher spawn 건너뛰기
- lead가 직접 검색·fetch
- draft 전 **최소 3가지 distinct 쿼리** (definition/history, mechanism/formula, current usage/comparison)
- 정확한 검색어 기록:
  ```
  10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-research-direct.md
  ```

### Subagent 선택 시:
- researcher별 brief 먼저 파일로 씀: `.plans/{slug}-T1.md`, `-T2.md`, ...
- `Agent()` 호출:
  ```
  Agent({
    subagent_type: "feynman-researcher",
    description: "Research <T1 질문>",
    prompt: ".plans/{slug}-T1.md를 읽고 {slug}-research-web.md 를 작성..."
  })
  ```
- 구체 tool 이름 subagent에게 넣지 말 것 (보이지 않는 tool 가정 금지). "use paper search and web search" 같은 broad guidance만.
- PDF 파서 실패 시 metadata / abstract / web으로 continue하고 PDF parsing은 blocked 마크하도록 지시.

evidence 수집 후 plan ledger + verification log 업데이트. 실패 시 정확히 무엇이 실패했는지 기록 후 blocked/partial draft로 진행.

---

## Step 4: Draft

**Lead가 직접 작성**. synthesis를 위임하지 않는다.

저장:
```
10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-draft.md
```

포함:
- Executive summary
- Findings organized by question/theme
- Evidence-backed caveats and disagreements
- Open questions
- **발명된 소스·결과·figure·벤치마크·image·차트·표 없음**

Citation 전 sweep:
- 모든 critical claim/숫자/figure/표/벤치마크 → 소스 URL / research 노트 / raw artifact 경로 / 스크립트 출력에 매핑
- 미지원 claim 제거 또는 약화
- inference는 inference로 마크

---

## Step 5: Cite

### Direct search mode:
- Lead가 직접 citation 부여
- reachable HTML/doc URL을 available fetch/search tool로 검증
- `.drafts/{slug}-draft.md` → `.drafts/{slug}-cited.md` 로 복사/재작성 (inline citation + Sources 섹션)
- simple direct-search run에서는 `verifier` subagent spawn 금지

### Subagent mode:
- draft 존재 확인 후 `feynman-verifier` 실행 (MANDATORY)
- verifier와 reviewer를 **같은 parallel subagent call에 넣지 말 것**

호출 예시:
```
Agent({
  subagent_type: "feynman-verifier",
  description: "Cite + verify <slug> draft",
  prompt: "Add inline citations to .drafts/{slug}-draft.md using research files as source material. Verify every URL. Write complete cited brief to .drafts/{slug}-cited.md.",
})
```

verifier 반환 후 디스크에서 `.drafts/{slug}-cited.md` 존재 확인. 다른 경로에 썼으면 이동/복사.

---

## Step 6: Review

### Direct search mode:
- lead가 직접 리뷰
- `.drafts/{slug}-verification.md` 에 FATAL / MAJOR / MINOR 결과 + 수행한 검사 기록
- FATAL 이슈는 delivery 전 수정
- simple direct-search run에서는 `reviewer` subagent spawn 금지

### Subagent mode:
- `.drafts/{slug}-cited.md` 존재 확인 후에만 `feynman-reviewer` 실행

호출 예시:
```
Agent({
  subagent_type: "feynman-reviewer",
  description: "Verify <slug> cited brief",
  prompt: "Verify .drafts/{slug}-cited.md. Flag unsupported claims, logical gaps, single-source critical claims, overstated confidence. This is a verification pass, not a peer review.",
})
```

reviewer가 FATAL 이슈 flag하면 **delivery 전 수정 후 한 번 더 리뷰**. MAJOR는 Open Questions에. MINOR는 수용.

**Reviewer 수정 적용 시**: 여러 replacement을 하나의 큰 edit으로 보내지 말 것. 1~3 교정은 작은 localized edit. 그 이상·섹션 재작성·표 재작성은 **corrected full file**을 `.drafts/{slug}-revised.md` 에 write.

**Post-edit 검증 MANDATORY**: edit 후 `rg` / `grep` / `diff` / `wc` / `stat` 또는 targeted read로 old unsupported wording 삭제 확인 + replacement wording 존재 확인. edit/write 실패 시 "fix 적용됨" 기록 금지 — 실패를 plan/provenance에 기록 후 재시도 + 재검증. Provenance는 **post-edit 검증 통과했을 때만** "issue fixed"라고 기록 가능.

Final candidate = `.drafts/{slug}-revised.md` (존재 시) or `.drafts/{slug}-cited.md`.

---

## Step 7: Deliver

Final candidate를 복사:
```
10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md
```

Provenance를 `.provenance.md` 사이드카로 (MANDATORY):
```markdown
# Provenance: <topic>

- **Date:** YYYY-MM-DD
- **Slug:** <slug>
- **Workflow:** deep-research
- **Rounds:** <researcher 호출 횟수>
- **Sources consulted:** <count + list>
- **Sources accepted:** <count + list>
- **Sources rejected:** <dead / unverifiable / removed + 사유>
- **Verification:** PASS | PASS WITH NOTES | BLOCKED
- **Plan:** 10_Raw/07_Scholar/.plans/{date}-{slug}.md
- **Drafts:** .drafts/{slug}-draft.md, -cited.md, -verification.md (+ -revised.md if any)
- **Research files:** .drafts/{slug}-research-*.md
- **Agent calls:** verifier ID, reviewer ID, researcher IDs
```

응답 전 디스크에서 모든 필수 아티팩트 존재 확인. 검증 미완이면 `Verification: BLOCKED` 또는 `PASS WITH NOTES` + 누락 checks 리스트.

Provenance에 "all patches applied" / "all checks pass" / "fixed"라고 쓰려면 **해당 내용을 증명할 rg/grep/read 결과 있어야 함**. 없으면 그 문장 쓰지 말 것.

최종 응답은 짧게: 최종 파일 링크 + provenance 링크 + blocked checks (있으면).

---

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/deepresearch.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/deepresearch.md
- `AGENTS.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/AGENTS.md
