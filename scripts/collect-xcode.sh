#!/usr/bin/env bash
set -euo pipefail

selected_dir="$(xcode-select -p 2>/dev/null || true)"
selected_app=""
case "$selected_dir" in
  *.app/Contents/Developer) selected_app="$(cd "${selected_dir%/Contents/Developer}" 2>/dev/null && pwd -P || true)" ;;
esac
default_build="$(env -u DEVELOPER_DIR xcodebuild -version 2>/dev/null | awk '/^Build version/ { print $3 }' || true)"

rows=""
seen=""
shopt -s nullglob
for app in /Applications/Xcode.app /Applications/Xcode_*.app /Applications/Xcode-*.app; do
  [ -d "$app" ] || continue
  real="$(cd "$app" 2>/dev/null && pwd -P || echo "$app")"
  case "$seen" in *"|$real|"*) continue ;; esac
  seen+="|$real|"

  short="$(/usr/bin/defaults read "$real/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo "?")"
  build="$(/usr/bin/defaults read "$real/Contents/version" ProductBuildVersion 2>/dev/null || echo "?")"
  key="$(printf '%s' "$short" | awk -F. '{ printf "%03d%03d%03d", $1, $2, $3 }')"
  rows+="$key|$short|$build|$real"$'\n'
done

mark_by=""
if [ -n "$selected_app" ] && printf '%s' "$rows" | cut -d'|' -f4 | grep -qxF "$selected_app"; then
  mark_by="path"
elif [ -n "$default_build" ] && [ "$(printf '%s' "$rows" | cut -d'|' -f3 | grep -cxF "$default_build")" = "1" ]; then
  mark_by="build"
fi

table="| Xcode | Build | Path | Default |"$'\n'"| --- | --- | --- | :---: |"$'\n'
while IFS='|' read -r key short build path; do
  [ -z "${short:-}" ] && continue
  mark=""
  if { [ "$mark_by" = "path" ] && [ "$path" = "$selected_app" ]; } || { [ "$mark_by" = "build" ] && [ "$build" = "$default_build" ]; }; then
    mark="✅"
  fi
  table+="| $short | \`$build\` | \`$path\` | $mark |"$'\n'
done < <(printf '%s' "$rows" | sort -r)

runner_os="$(sw_vers -productVersion 2>/dev/null || echo "?") ($(sw_vers -buildVersion 2>/dev/null || echo "?"))"
stamp="$(date -u '+%Y-%m-%d %H:%M UTC')"

printf '_Last checked: **%s** · runner macOS %s_\n\n' "$stamp" "$runner_os"
printf '%s' "$table"
printf '\n> ✅ marks the default toolchain selected by `xcode-select` (what a plain `xcodebuild` uses). `xcode-select -p` on this runner: `%s`\n' "${selected_dir:-not set}"
