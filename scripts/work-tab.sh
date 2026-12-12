#!/usr/bin/env bash

MAX_TABS=8
CURRENT_TABS="$(kitty @ ls | jq '.[].tabs[].windows | length' | wc -l)"
if [ "$CURRENT_TABS" -lt "$MAX_TABS" ]; then
    pgrep -f "ssh -fNT work-clip" >/dev/null || ssh -fNT work-clip
    kitty @ launch --type=tab ssh -t work "zn"
else
    echo "Maximum number of tabs ($MAX_TABS) reached."
fi
