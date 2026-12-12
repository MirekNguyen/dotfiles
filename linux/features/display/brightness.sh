#!/usr/bin/env bash
set -euo pipefail

state="$XDG_RUNTIME_DIR/brightness-dp1"
exec 9>"$state.lock"
case "$1" in
  get) flock 9 ;;
  set)
    value=${2%%.*}
    echo "$value" > "$state.target"
    flock 9
    [[ $(<"$state.target") == "$value" ]] || exit 0
    ;;
  up|down) flock -n 9 || exit 0 ;;
  *) exit 2 ;;
esac

if [[ ! -s "$state.bus" ]]; then
  ddcutil detect --brief | awk -F- '/I2C bus:/ {bus=$NF} /DRM connector:.*-DP-1$/ {print bus}' > "$state.bus"
fi
bus=$(<"$state.bus")
[[ $bus =~ ^[0-9]+$ ]]
ddc=(ddcutil --bus "$bus" --skip-ddc-checks --sleep-multiplier 0.1)
trap 'rm -f "$state.bus"' ERR

if [[ $1 != set ]]; then
  value=$("${ddc[@]}" --brief getvcp 10 | awk '$3 == "C" {print $4}')
  [[ $value =~ ^[0-9]+$ ]]
  case "$1" in
    get) echo "$value"; exit 0 ;;
    up) value=$((value + 5)) ;;
    down) value=$((value - 5)) ;;
  esac
fi

value=$((value < 0 ? 0 : value > 100 ? 100 : value))
"${ddc[@]}" --noverify setvcp 10 "$value"
trap - ERR
if [[ $1 != set ]]; then
  swayosd-client --custom-icon display-brightness-symbolic \
    --custom-progress "$(awk "BEGIN {print $value / 100}")" \
    --custom-progress-text "$value%"
fi
