#!/usr/bin/env bash

set -uo pipefail

if [ -n "${ROFI_INFO:-}" ]; then
  setsid xdg-open "$ROFI_INFO" >/dev/null 2>&1 &
  exit 0
fi

links="$HOME/.config/dotfiles/apps/tinycast/quicklinks.json"
icons="$HOME/Pictures/wallpapers/icons/rofi"

jq -r '.quicklinks[] | select(.isEnabled != false) | [.name, .link] | @tsv' "$links" |
while IFS=$'\t' read -r name url; do
  case "$name" in
    rss\ *) icon=freshrss ;;
    app\ *) icon=dokploy ;;
    db\ *) icon=drizzle-studio ;;
    sheets\ *) icon=google-sheets ;;
    ai\ *) icon=chatgpt ;;
    mail\ *) icon=proton-mail ;;
    *Kibana) icon=kibana ;;
    git\ *APF) icon=gitlab ;;
    git\ *) icon=github ;;
    server\ *) icon=server ;;
    prod\ *|ppt\ *|dev\ *) icon=o2-app ;;
    *Lunch) icon=goodlunch ;;
    *Cibule) icon=cervena-cibule ;;
    *Sprint|*"Jira issues") icon=jira ;;
    *Sentry) icon=sentry ;;
    *Documentation) icon=docs ;;
    *Uptime*) icon=uptime-kuma ;;
    *Nexus) icon=nexus ;;
    *) icon="${name##* }"; icon="${icon,,}" ;;
  esac
  if [[ -f "$icons/$icon.png" ]]; then
    icon="$icons/$icon.png"
  elif [[ $name == o2\ * ]]; then
    icon="$icons/o2.png"
  else
    icon=helium-browser
  fi
  printf '%s\0icon\x1f%s\x1finfo\x1f%s\n' "$name" "$icon" "$url"
done
