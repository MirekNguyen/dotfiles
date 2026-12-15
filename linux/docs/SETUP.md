# Arch setup

## Where to find things

| Inside `linux/` | What to edit |
| --- | --- |
| [features/](../features/) | Desktop behavior. Start with a feature's `init.lua` for startup, shortcuts and rules. |
| [home/config/](../home/config/) | App settings linked into `~/.config`. [hyprland.lua](../home/config/hypr/hyprland.lua) loads the features. |
| [home/local/](../home/local/) | Commands, app launchers and theme hooks linked into `~/.local`. |
| [system/](../system/) | [Packages](../system/packages.txt) and files to install under `/etc`. |
| [docs/](.) | This guide and the [UI style guide](UI.md). |

For volume keys, edit `features/audio/`; for playback keys, `features/media/`.
Monitor settings live in `features/display/`, streaming overrides in `features/sunshine/`.
For popups, `swaync/` handles notifications and `swayosd/` handles volume and brightness.

To disable a feature, remove its `require` in `hyprland.lua`. For features with
`waybar.jsonc`, also remove the include and button from [Waybar](../home/config/waybar/config.jsonc).
Sunshine uses `display` for the monitor scale. Startup changes take effect at next login.

| Action | Shortcut |
| --- | --- |
| Power menu | Super + Esc or the power button in SwayNC |
| Open Clocks | Right-click the Waybar clock |
| Copy text from a region (English, Czech, Vietnamese) | Super + Shift + 6 |
| Copy a screen color | Super + Shift + 7 |
| Snap to nearby edges | Drag a floating window; Alt + V toggles floating |

Idle turns off DP-1 and locks the session without suspending the PC. The
power menu blocks sleep, restart and shutdown during a Sunshine stream.
Sleep is manual; test remote wake locally before relying on it away from home.

## Installation

One-time steps after archinstall, in the order they were done on this machine.
Packages are in `linux/system/packages.txt`; install them with `linux/system/packages.sh install`.

archinstall already set up: user `binh` in `wheel` with sudo, `en_US.UTF-8`,
`us` keymap, systemd-boot, zram swap, and the services `systemd-networkd`,
`systemd-resolved`, `systemd-timesyncd`, `fstrim.timer`.

## 1. Before installing packages

Enable multilib for Steam: uncomment in `/etc/pacman.conf`

```
[multilib]
Include = /etc/pacman.d/mirrorlist
```

and while there, uncomment `Color`. Then `sudo pacman -Syu`.

Build yay by hand, since it's the tool that installs everything else:

```sh
sudo pacman -S --needed base-devel git
git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si
```

Then `linux/system/packages.sh install`. When Steam asks, pick `lib32-nvidia-utils`.

For 4K at 2×, turn off **Steam → Settings → Interface → Scale text and
icons to match monitor settings**. Restart Steam, then set **Accessibility
→ UI Scale** fully right. This scales the client and Shift+Tab overlay
together. A desktop-only scale override would enlarge the client twice.

For Windows dialogs, close all Wine and Proton apps and run
`python3 linux/features/display/proton-dpi.py` after the first launch of
new games. It backs up Steam's default-library registries and sets 192 DPI
only where no desktop DPI is set. Use Wine's Graphics tab to adjust an
individual launcher if its controls are clipped.

## 2. System

```sh
sudo timedatectl set-timezone Europe/Prague
```

NVIDIA: kernel modesetting, needed by Hyprland. Also load the modules from the
initramfs, otherwise autologin can start Hyprland before `nvidia_drm` is up and
it crashes with "Found no gpus to use". In `/etc/mkinitcpio.conf`:

```
MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
```

```sh
echo 'options nvidia_drm modeset=1 fbdev=1' | sudo tee /etc/modprobe.d/nvidia.conf
sudo mkinitcpio -P
```

Enable DDC/CI in the monitor's menu. The brightness keys and SwayNC slider
share `linux/features/display/brightness.sh`, which finds DP-1's bus at runtime.

```sh
echo i2c-dev | sudo tee /etc/modules-load.d/i2c-dev.conf
sudo usermod -aG i2c binh
```

Bootloader: skip the systemd-boot menu. `/boot/loader/loader.conf`:

```
timeout 0
#console-mode keep
```

Sudo without a password prompt:

```sh
echo 'binh ALL=(ALL:ALL) NOPASSWD: ALL' | sudo tee /etc/sudoers.d/00_binh
sudo chmod 440 /etc/sudoers.d/00_binh
```

Wake on LAN for the wired port `eno1`. Only the first matching `.link` file
applies, so this one repeats the naming lines from `99-default.link`.
`/etc/systemd/network/10-eno1-wol.link`:

```ini
[Match]
MACAddress=bc:fc:e7:53:ba:b6

[Link]
NamePolicy=keep kernel database onboard slot path
AlternativeNamesPolicy=database onboard slot path mac
MACAddressPolicy=persistent
WakeOnLan=magic
```

Use NetworkManager alone. With both managers enabled, networkd waits for
unused Wi-Fi and delays the first Beelink mount by two minutes. Keep
systemd-resolved for DNS. Apply the handover at the next boot.

```sh
sudo systemctl enable NetworkManager
nmcli c modify "Wired connection 1" 802-3-ethernet.wake-on-lan magic
sudo systemctl disable systemd-networkd.service systemd-networkd-wait-online.service
```

In the BIOS: enable "Power On By PCI-E" and disable ErP. Check with
`cat /sys/class/net/eno1/device/power/wakeup` (should say `enabled`). Wake it
from another machine on the LAN with
`wakeonlan -i 192.168.1.255 bc:fc:e7:53:ba:b6`, or `wake-pc` from fish.

SSH from the home network, for emergencies (black screen, Sunshine down):
`ssh binh@192.168.1.99`, then `sudo reboot`. Port 22 is not forwarded on the
router, so password logins only reach it from the LAN.

```sh
printf 'PasswordAuthentication yes\nKbdInteractiveAuthentication no\nPermitRootLogin no\nAllowUsers binh\n' |
  sudo tee /etc/ssh/sshd_config.d/10-lan.conf
sudo ssh-keygen -A   # host keys, missing on a fresh install
sudo systemctl enable --now sshd
```

## 3. Login straight into Hyprland

Keep tty1 autologin so Hyprland and Sunshine start unattended after a reboot.
From the repo root, install the tracked getty override:

```sh
sudo install -Dm644 linux/system/etc/systemd/system/getty@tty1.service.d/override.conf \
  /etc/systemd/system/getty@tty1.service.d/override.conf
sudo systemctl daemon-reload
```

Hyprland then starts from the login shell on tty1. fish does it through
`config/fish/conf.d/hyprland-autostart.fish` (in the repo). The same block is
in `~/.bash_profile` as a fallback while the shell is still bash:

```sh
if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" -eq 1 ]; then
    exec start-hyprland
fi
```

## 4. User and shell

### Home NAS

Open **Beelink** in Files or `/mnt/beelink/ext-storage` in Yazi. systemd mounts
the SMB share on first access after boot; `shared/` and `media/` are inside.
Create `/etc/samba/credentials/beelink` as `root:root` with mode `0600`.
On a fresh install:

```sh
sudo mkdir -p /etc/samba/credentials
sudo install -m 0600 /dev/null /etc/samba/credentials/beelink
sudoedit /etc/samba/credentials/beelink
```

Enter these two lines, replacing the placeholder with the Samba password:

```ini
username=binh
password=<NAS password>
```

If the password changes, edit the same file with `sudoedit`. Keep it outside Git.
From the repo root, add just the NAS entry to `/etc/fstab`:

```sh
sudo mkdir -p /mnt/beelink/ext-storage
grep -qxFf linux/system/etc/fstab.beelink /etc/fstab || sudo tee -a /etc/fstab < linux/system/etc/fstab.beelink >/dev/null
sudo systemctl daemon-reload
sudo systemctl start 'mnt-beelink-ext\x2dstorage.automount'
```

### App credentials (GNOME Keyring)

`gnome-keyring` in `linux/system/packages.txt` provides the Secret Service for AFFiNE.
Stow `linux/home/config/affine-flags.conf` with the other desktop configs: Electron 39
defaults to `basic_text` on Hyprland, which AFFiNE rejects for saving sessions.
Arch enables its user socket on installation. Keep the default socket activation;
tty1 autologin supplies no password to PAM. For unattended use on this desktop,
create the default keyring with a blank password. For an existing keyring, use
**Change Password**, enter the current password, leave the new password blank,
and confirm unencrypted storage. This keeps its contents but removes encryption
at rest for all secrets in that keyring. Never put the keyring itself in Git.

To verify AFFiNE, fully quit it, reopen it, sign in, then quit and reopen it
again. The account should stay signed in.

### Shell

```sh
chsh -s /usr/bin/fish
sudo usermod -aG input binh         # xremap reads /dev/input directly
```

SSH key for GitHub, then add the public key at github.com/settings/keys:

```sh
ssh-keygen -C "mireknguyenbinh@gmail.com"
gh auth login
```

## 5. Dotfiles

```sh
git clone --recurse-submodules git@github.com:MirekNguyen/dotfiles.git ~/.config/dotfiles
stow --restow --dir ~/.config/dotfiles --target ~/.config config
```

Wallpapers and rofi bookmark icons are in a separate private repo:

```sh
git clone git@github.com:MirekNguyen/wallpapers.git ~/Pictures/wallpapers
```

The Linux-only configs are two more stow packages, laid out like their targets:

```sh
mkdir -p ~/.config/systemd/user/swaync.service.d ~/.config/rofi
stow --restow --dir ~/.config/dotfiles/linux/home --target ~/.config config
stow --restow --dir ~/.config/dotfiles/linux/home --target ~/.local  local
systemctl --user daemon-reload
```

The `mkdir` matters: systemd ignores a drop-in directory that is a symlink,
and without it stow would link the whole directory instead of the file.

fish plugins (the list is `config/fish/fish_plugins`): `fisher update`.

### Mission Control (F3)

From the repo root, build Hymission once before login. It needs CMake,
base-devel, Hyprland, GTK4, gtk4-layer-shell and libadwaita.

```sh
bash linux/home/config/hypr/hymission/rebuild.sh --pull
```

Login uses the existing plugin first. If it fails to load, the same script
rebuilds from the local checkout. If a Hyprland update needs newer source,
check `$XDG_RUNTIME_DIR/hymission.log`, rerun the command and log in again.

## 6. Services

The Prague schedule lives in `linux/home/config/darkman/config.yaml`.
Darkman selects GTK 3 and 4 settings from `linux/features/display/gtk/`.
Move any existing regular `~/.config/gtk-{3,4}.0/settings.ini` files aside
before enabling the hook so it can link the theme variants.

Darkman switches Night Shift with the theme. The moon in SwayNC overrides
the filter until the next theme change. Adjust the night temperature in
`linux/features/display/night-shift.sh` (4500 K by default).

```sh
systemctl --user enable pipewire pipewire-pulse wireplumber
systemctl --user enable --now darkman           # auto light/dark theme
sudo systemctl enable --now bluetooth
```

Optional, for Sunshine: lets Moonlight find this PC on the network by itself.
Without it, add the PC in Moonlight by its IP address.

```sh
sudo systemctl enable --now avahi-daemon
```

## 7. Outside pacman

- aicommit2 for lazygit and Agent Browser for OpenCode. npm installs into
  `~/.local/share/npm` (see `config/npm`):

  ```sh
  npm install -g aicommit2 agent-browser
  ```

- SpotX, the Spotify ad blocker. It patches the files in `/opt/spotify`, so
  it has to be re-run after every Spotify update:

  ```sh
  bash <(curl -sSL https://spotx-official.github.io/run.sh)
  ```

- AppImages in `~/Applications` (downloaded by hand): Eden and citron
  (Switch emulators), NX Optimizer, Gemini Desktop.
