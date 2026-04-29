---
name: cli-handoff
description: "Pi Feynman CLI 호출 → 산출물 볼트 이관 통합 패턴. 대규모 자율 연구(arXiv 100편+, 50KB+, 멀티모델 세션)가 필요한 순간 CC 세션 내부에서 Pi CLI를 subprocess로 불러 돌리고, 완료 후 10_Raw/07_Scholar/로 이관한다."
section: CLI Handoff
---

# CLI Handoff — Pi Feynman ↔ CC 통합 실행

## 언제 쓰나

| 상황 | 쓸 것 |
|---|---|
| 짧은 리뷰·ELI5·alpha 검색·볼트 이관 | **CC feynman refs** (기존 8개) |
| 대규모 자율 연구 (arXiv 100편+, 50KB+, Gemini/Claude 믹스, 장시간) | **Pi CLI 호출** (이 ref) |
| 멀티모델 에이전트 체인 (researcher/writer/verifier/reviewer 각기 다른 모델) | **Pi CLI 호출** |

판단 기준: CC의 feynman 서브스킬(짧은 lead 실행 또는 `feynman-*` custom agent 1–2회 호출) 범위를 넘는다고 판단되면 Pi CLI 선택.

---

## Pi CLI 사양 (v0.2.40 기준, 실측)

**10개 비대화식 research 서브커맨드** — 모두 인자만 주면 실행:

```bash
feynman lit "<topic>"              # literature review
feynman draft "<topic>"            # paper-writing
feynman review "<artifact>"        # peer review
feynman compare "<topic>"          # source comparison
feynman audit "<paper+repo>"       # paper-code audit
feynman deepresearch "<topic>"     # 대규모 심층 리서치
feynman replicate "<paper>"        # 재현 (CC 포팅 없음 — Pi 전용)
feynman autoresearch "<idea>"      # 자율 반복 실험 루프
feynman summarize <url|path>       # RLM 요약 (대용량)
feynman watch "<topic>"            # 주기적 모니터링 (schedule 연동)
```

**자유 프롬프트 2형식**:
```bash
feynman chat "<prompt>"            # 1회 실행 후 종료
feynman --prompt "<text>"          # 레거시 플래그, 동일 효과
```

**설정 위치**: `~/.feynman/agent/settings.json`
- **권장 기본**: `defaultProvider: openai-codex`, `defaultModel: gpt-5.4` — ChatGPT/Codex OAuth 연결
- 선택 provider 예: `openai-codex` (ChatGPT Plus/Pro 구독), `google` (별도 API 키), `openrouter` (pay-as-you-go)
- Feynman CLI 0.2.40 기준 `openai-codex/gpt-5.4`가 current/recommended이다. Pi upstream 최신 계열은 `gpt-5.5` 모델 카탈로그가 들어왔으므로, Feynman 새 릴리스에서 노출되면 `openai-codex/gpt-5.5`로 교체 가능하다.
- 기본 thinking level: `medium`
- 변경: `feynman model set <provider/model>`
- **주의**: `openrouter/*` 모델 선택 시 pay-as-you-go 과금이 발생할 수 있다. 의도하지 않은 provider 전환을 피하려면 `feynman status`와 `feynman model list`로 현재 모델을 확인한다.

---

## 핸드오프 실행 흐름 (표준 5단계)

### 1. CC에서 판단
Claude가 "이건 Pi CLI 영역"이라 판단 → 사용자에게 짧게 확인 (시간·blast radius 경고). `openrouter/*` 같은 종량 provider로 바뀐 상태라면 비용 경고 필수.

### 2. Pi CLI 호출 (bash, background)

```bash
feynman deepresearch "LLM self-improvement mechanisms in 2025"
# 또는
feynman chat "고등학교 수학과제 탐구 소논문: 기각 표집과 Hermes 4 주제"
```

**장시간 작업**(5분+)은 `run_in_background: true`. 완료 알림 기다림.

### 3. 산출물 발견
Pi CLI 종료 후:
- 세션 로그: `~/.feynman/sessions/{timestamp}_{uuid}.jsonl`
- 최종 산출물: `~/outputs/` 이하 (subdir·파일명은 세션마다 다름)

```bash
ls -latr ~/.feynman/sessions/ | tail -3                    # 최신 세션
find <feynman-output-dir> -type f \( -name "*.md" -o -name "fig*.png" \) | head
```

### 4. 볼트 이관 (스크립트)

`bin/feynman-to-vault.sh`가 A 작업의 기계적 부분(복사 · figure 리네임 · 이미지 링크 재기입 · qmd update)을 30줄로 결정화:

```bash
~/.claude/skills/feynman/bin/feynman-to-vault.sh \
  <feynman-output-dir>/paper/rejection_sampling_hermes4.md \
  rejection-sampling-hermes4
```

- 인자1: 원본 md 경로 (필수)
- 인자2: slug (필수, lowercase-hyphens ≤ 5 words)
- 인자3: figure glob (옵션, 기본 `$(dirname md)/../fig*.png`)

결과:
```
10_Raw/07_Scholar/{date}-{slug}.md              ← 본문 복사 + 이미지 링크 재기입
10_Raw/07_Scholar/{date}-{slug}-figN-<tail>.png ← figure 리네임
```

### 5. Claude 수동 주입 (판단 필요 부분)

스크립트는 **기계적 부분만** 한다. Claude가 이어서 다음을 주입:

- **Frontmatter** (10_Raw 표준): `title / source_type: feynman-cli / source_url: local:~/.feynman/sessions/... / author / created / confidence / last_reinforced / tags`
- **3 callout (MANDATORY)**:
  ```
  > [!abstract] 수집 이유
  > [!note] 내 관점
  > [!tip] 한 줄 통찰 (eli5)
  ```
- **Provenance 사이드카** `{date}-{slug}.provenance.md`: 세션 ID, 원본 경로, figure 매핑, integrity 체크리스트

주입 완료 후:
```bash
qmd embed    # vector 인덱싱 (CPU 기준 10분+ 가능 — 백그라운드 권장)
```

---

## 호출 패턴 템플릿

### 깊은 literature review
```bash
feynman lit "<topic>"
# → outputs/{date}-{slug}.md + .provenance.md + figures
# → feynman-to-vault.sh 로 이관
```

### 논문 초안 작성 (긴 draft)
```bash
feynman draft "<topic>"     # Pi가 researcher→writer→verifier→reviewer 4-agent 체인 실행
```

### 자율 반복 (CC /autoresearch와 구분)
```bash
feynman autoresearch "<idea>"   # Pi autoresearch — 반복 루프로 시간 길어질 수 있음, 명시적 확인 받고 실행
```

---

## 주의 / 정직성

- **비용**: **기본 모델 `openai-codex/gpt-5.4`는 ChatGPT Pro $200 구독 범위 내라 추가 요금 0**. 단 사용자가 의도적으로 `openrouter/*` 모델로 전환한 경우에만 pay-as-you-go 과금 — 이때는 사용자 확인 필수. 모델 상태 확인: `feynman status` 또는 `feynman model list` 출력의 "current" 라인.
- **TTY 없이 호출 시** 일부 스피너·프롬프트가 작동하지 않을 수 있음 → `feynman <subcommand> <topic>` 형태 권장, `feynman` (REPL)은 피할 것.
- **결과 품질 확인**: Pi 산출물에도 할루시네이션 가능 (오늘 세션: AIME N모드 수치 허구 후 교정). integrity commandments 8개는 CC/Pi 공통 적용.
- **원본 outputs/ 삭제 금지**: 이관 후에도 Pi 다음 세션이 작업 공간으로 재사용할 수 있음. 사용자 명시 요청 시에만 정리.
- **세션 프로세스 종료**: 사용자가 "작업 끝났다"고 해도 `pgrep -af feynman`으로 잔존 확인 권장.

---

## 관련

- 기계적 이관: `bin/feynman-to-vault.sh` (같은 스킬)
- Pi 스킬 이식/제외 매핑: `SKIPPED.md`
- 오늘 수동 이관 사례: 이 스킬의 이력으로 남음 (2026-04-23 A 작업)
