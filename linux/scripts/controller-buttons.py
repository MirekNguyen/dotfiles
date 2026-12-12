#!/usr/bin/env python3
# controller-buttons.py - desktop actions for gamepad buttons. Started from
# hypr/hyprland/autostart.lua.
#
# Hyprland can't bind gamepad buttons: libinput ignores gamepads. So this reads
# them directly, without grabbing, so games still get every button.
#   Share (Xbox Series controllers): screenshot, the same as SUPER+SHIFT+3.
#
# Controllers come and go over Bluetooth, so devices are rescanned every 2 s.

import asyncio
import subprocess

import evdev
from evdev import ecodes

SCREENSHOT = (
    "hyprshot -m active -m output -o ~/Pictures/Screenshots "
    "-f \"Screenshot $(date '+%Y-%m-%d at %H.%M.%S').png\""
)

watched = set()


async def watch(dev):
    try:
        async for e in dev.async_read_loop():
            if e.type == ecodes.EV_KEY and e.code == ecodes.KEY_RECORD and e.value == 1:
                subprocess.Popen(["sh", "-c", SCREENSHOT])
    except OSError:
        pass  # disconnected
    finally:
        watched.discard(dev.path)
        dev.close()


async def main():
    skip = set()  # not gamepads with a Share button
    while True:
        paths = set(evdev.list_devices())
        skip &= paths
        for path in paths - skip - watched:
            try:
                dev = evdev.InputDevice(path)
            except OSError:
                continue
            keys = dev.capabilities().get(ecodes.EV_KEY, [])
            if ecodes.BTN_GAMEPAD in keys and ecodes.KEY_RECORD in keys:
                watched.add(path)
                asyncio.create_task(watch(dev))
            else:
                skip.add(path)
                dev.close()
        await asyncio.sleep(2)


asyncio.run(main())
