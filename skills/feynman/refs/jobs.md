---
name: jobs
description: "현재 프로젝트의 백그라운드 리서치 작업(실행 중 프로세스 + 예약된 follow-up) 현황 확인. Pi 원본(prompts/jobs.md) 이식. process 도구 대신 CC TaskList·쉘 프로세스 조회로 구현."
section: Project & Session
---

# Jobs — `/feynman jobs`

원본: `getcompanion-ai/feynman/prompts/jobs.md` 의 완전 이식.

---

## 목적

이 프로젝트의 **active 백그라운드 작업** 요약:
- 실행 중 / 완료된 managed 백그라운드 프로세스
- queued 혹은 recurring research watch
- 주목해야 할 failure
- 사용자가 로그·상세 상태를 보려면 다음 실행할 구체 명령

간결하고 operational한 출력.

---

## CC 구현 — 도구 매핑

Pi 원본은 `process` tool의 `list` action 사용. CC에서는 다음 도구들로 동등 구현:

### 1. Managed 백그라운드 작업 (Claude의 run_in_background)
```bash
# 현재 세션의 background task 디렉토리
ls /tmp/claude-*/tasks/ 2>/dev/null
```
각 `*.output` 파일이 background task 결과. CC가 돌린 `run_in_background: true` bash 명령들이 여기 기록됨.

### 2. 시스템 프로세스 조회
```bash
pgrep -af 'feynman|python.*outputs|experiment' 2>&1
# 또는 Claude가 아는 패턴으로
```

### 3. Feynman Pi CLI 실행 중 프로세스
```bash
pgrep -af feynman | grep -v claude
```
(오늘 A 작업 시점에 확인한 패턴)

### 4. CC 네이티브 TaskList 도구
```
TaskList()
```
CC 기본 도구 — 현재 세션의 task 관리. OMC 아님, CC 내장.

### 5. Recurring / deferred 리서치 watch
```bash
# /schedule 또는 cron 등록 조회
crontab -l 2>&1 | grep -iE 'feynman|research|watch'
ls ~/.claude/scheduled/ 2>&1 # /schedule 스킬 사용 시
```

---

## 출력 포맷

**Concise and operational** — 긴 서술 대신 짧은 리스트:

```markdown
## Active background jobs (YYYY-MM-DD HH:MM)

### 실행 중
- [PID 12345] feynman deepresearch "LLM scaling" (시작 2h 전, CPU 45%)
- [background task b7q...] qmd embed (3/9 chunks 완료)

### 완료 (최근 24h)
- feynman-to-vault.sh (2026-04-23 15:56, success)
- qmd update (2026-04-23 15:55, 1 new + 2 updated)

### Queued / recurring
- (없음 — /schedule 미등록)

### Failures
- (없음)

### 다음 명령
- 로그 상세: `cat /tmp/claude-.../tasks/b7q74...output`
- 프로세스 정리: `kill 12345`
- Pi CLI 재개: `feynman deepresearch "..."`
```

---

## 원본 참조
- `prompts/jobs.md`: https://raw.githubusercontent.com/getcompanion-ai/feynman/main/prompts/jobs.md
