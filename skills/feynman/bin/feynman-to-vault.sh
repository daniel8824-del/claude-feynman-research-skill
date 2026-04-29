#!/usr/bin/env bash
# feynman-to-vault.sh — Pi Feynman CLI 산출물을 Obsidian 볼트(10_Raw/07_Scholar/)로 이관
# Usage:   feynman-to-vault.sh <md_path> <slug> [fig_glob]
# Example: feynman-to-vault.sh ~/outputs/paper/rejection_sampling_hermes4.md rejection-sampling-hermes4 '~/outputs/fig*.png'
# Result: vault 파일 + figures 리네임 + 이미지 링크 재기입. Frontmatter·callout·provenance는 Claude가 주입.
set -euo pipefail
MD="${1:?md_path required}"; SLUG="${2:?slug required}"; FIGS="${3:-$(dirname "$MD")/../fig*.png}"
VAULT="${FEYNMAN_VAULT_DIR:?Set FEYNMAN_VAULT_DIR to your target vault folder, e.g. /path/to/vault/10_Raw/07_Scholar}"
DATE="$(date -u +%Y-%m-%d)"; DEST="$VAULT/$DATE-$SLUG.md"
[[ -f "$DEST" ]] && { echo "EXISTS: $DEST (수동 확인 후 재실행)"; exit 2; }
cp -- "$MD" "$DEST"
shopt -s nullglob
for F in $FIGS; do
  BASE="$(basename "$F")"
  NUM="$(echo "$BASE" | grep -oE 'fig[0-9]+' | grep -oE '[0-9]+' | head -1)" || true
  [[ -z "$NUM" ]] && { echo "skip (no figN): $BASE"; continue; }
  TAIL="$(echo "$BASE" | sed -E "s/^fig${NUM}[_-]*//; s/\.[^.]+$//")"
  NEW="$DATE-$SLUG-fig${NUM}${TAIL:+-$TAIL}.png"
  cp -- "$F" "$VAULT/$NEW"
  # 링크 재기입: ../figN_*.png → 새 파일명 (같은 폴더 상대경로)
  sed -i -E "s|\.\.?/fig${NUM}[^)]*\.png|$NEW|g" "$DEST"
done
if command -v qmd >/dev/null 2>&1; then
  qmd update >/dev/null && echo "OK: $DEST (qmd update 완료, frontmatter·callout·provenance 주입 필요)"
else
  echo "OK: $DEST (qmd not found; run your indexer manually if needed)"
fi
