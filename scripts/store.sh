#!/bin/bash
# AppStore/ の説明文・カテゴリ・年齢制限・スクリーンショットを App Store Connect に反映する。審査には出さない。
# 使い方: scripts/store.sh APP_ID [--dry-run]
set -euo pipefail
cd "$(dirname "$0")/.."
app="${1:?usage: scripts/store.sh APP_ID [--dry-run]}"
shift
version=$(awk '$1 == "MARKETING_VERSION:" { gsub(/"/, "", $2); print $2 }' project.yml)

asc metadata validate --dir AppStore/metadata >/dev/null
asc metadata apply --app "$app" --version "$version" --dir AppStore/metadata \
  --include localizations,categories,age-rating "$@"
# --replace は、手元のファイルと同じ内容・順番にそろえる
if [[ "${1:-}" == "--dry-run" ]]; then confirm=(--dry-run); else confirm=(--confirm); fi
asc screenshots upload --app "$app" --version "$version" --locale ja \
  --path AppStore/screenshots/ja --device-type IPHONE_65 --replace "${confirm[@]}"
