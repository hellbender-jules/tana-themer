#!/bin/bash
# Tana CSS Switcher — composes Tana Outliner's custom.css from one light + one dark theme.
# Usage: tana-css-switch.sh list | status | apply <theme-id> | off
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
THEMES="$HERE/themes"
TANA="$HOME/Library/Application Support/Tana Outliner"
STATE="$HOME/Library/Application Support/TanaCSSSwitcher"
CSS="$TANA/custom.css"
MARK="/* Managed by Tana CSS Switcher — edit the theme files, not this file */"
mkdir -p "$STATE"
[ -f "$STATE/light" ] || echo tana-light > "$STATE/light"
[ -f "$STATE/dark" ]  || echo tana-dark  > "$STATE/dark"

mode_of() { awk -F'\t' -v id="$1" '$1==id{print $2}' "$THEMES/index.tsv"; }

case "${1:-status}" in
  list)   cat "$THEMES/index.tsv" ;;
  status)
    on=on; [ -f "$CSS" ] || on=off
    echo "light	$(cat "$STATE/light")"; echo "dark	$(cat "$STATE/dark")"; echo "css	$on" ;;
  apply)
    id="${2:?theme id required}"; mode="$(mode_of "$id")"
    [ -n "$mode" ] || { echo "Unknown theme: $id" >&2; exit 1; }
    echo "$id" > "$STATE/$mode"
    # back up a hand-written custom.css once, never overwrite it silently
    if [ -f "$CSS" ] && ! head -1 "$CSS" | grep -q "Managed by Tana CSS Switcher"; then
      cp "$CSS" "$CSS.backup-$(date +%Y%m%d-%H%M%S)"
    fi
    { echo "$MARK"; echo; cat "$THEMES/$(cat "$STATE/light").css"; echo; cat "$THEMES/$(cat "$STATE/dark").css"; } > "$CSS.tmp"
    mv "$CSS.tmp" "$CSS"; rm -f "$CSS.off"
    echo "Applied $id ($mode)" ;;
  off)
    [ -f "$CSS" ] && mv "$CSS" "$CSS.off"; echo "Custom CSS off" ;;
  *) echo "Usage: $0 list|status|apply <id>|off" >&2; exit 2 ;;
esac
