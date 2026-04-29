---
name: summarize
description: "RLM(Research-LM) 패턴 대용량 요약. URL·로컬 파일·PDF를 char-boundary windowing으로 요약하여 context rot 방지. Pi 원본(prompts/summarize.md) 이식."
args: "<source> [--window-size <chars>] [--overlap <chars>] [--tier1-threshold <chars>] [--tier2-threshold <chars>]"
section: Research Workflows
---

# Summarize — `/feynman summarize <source>`

원본: `getcompanion-ai/feynman/prompts/summarize.md` 의 완전 이식.

---

## Daniel 볼트 저장 경로 override (Pi 기본값 → 볼트)

Pi 원본은 `outputs/` 사용. 우리는 `10_Raw/07_Scholar/` 기반:

| Pi 원본 경로 | Daniel 볼트 경로 |
|---|---|
| `outputs/.notes/<slug>-raw.txt` | `10_Raw/07_Scholar/.notes/<slug>-raw.txt` |
| `outputs/.notes/<slug>-notes.md` | `10_Raw/07_Scholar/.notes/<slug>-notes.md` |
| `outputs/.notes/<slug>-chunk-NNN.txt` | `10_Raw/07_Scholar/.notes/<slug>-chunk-NNN.txt` |
| `outputs/<slug>-summary.md` (최종) | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-summary.md` + `.provenance.md` 사이드카 |

---

## 왜 RLM 패턴인가

표준 요약은 전체 문서를 context에 주입. ~15k 토큰 초과 시 초반 내용이 손상(context rot). 이 워크플로우는 문서를 디스크에 external variable로 두고 **bounded window만 읽음** — context 압력은 문서 크기가 아니라 window 크기에 비례.

Tier 1(임계치 미만)은 의도적 예외: 짧은 입력은 직접 주입이 안전, 윈도우 읽기는 불필요한 friction.

---

## Runtime knobs (컨텍스트 윈도우 제어)

인라인 플래그와 환경변수 둘 다 지원하여 run별·전역 튜닝 가능:

- `--window-size <chars>` 또는 `FEYNMAN_SUMMARIZE_WINDOW_CHARS` (기본: `6000`)
- `--overlap <chars>` 또는 `FEYNMAN_SUMMARIZE_OVERLAP_CHARS` (기본: `500`)
- `--tier1-threshold <chars>` 또는 `FEYNMAN_SUMMARIZE_TIER1_THRESHOLD` (기본: `8000`)
- `--tier2-threshold <chars>` 또는 `FEYNMAN_SUMMARIZE_TIER2_THRESHOLD` (기본: `60000`)

규칙:
- 인라인 플래그가 환경변수 우선.
- `window-size > overlap`, `tier1-threshold < tier2-threshold` 검증 — 위반 시 설정 오류로 중단.
- run 시작 시 해결값 한 번 로깅: `[summarize] config window=<w> overlap=<o> tier1=<t1> tier2=<t2>`.

---

## Step 1 — Fetch, validate, measure

tier 로직 진입 전 모든 guard 수행. 여기서 실패는 저렴, Tier 3 중간에서 실패는 비쌈.

- **GitHub repo URL** (`https://github.com/owner/repo` — 정확히 4 slashes): raw README로 대체. `https://raw.githubusercontent.com/{owner}/{repo}/main/README.md` 시도 후 `/master/README.md`. repo HTML 페이지는 사용자가 원하는 문서 아님.
- **Remote URL**: `curl -sL -o 10_Raw/07_Scholar/.notes/<slug>-raw.txt <url>`. fetch_content·WebFetch 사용 **금지** — 반환값이 context로 직접 들어가 RLM 외부변수 원칙 위배.
- **Local file 또는 PDF**: `10_Raw/07_Scholar/.notes/<slug>-raw.txt`로 복사·추출. PDF는 `pdftotext` 등으로 텍스트 추출 후 측정.
- **Empty/failed fetch**: fetch 후 파일 < 50 bytes면 중단하고 사용자에 오류 표시 — tier 선택 진행 금지.
- **Binary content**: > 1 KB인데 readable text < 100자면 중단하고 binary/미추출 알림.
- **Existing output**: `10_Raw/07_Scholar/{date}-<slug>-summary.md` 이미 존재하면 덮어쓸지 다른 slug 쓸지 사용자 확인. 확인 전 진행 금지.

디코딩된 text character 수 측정 (bytes 아님 — UTF-8 multi-byte 과대계산). 로그: `[summarize] source=<source> slug=<slug> chars=<count>`

---

## Step 2 — Choose tier

| Chars | Tier | Strategy |
|---|---|---|
| < `<tier1-threshold>` | 1 | Direct read — 전체 content context 진입 (짧은 입력 안전) |
| `<tier1-threshold>` – `<tier2-threshold>` | 2 | RLM-lite — windowed bash 추출, 점진적 notes를 디스크에 |
| > `<tier2-threshold>` | 3 | Full RLM — bash chunking + 병렬 `feynman-researcher` 서브에이전트 |

로그: `[summarize] tier=<N> chars=<count>`

---

## Tier 1 — Direct read

`10_Raw/07_Scholar/.notes/<slug>-raw.txt`를 전체 Read. 출력 포맷대로 직접 요약. `10_Raw/07_Scholar/{date}-<slug>-summary.md`에 저장.

---

## Tier 2 — RLM-lite windowed read

문서는 디스크에 잔존. `<window-size>`-char 윈도우를 bash로 추출:

```python
# WHY f.seek/f.read: Read 도구는 line offset. char-boundary windowing은 bash 필수.
with open("10_Raw/07_Scholar/.notes/<slug>-raw.txt", encoding="utf-8") as f:
    f.seek(n * <window-size>)
    window = f.read(<window-size>)
```

각 윈도우마다:
1. Key claim과 evidence 추출.
2. 다음 윈도우 읽기 **전** `10_Raw/07_Scholar/.notes/<slug>-notes.md`에 append. 이것이 checkpoint — 세션 중단 시 처리된 window들은 생존.
3. 로그: `[summarize] window <N>/<total> done`

`<slug>-notes.md`를 최종 `{date}-<slug>-summary.md`로 합성.

---

## Tier 3 — Full RLM parallel chunks

각 chunk는 **fresh `feynman-researcher` 서브에이전트 context window**를 받음 — 어떤 서브에이전트도 `<window-size>` 이상 보지 않으므로 context rot 불가능.

WHY overlap 중요: 학술 논문은 chunk 경계를 가로지르는 multi-sentence argument 포함. 설정된 overlap은 경계 claim이 최소 하나의 인접 chunk에 완전히 나타나도록 보장.

### 3a. 문서 chunk

```python
import os
os.makedirs("10_Raw/07_Scholar/.notes", exist_ok=True)

with open("10_Raw/07_Scholar/.notes/<slug>-raw.txt", encoding="utf-8") as f:
    text = f.read()

chunk_size, overlap = <window-size>, <overlap>
chunks, i = [], 0
while i < len(text):
    chunks.append(text[i : i + chunk_size])
    i += chunk_size - overlap

for n, chunk in enumerate(chunks):
    # Zero-pad index so files sort correctly (chunk-002 before chunk-010)
    with open(f"10_Raw/07_Scholar/.notes/<slug>-chunk-{n:03d}.txt", "w", encoding="utf-8") as f:
        f.write(chunk)

print(f"[summarize] chunks={len(chunks)} chunk_size={chunk_size} overlap={overlap}")
```

### 3b. Spawning 전 confirm

짧게 요약: "소스 ~<chars> chars → <N> chunks → <N> `feynman-researcher` 서브에이전트. 몇 분 걸릴 수 있음." 그 후 자동 진행. 사용자가 명시적 확인을 요청하지 않는 한 proceed 응답 대기 금지.

### 3c. `feynman-researcher` 서브에이전트 dispatch

각 chunk에 1개 `feynman-researcher` agent 호출 (병렬, concurrency 4 권장). 전달 지시:
```
Read ONLY `10_Raw/07_Scholar/.notes/<slug>-chunk-NNN.txt`.
Extract: (1) key claims, (2) methodology/technical approach, (3) cited evidence.
Do NOT use WebSearch or fetch external URLs — this is single-source summarization.
If a claim appears to start or end mid-sentence at file boundary, mark "BOUNDARY PARTIAL".
Write to `10_Raw/07_Scholar/.notes/<slug>-summary-chunk-NNN.md`.
```

### 3d. Aggregate

모든 서브에이전트 반환 후, 예상되는 `<slug>-summary-chunk-NNN.md`가 모두 존재하는지 검증. 누락 chunk index는 출력의 Coverage gaps 섹션에 기록. 부분 coverage로 중단 금지 — gap 명시된 부분 요약이 요약 없음보다 유용.

합성 시:
- **Deduplicate**: 여러 chunk에 있는 claim은 하나로 — 가장 완전한 formulation 유지.
- **Boundary conflict 해소**: 인접 chunk 간 모순은 supporting context가 더 많은 쪽 선호.
- **BOUNDARY PARTIAL marker 제거**: 이웃 chunk에 완전 버전이 있는 경우.

최종 저장: `10_Raw/07_Scholar/{YYYY-MM-DD}-<slug>-summary.md`.

---

## 출력 포맷 (모든 Tier 공통)

`10_Raw/07_Scholar/{YYYY-MM-DD}-<slug>-summary.md` 본문 최상단 callout 3개 (Daniel MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점
> [!tip] 한 줄 통찰 (eli5)
```

그 아래 Pi 원본 구조:
```markdown
# Summary: [문서 제목 또는 source filename]

**Source:** [URL or file path]
**Date:** [YYYY-MM-DD]
**Tier:** [1 / 2 (N windows) / 3 (N chunks)]

## Key Claims
[3-7개의 가장 중요한 주장, bullet 각 1개]

## Methodology
[접근·데이터셋·평가·baseline — 비연구 문서는 생략]

## Limitations
[source가 명시적으로 flag한 약점·미완·out-of-scope]

## Verdict
[한 단락: 이 문서가 입증한 것, 신뢰도, 누가 읽어야 하는지]

## Sources
1. [Title or filename] — [URL or file path]

## Coverage gaps *(Tier 3 only — 모든 chunk 성공 시 생략)*
[누락 chunk index와 대략적 byte range]
```

Frontmatter `source_type: summarize_rlm` (Tier 명시), `tier_used: 1|2|3`.

중단 전 디스크에서 `{date}-<slug>-summary.md` 존재 검증.

Sources에는 Step 1에서 도달 가능함이 확인된 single source만. constructed URL 없으므로 verifier subagent 불필요.

## Provenance 사이드카

`{YYYY-MM-DD}-<slug>-summary.provenance.md`:
- Source URL/path, tier 결정 로직, window/chunk 수, 각 단계 log 복사
- Tier 3의 경우: dispatch된 서브에이전트 수, 누락 chunk, boundary partial 수

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/summarize.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/summarize.md
- Pi CLI 서브커맨드: `feynman summarize <source>` (CC 미지원 대용량이면 cli-handoff 경유)
