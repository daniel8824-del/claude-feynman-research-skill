---
name: replicate
description: "논문·claim·benchmark의 재현(replication) 워크플로우 — 재현 계획 수립, 환경 선택, 실행, 결과 기록. Pi 원본(prompts/replicate.md) 이식. Plan-only 모드는 agent 내부 완결, Modal/RunPod는 cli-handoff 경유."
args: "<paper>"
section: Research Workflows
---

# Replicate — `/feynman replicate <paper>`

원본: `getcompanion-ai/feynman/prompts/replicate.md` 의 완전 이식.

---

## Daniel 볼트 저장 경로

| 산출물 | 경로 |
|---|---|
| Replication plan | `10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}-replication.md` |
| Experiment scripts | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-scripts/` |
| Raw outputs (logs, metrics) | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-outputs/` |
| 최종 replication report | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-replication.md` |
| Provenance | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-replication.provenance.md` |

---

## Workflow (5단계)

### 1. Extract — `feynman-researcher` 호출

타겟 논문과 linked code에서 구현 세부를 추출. `CHANGELOG.md` 있으면 resume 전 최신 관련 entry 읽기.

`feynman-researcher` 전달:
- 논문 identifier(arXiv ID/URL), repo URL
- 추출 대상: method/algorithm · defaults(hyperparameters) · metrics · data handling(split·preprocess·augment) · environment(python/library 버전)
- `alpha code <github-url>` 활용 가능

### 2. Plan — lead 직접

필요한 것 결정: code·datasets·metrics·environment. 다음을 **명시적으로** 구분:
- **Verified**: 논문·repo 모두에 명확
- **Inferred**: 간접 증거로 추정
- **Missing**: 보고 안 됨, 기본값·추측 필요
- **Decision checks**: 각 check의 test oracle — "재현 성공" 판정 기준

계획 저장: `10_Raw/07_Scholar/.plans/{date}-{slug}-replication.md`.

### 3. Environment — 사용자 선택 (실행 전 MANDATORY)

실행 전 사용자에게 **어디서** 돌릴지 확인 (기본값 금지 — 돈·시간·오염 위험):

| 환경 | 설명 | Agent kit 지원 |
|---|---|---|
| **Local** | 현재 working directory에서 실행 | ✅ agent 내부 |
| **Virtual environment** | venv/conda 격리 환경 | ✅ agent 내부 (bash) |
| **Docker** | Docker container 격리 | ✅ agent 내부 (bash, Docker 설치 시) |
| **Modal** | Modal 서버리스 GPU. `modal run <script.py>`. 버스트 GPU 적합. `modal setup` 필요. | 🟠 **cli-handoff 경유** — `refs/cli-handoff.md` 참조 |
| **RunPod** | RunPod GPU pod + SSH. 장시간 실험·persistent storage 적합. `runpodctl` + `RUNPOD_API_KEY` 필요. | 🟠 **cli-handoff 경유** |
| **Plan only** | 계획만, 실행 없음 | ✅ agent 내부 — **기본 추천** |

**Agent kit 자족성**: Plan-only / Local / venv / Docker는 feynman 스킬 내부에서 완결. Modal/RunPod는 Pi CLI가 더 잘 다룸 → `cli-handoff.md` 경로로 위임.

사용자 명시 확인 전 `pip install`·training·experiment 실행 **금지**.

### 4. Execute — 선택한 환경에서 수행

사용자가 실행 환경을 골랐으면:
- Scripts: `10_Raw/07_Scholar/.drafts/{date}-{slug}-scripts/run.py` 등
- Raw outputs: `10_Raw/07_Scholar/.drafts/{date}-{slug}-outputs/{run_id}/`
- Reproducible layout (seed, command, timestamp 기록)

**재현 판정 금지 조건**:
- 계획된 checks가 실제 통과하지 않았는데 "replicated" 주장 불가
- BLOCKED 케이스도 report 작성(보편 원칙)

### 5. Log — CHANGELOG.md 누적

resumable work는 `CHANGELOG.md`에 entry append:
- 진행·실패 시도·검증 결과·blocker
- 중단 전 durable state 저장

작은 one-shot은 CHANGELOG 생성 금지.

### 6. Report — 최종

`10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-replication.md` 최상단 callout 3개 (Daniel MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점 (replicator 관점 — verified / inferred / missing 판단)
> [!tip] 한 줄 통찰 (eli5)
```

그 아래:
- `## 핵심 요약` — 재현 여부(success / partial / blocked / plan-only), 핵심 불일치
- `## 논문 claim vs 실험 결과` — 표로
- `## 실행 환경` — 선택한 환경 + 이유
- `## Scripts & Outputs` — 실제 경로
- `## Reproduction risk assessment` — 재현 불가 risk
- `## Sources` — 논문 URL + repo URL + dataset URL

Frontmatter: `source_type: replicate`, `replication_status: success | partial | blocked | plan-only`.

## Provenance 사이드카

`{date}-{slug}-replication.provenance.md`:
- 논문 ID, repo commit hash, dataset hash
- Extract 단계에서 verified/inferred/missing 라벨 그대로
- 실행 환경, seed, library 버전
- CHANGELOG entry 요약

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/replicate.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/replicate.md
- Pi CLI 서브커맨드: `feynman replicate <paper>` (Modal/RunPod 필요 시 cli-handoff 경유)
