#!/usr/bin/env bash
set -euo pipefail

SRC="$(dirname "$(readlink -f "$0")")/build"
SO="$SRC/build-cmake/libhymission.so"

if [[ ${1:-} == --startup ]]; then
  exec >"$XDG_RUNTIME_DIR/hymission.log" 2>&1
  trap 'notify-send "Mission Control unavailable" "Check $XDG_RUNTIME_DIR/hymission.log for build details."' ERR
  if hyprctl plugin list | grep -q '^Plugin hymission '; then exit 0; fi
  if [[ -f $SO ]]; then
    hyprctl plugin load "$SO" || true
    if hyprctl plugin list | grep -q '^Plugin hymission '; then exit 0; fi
  fi
elif [ ! -d "$SRC/.git" ]; then
  git clone https://github.com/gfhdhytghd/hymission.git "$SRC"
elif [ "${1:-}" = "--pull" ]; then
  git -C "$SRC" pull --ff-only
fi

cd "$SRC"
cmake --fresh -DCMAKE_BUILD_TYPE=Release -B build-cmake
cmake --build build-cmake --target hymission hymission-search-input -j4

if [[ ${1:-} == --startup ]]; then
  hyprctl plugin load "$SO"
  hyprctl plugin list | grep '^Plugin hymission '
fi
