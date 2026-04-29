# feynman 스킬 이식/제외 매핑

원본 `getcompanion-ai/feynman` (feynman.is, MIT) 저장소에는 `skills/` 아래 19개 스킬 + `prompts/` 아래 12개 슬래시 커맨드가 있다. 본 문서는 각 자산의 agent kit 이식 상태를 관리한다.

**설계 원칙 (2026-04-23 확정)**: OMC 의존성 최소화 + Pi 시스템 자산을 최대한 그대로 활용. feynman 네임스페이스는 자기완결적으로 동작.

---

## ✅ 이식 완료 (15개 workflow refs + 4개 에이전트 + 1개 스크립트)

### Research workflows (11개)

| Pi 원본 | 우리 ref | Pi CLI 서브커맨드 |
|---|---|---|
| `prompts/lit.md` + `skills/literature-review/` | `refs/literature-review.md` | `feynman lit <topic>` |
| `prompts/draft.md` + `skills/paper-writing/` | `refs/paper-writing.md` | `feynman draft <topic>` |
| `prompts/review.md` + `skills/peer-review/` | `refs/peer-review.md` | `feynman review <artifact>` |
| `prompts/compare.md` + `skills/source-comparison/` | `refs/source-comparison.md` | `feynman compare <topic>` |
| `prompts/audit.md` + `skills/paper-code-audit/` | `refs/paper-code-audit.md` | `feynman audit <item>` |
| `prompts/deepresearch.md` + `skills/deep-research/` | `refs/deep-research.md` | `feynman deepresearch <topic>` |
| `skills/eli5/SKILL.md` | `refs/eli5.md` | (inline) |
| `skills/alpha-research/SKILL.md` | `refs/alpha-research.md` | (`alpha` CLI) |
| `prompts/summarize.md` | `refs/summarize.md` | `feynman summarize <source>` |
| `prompts/replicate.md` + `skills/replication/` | `refs/replicate.md` | `feynman replicate <paper>` |
| `prompts/autoresearch.md` + `skills/autoresearch/` | `refs/autoresearch.md` | `feynman autoresearch <idea>` |

### Project / Session (2개)

| Pi 원본 | 우리 ref | 구현 |
|---|---|---|
| `prompts/watch.md` + `skills/watch/` | `refs/watch.md` | agent scheduler 또는 cron / `feynman watch` 경로 동시 지원 |
| `prompts/jobs.md` | `refs/jobs.md` | agent task list + 쉘 `pgrep`·runtime task artifacts |

### Adapter 고유 신규 (1개)

| 우리 ref | 역할 |
|---|---|
| `refs/cli-handoff.md` | Pi CLI subprocess 호출 + 산출물 볼트 이관 통합 패턴 (현재 agent가 Pi CLI를 필요시 불러 쓰기) |

### 공유 컴포넌트 (1개)

| 우리 ref | 역할 |
|---|---|
| `refs/visualization.md` | 차트·다이어그램·HTML 생성 스킬 (Pi `.feynman/agents/writer.md` Visuals 섹션 + feynman 내부에서 바로 실행하는 구체 경로) |

### Custom agents (4개)

`~/.claude/agents/feynman-{researcher,writer,verifier,reviewer}.md` — Pi `.feynman/agents/*.md` 본문 그대로 + Claude Code YAML 헤더(`name`, `description`, `tools`, `model`).

### 운영 스크립트 (1개)

| 파일 | 역할 |
|---|---|
| `bin/feynman-to-vault.sh` | Pi CLI 산출물 → 선택한 vault/output root 이관. figure 리네임 + 이미지 링크 재기입 + optional qmd update |

---

## ❌ 이식 제외 (5개) — 외부 인프라·Pi 전용

| Pi 원본 | 블로커 | 접근 경로 |
|---|---|---|
| `skills/modal-compute/` | Modal GPU 클라우드 유료 구독 필요 | 필요 시 Modal CLI 직접 호출 (bash) 또는 **`cli-handoff` 경유 Pi CLI** |
| `skills/runpod-compute/` | RunPod GPU + SSH + API key | 동일 — CLI 직접 또는 cli-handoff |
| `skills/docker/` | Docker daemon + 전용 이미지 | bash `docker run` 직접 |
| `skills/preview/` | Pi CLI UI 전용 (browser/PDF preview) | Obsidian에서 산출물 직접 열기 |
| `skills/contributing/` | feynman 저장소 기여자 가이드 | 이식 대상 아님 (원본 저장소에만 존재) |

### 기타 Pi 전용 자산 (이식 대상 아님)

| 자산 | 이유 |
|---|---|
| `prompts/log.md` | 짧은 세션 로그 프롬프트 — 각 agent의 session handoff 기능으로 대체. Daniel vault profile은 `30_Claude/01_Sessions/` 사용 |
| `extensions/research-tools.ts` | Pi `ExtensionAPI` 타입 의존 — Pi runtime 바인딩, 이 kit 직접 이식 대상 아님 |
| `metadata/commands.mjs` | Pi CLI 자체 명령 메타데이터 — Pi 전용 |
| `.feynman/runtime-workspace.tgz` | Pi 런타임 부트스트랩 tarball — CC 무관 |
| `.feynman/themes/*` | Pi UI 테마 — CC 무관 |
| `scripts/*.mjs` | Pi 패키지 빌드·유지보수 (clean-publish, build-native 등) — CC 무관 |

### Pi 서브스킬 중 대응 있는 것

`skills/autoresearch/` / `skills/watch/` / `skills/session-log/` / `skills/session-search/` / `skills/jobs/` 는 모두 해당 `prompts/*.md` 이식으로 커버되거나(autoresearch, watch, jobs) Daniel vault profile로 대체됨(session-log → 30_Claude/01_Sessions/, session-search → qmd-search).

---

## 📊 이식 전후 커버리지

| 항목 | 원본 feynman (풀 설치) | Agent kit |
|---|---|---|
| 연구 워크플로우 | 12개 prompts | **15개 workflow refs/** (prompts/skills 통합 + adapter 고유 `cli-handoff` + shared `visualization`) |
| 4개 에이전트 | Pi subagent (Pi runtime 전용) | **Claude Code custom agents 4개** (Pi 원본 프롬프트 그대로, `~/.claude/agents/feynman-*`) |
| 시각화 원칙 | `.feynman/agents/writer.md` Visuals | `refs/visualization.md` (Pi 원칙 + agent 실행 경로 self-contained) |
| OMC 의존 | — | **0%** — `feynman-*` custom agents로 완전 자족 |
| Pi runtime 의존 | 100% | 0% (agent refs + optional feynman-* agents 완결) |
| Pi CLI 호출 지원 | 네이티브 | **`cli-handoff.md` 경유 — 필요 시에만** |
| Provenance 사이드카 | `outputs/<slug>.provenance.md` | 사용자 output root의 sidecar. Daniel profile은 `10_Raw/07_Scholar/{date}-{slug}.provenance.md` |
| 산출물 경로 | `outputs/` / `papers/` / `notes/` | 기본은 사용자 지정 output root. Daniel profile은 `10_Raw/07_Scholar/` + `40_Study/.../` |
| 3대 callout 필수 | ✗ (원본 없음) | Daniel profile에서만 적용 (수집 이유 / 내 관점 / 한 줄 통찰) |

**결론**: 연구·강의·블로그·세특 활용 맥락에서 **Pi 원본의 연구 의도(source-grounded, cites every claim, 4-agent pipeline, provenance audit, BLOCKED 처리)를 보존**하면서, 범용 agent kit으로 분리했다. Daniel vault profile은 선택적으로 `10_Raw/07_Scholar` + 3대 callout + frontmatter 표준 + qmd 인덱싱을 얹는다. GPU·Docker 전용 스킬만 제외.

---

## 원본 상대 경로 → CC 경로 매핑 (종합)

| 원본 경로 | Daniel vault profile 경로 |
|---|---|
| `outputs/<slug>/.plans/<slug>.md` | `10_Raw/07_Scholar/.plans/{YYYY-MM-DD}-{slug}.md` |
| `outputs/<slug>/.drafts/<slug>-draft.md` | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-draft.md` |
| `outputs/<slug>/.drafts/<slug>-cited.md` | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-cited.md` |
| `outputs/<slug>/.drafts/<slug>-verification.md` | `10_Raw/07_Scholar/.drafts/{YYYY-MM-DD}-{slug}-verification.md` |
| `outputs/<slug>.md` (최종) | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md` |
| `papers/<slug>.md` | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.md` (`source_type: paper_writing`) |
| `outputs/<slug>.provenance.md` | `10_Raw/07_Scholar/{YYYY-MM-DD}-{slug}.provenance.md` |
| `outputs/.notes/<slug>-*.txt` (summarize RLM) | `10_Raw/07_Scholar/.notes/<slug>-*.txt` |
| `notes/session-logs/*` | `30_Claude/01_Sessions/session-{date}-{slug}.md` (Daniel vault profile) |
| `CHANGELOG.md` (lab notebook) | `30_Claude/00_Meta/log.md` + autoresearch/replicate run 내부 CHANGELOG |
| `.feynman/agents/*.md` | `~/.claude/agents/feynman-*.md` (Claude Code custom agent) |
| `outputs/fig*.png` (Pi CLI 산출) | `bin/feynman-to-vault.sh`로 `10_Raw/07_Scholar/{date}-{slug}-fig<N>-<name>.png` 재기입 |

`seteuk` wrapper 경유 시: `10_Raw/07_Scholar/` → `40_Study/{student}/knowledge_bases/{과목}/{단원}/{sub-skill}/`.
