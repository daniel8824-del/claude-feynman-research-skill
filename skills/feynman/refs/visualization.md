---
name: visualization
description: "feynman 산출물의 시각화 스킬 — 차트·다이어그램·HTML 위젯 생성. Pi 원본 writer.md의 Visuals 섹션 원칙 + feynman 스킬 내부에서 직접 실행 가능한 구체 경로. 외부 참조 없이 self-contained."
section: Shared Components
---

# Visualization — feynman 시각화 스킬

이 ref는 feynman refs 중 아무 곳에서든 "차트·그림·다이어그램 필요"할 때 **한 곳만 읽고 바로 실행**하기 위한 자족적 문서.

원본: `getcompanion-ai/feynman/.feynman/agents/writer.md` 의 "Visuals" 섹션 원칙 + feynman 스킬 내부 실행 경로.

---

## 대원칙 (Pi 원본 그대로)

1. **Evidence-bound**: research 파일에 있는 정량 데이터로만 차트. 발명·추정 금지.
2. **Source URL·artifact path 포함 caption**: 모든 visual에 해당 data source·script·research 파일 참조.
3. **Structure-supported Mermaid only**: architecture·pipeline 다이어그램은 evidence가 구조를 지원할 때만.
4. **No decoration**: 이해를 materially 향상시킬 때만 visual 사용. 장식용 금지.
5. **Result-provenance sweep**: 모든 수치·표·그림·benchmark은 verifier가 다시 추적.
6. **No aesthetic laundering**: 근거보다 깔끔해 보이게 만들지 않음.

---

## 언제 어떤 visual을 쓰는가

| 상황 | 도구 | 이유 |
|---|---|---|
| 정량 비교 · benchmark · 트렌드 | **Python 차트 (matplotlib/plotly)** | 숫자 정확 표현 |
| architecture · pipeline · flow | **Mermaid** (CC 네이티브) | 구조 명확, inline 렌더링 |
| 인터랙티브 비교 | **HTML artifact** | 복수 차원 탐색 |
| 간단한 비교표 | **Markdown table** | 차트 overkill일 때 |

---

## Method 1: Python 차트 (matplotlib / plotly)

**용도**: 벤치마크 막대그래프, 선형 추이, 분포(히스토그램·KDE), 산점도, heatmap.

### 실행 방법 (feynman 자족)

bash에서 python heredoc 직접 호출:
```bash
python3 <<'PY'
import matplotlib
matplotlib.use('Agg')  # non-interactive (headless)
import matplotlib.pyplot as plt
import numpy as np

# --- 데이터는 research 파일에서만 인용 ---
benchmarks = ['MATH-500', 'AIME 2024', 'GPQA Diamond']
non_reasoning = [73.8, 11.4, 39.4]   # arXiv:2508.18255 Table 3
reasoning    = [96.3, 81.9, 70.5]    # 같은 출처

# --- 차트 ---
x = np.arange(len(benchmarks))
fig, ax = plt.subplots(figsize=(8, 5))
ax.bar(x - 0.2, non_reasoning, 0.4, label='Non-reasoning (N)')
ax.bar(x + 0.2, reasoning,     0.4, label='Reasoning (R)')
ax.set_xticks(x); ax.set_xticklabels(benchmarks)
ax.set_ylabel('Score (%)'); ax.set_title('Hermes 4 — [1] Table 3')
ax.legend(); plt.tight_layout()

plt.savefig('10_Raw/07_Scholar/.drafts/<slug>-fig-benchmark.png', dpi=120)
PY
```

산출 위치: `10_Raw/07_Scholar/.drafts/<slug>-fig-<name>.png` — draft 단계에서 .drafts/, 최종 산출로 승격 시 `{date}-{slug}-fig<N>-<name>.png`로 리네임.

### 의존성
- `matplotlib` (기본). 고급: `plotly` (인터랙티브 HTML 출력), `seaborn` (통계 차트).
- 설치: `pip install matplotlib numpy` (WSL에 이미 있는 경우 많음).
- 없으면 bash에서 `pip install matplotlib` 또는 Mermaid 대체.

### 금지
- 존재하지 않는 수치로 "illustrative" 차트 생성
- "simulated" · "representative" caption으로 실제 데이터 없이 차트 삽입
- 근거 없는 trend line·regression 추가

---

## Method 2: Mermaid (CC 네이티브, 설치 불필요)

**용도**: 에이전트 파이프라인, 데이터 플로우, 아키텍처 도식, 상태 기계, 의사결정 트리.

### 실행 방법

markdown 본문에 직접 fence block:
````markdown
```mermaid
flowchart LR
  researcher[feynman-researcher\nresearch.md] --> writer[feynman-writer\ndraft.md]
  writer --> verifier[feynman-verifier\ncited.md]
  verifier --> reviewer[feynman-reviewer\nreview.md]
  reviewer --> final{최종 아티팩트}
```
````

Obsidian은 Mermaid 자동 렌더. GitHub/Markdown preview도 동일.

### 적용 범위
- Sequence · flowchart · class · state · ER · gantt · pie 지원
- 복잡한 경우는 Mermaid 대신 Python으로 그래프(networkx + matplotlib) 권장

### 금지
- Evidence 없이 구조 상상 (예: "Transformer 내부" 다이어그램을 논문 읽지 않고 그리기)

---

## Method 3: HTML artifact (인터랙티브)

**용도**: 복수 차원 비교, hover 정보, 필터·슬라이더가 이해에 materially 기여할 때.

### 실행 방법

bash로 HTML 파일 생성 + Chart.js / D3 CDN 사용:
```bash
cat > 10_Raw/07_Scholar/.drafts/<slug>-interactive.html <<'HTML'
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
  <canvas id="c" width="800" height="400"></canvas>
  <script>
    // 데이터는 research 파일에서만
    const data = { /* ... */ };
    new Chart(document.getElementById('c'), { type: 'bar', data });
  </script>
</body>
</html>
HTML
```

Obsidian은 HTML 파일 직접 렌더 안 함 → **이미지화 권장**: headless chromium으로 스크린샷. 또는 HTML은 참고용 artifact로만 두고 볼트 본문엔 PNG 포함.

### 금지
- 외부 서버에 데이터 업로드 (privacy·provenance)
- CDN 없이 실행되는 로컬 HTML이면 볼트 동기화 시 링크 깨짐 주의

---

## 최종 산출물에 visual 포함하는 규칙

1. **파일명 규칙**: `{date}-{slug}-fig<N>-<descriptor>.png` — A 작업의 이미지 리네임 규칙과 동일.
2. **Markdown 링크**: 같은 폴더 상대경로 `![caption](filename.png)`.
3. **Caption 필수 요소**:
   - 짧은 설명
   - Source 인용: `(출처: [N] 논문 Table M / research 파일 경로 / 생성 script 경로)`
4. **`.drafts/` → 최종 승격**: `bin/feynman-to-vault.sh`가 이 리네임·링크 재기입 자동화.

---

## Provenance 사이드카 통합

Visualization 있는 산출물의 provenance는 각 visual마다 다음 기록:

```markdown
## Figures

| File | Type | Data Source | Script |
|---|---|---|---|
| {date}-{slug}-fig1-dist.png | matplotlib | [research-<topic>.md §3] | `.drafts/<slug>-fig1.py` |
| {date}-{slug}-fig2-flow.mermaid | Mermaid inline | [본문 §4.2 설명] | (inline markdown) |
```

---

## 관련 참조

- Pi 원본 `.feynman/agents/writer.md` — Visuals 섹션
- `paper-writing.md` — draft 단계의 시각화 타이밍
- `source-comparison.md` — 매트릭스 차트 사용 예
- `bin/feynman-to-vault.sh` — figure 리네임 자동화

---

## 원칙 재확인 (stop sign)

차트를 만들기 전 세 번 물어야 함:
1. **이 visual이 이해에 materially 기여하는가?** 아니면 삭제.
2. **모든 수치가 research 파일에 있는가?** 아니면 TODO/BLOCKED.
3. **caption에 source URL이나 script path가 있는가?** 아니면 verifier가 나중에 제거.
