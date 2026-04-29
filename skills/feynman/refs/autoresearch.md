---
name: autoresearch
description: "자율 실험 루프 — 아이디어 시도, 결과 측정, 성공은 유지 실패는 폐기, 반복. Pi 원본(prompts/autoresearch.md) 이식. OMC /autoresearch 의존 제거, feynman 내부 자족."
args: "<idea>"
section: Research Workflows
---

# Autoresearch — `/feynman autoresearch <idea>`

원본: `getcompanion-ai/feynman/prompts/autoresearch.md` 의 완전 이식.

---

## Daniel 볼트 저장 경로 override

Pi 원본은 작업 디렉토리 루트에 직접. 우리는 `10_Raw/07_Scholar/` 기반:

| Pi 원본 | Daniel 볼트 |
|---|---|
| `autoresearch.md` (세션 로그) | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-autoresearch.md` |
| `autoresearch.jsonl` (iteration 로그) | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-autoresearch.jsonl` |
| `autoresearch.sh` (실행 스크립트) | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-autoresearch.sh` |
| `CHANGELOG.md` | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-CHANGELOG.md` |
| 최종 보고 | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-autoresearch.md` + `.provenance.md` |

---

## Workflow (4단계)

### Step 1 — Gather

이전 세션 artifact(`autoresearch.md`, `autoresearch.jsonl`) 이미 존재 시: 사용자에게 resume/fresh 확인.
`CHANGELOG.md` 존재 시 최신 관련 entry 먼저 읽고 resume.

새 세션이면 사용자에게 수집:
- **최적화 대상** (test speed, bundle size, training loss, build time 등)
- **benchmark command** (실행 명령어)
- **metric 이름/단위/방향** (lower/higher is better)
- **변경 범위 파일** (in-scope files)
- **최대 iteration 수** (기본: 20)

### Step 2 — Environment

사용자에게 **어디서** 실행할지 확인:

| 환경 | 설명 | CC 자족 여부 |
|---|---|---|
| **Local** | 현재 working directory | ✅ |
| **New git branch** | 브랜치 생성 후 격리 | ✅ (git 사용 가능 시) |
| **Virtual environment** | venv/conda 격리 | ✅ |
| **Docker** | Docker container 격리 | ✅ (Docker 설치 시) |
| **Modal** | Modal 서버리스 GPU (`modal run`). 버스트 GPU 벤치 적합. persistent state 필요 없을 때. | 🟠 **cli-handoff 경유** |
| **RunPod** | RunPod GPU pod via `runpodctl` + SSH. persistent state·큰 데이터셋·SSH 필요 시. | 🟠 **cli-handoff 경유** |

**CC 자족 범위**: Local / git branch / venv / Docker는 feynman 내부에서 bash로 완결. Modal/RunPod는 Pi CLI 경로(`refs/cli-handoff.md`)로 위임.

명확한 답 전 진행 금지.

### Step 3 — Confirm

loop 시작 전 full plan 제시:
```
Optimization target: [metric] ([direction])
Benchmark command:   [command]
Files in scope:      [files]
Environment:         [chosen environment]
Max iterations:      [N]
```

사용자 confirm 후에만 시작.

### Step 4 — Run

세션 초기화: `autoresearch.md` / `autoresearch.sh` 생성, baseline 실행, loop 시작.

**각 iteration 루프** (pi-autoresearch 로직 재현):
```
edit → commit → run_experiment → log_experiment → keep OR revert → next
```

중단 조건: interrupted / maxIterations 도달.

Baseline과 의미 있는 iteration milestone 후 `CHANGELOG.md`에 짧은 entry append:
- 무엇이 바뀌었는가
- 어떤 metric 결과가 관찰됐는가
- 무엇이 실패했는가
- 다음 step

---

## Key tools (CC 매핑)

| Pi 도구 | CC 구현 방법 |
|---|---|
| `init_experiment` | bash 스크립트 최초 실행 — 세션 config(name, metric, unit, direction) 기록 |
| `run_experiment` | bash으로 benchmark command 실행, stdout/stderr capture, wall-clock 측정 |
| `log_experiment` | bash으로 result `jsonl`에 append + git auto-commit + dashboard(notes/) update |

→ `pi-autoresearch` 패키지 기능은 CC에서 **bash + git으로 완전 재현 가능**. Pi 런타임 없어도 루프 돈다.

**pi-autoresearch 패키지 자체가 필요한 고급 기능**(병렬 실험, 통계 분석, 자동 tuning):
→ `cli-handoff` 경유로 Pi CLI `feynman autoresearch "<idea>"` 호출.

---

## Subcommands

- `/feynman autoresearch <idea>` — 시작 또는 resume
- `/feynman autoresearch off` — 루프 중단 (데이터 보존)
- `/feynman autoresearch clear` — 모든 state 삭제 후 fresh 시작

---

## 최종 산출물

loop 완료 시 `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}-autoresearch.md` 최상단 callout 3개 (Daniel MANDATORY):
```
> [!abstract] 수집 이유
> [!note] 내 관점 (optimization 관점 — 성공/실패 패턴)
> [!tip] 한 줄 통찰 (eli5)
```

그 아래:
- `## 목표` — metric/direction/budget
- `## 환경` — 선택한 환경 + 이유
- `## Iteration 요약` — 표 (iter / change / metric / kept?)
- `## 최종 최적값` — 최고 metric + 해당 iteration + reproducibility 명령
- `## 실패 패턴` — 반복적으로 실패한 변경 유형
- `## Sources` — 사용한 research 파일 · 공식 문서

Frontmatter: `source_type: autoresearch`, `iterations_run: N`, `best_metric: V`.

## 저장 후

```bash
qmd update && qmd embed
```

---

## 원본 참조
- `prompts/autoresearch.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/autoresearch.md
- Pi CLI 서브커맨드: `feynman autoresearch <idea>` (pi-autoresearch 패키지 활용 — cli-handoff 경유)
