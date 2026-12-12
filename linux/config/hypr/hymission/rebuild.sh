#!/usr/bin/env bash
# Rebuild after Hyprland updates; --pull fetches the latest source.

set -euo pipefail

SRC="$(dirname "$(readlink -f "$0")")/build"
SO="$SRC/build-cmake/libhymission.so"

if [ ! -d "$SRC/.git" ]; then
  git clone https://github.com/gfhdhytghd/hymission.git "$SRC"
elif [ "${1:-}" = "--pull" ]; then
  git -C "$SRC" pull --ff-only
fi

cd "$SRC"
cmake -E rm -f build-cmake/CMakeCache.txt
cmake -DCMAKE_BUILD_TYPE=Release -B build-cmake >/dev/null
cmake --build build-cmake -j"$(nproc)"
install -Dm755 build-cmake/hymission-search-input "$HOME/.local/bin/hymission-search-input"

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
  hyprctl plugin unload "$SO" >/dev/null 2>&1 || true
  hyprctl plugin load "$SO"
  hyprctl plugin list | grep -A2 hymission
fi
