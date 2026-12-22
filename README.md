# dwm rice

Arch Linux + dwm where **the whole system follows the wallpaper**. Pick a wallpaper
and the bar, borders, terminal, menus, notifications, login screen, lock screen,
Spotify, Discord and Firefox all recolour together.

## Features

- **dwm** with gaps, rounded corners, a coloured outline, and blurred see-through windows (picom)
- **Clickable bar**: brightness | volume | Bluetooth | network | date | notifications | power
  - popups for volume and brightness sliders, calendar with a live clock, Wi-Fi, Bluetooth, the notification centre and media controls
- **Wallpaper picker** (Win+W) with image previews and 10 transition effects
- **wallust**: colours taken from the wallpaper and applied everywhere, live
- **kitty** terminal, **rofi** launcher and window switcher, **dunst** notifications
- **SDDM login screen** and **lock screen** matching the theme (clock, Wi-Fi, Bluetooth, what's playing)
- **Spotify** (spicetify), **Discord** (Vesktop) and **Firefox** (Pywalfox) themed from the wallpaper
- Unfocused apps turn see-through and blurred, and focused apps stay solid
- **Screenshots** (full screen / area / window), saved and copied to the clipboard
- Laptop keys: volume, mic mute, brightness, displays, airplane mode, with on-screen popups
- Multi-monitor menu (extend, duplicate...) and automatic monitor plug-in

## 1. Install Arch

Boot the Arch ISO and run `archinstall`. Settings used:

| Setting | Choice |
|---|---|
| Bootloader | GRUB |
| Profile | **Minimal** |
| Audio | **Pipewire** |
| Network | **NetworkManager** |
| User | Create one, and make it **superuser (sudo)** |
| Locale | `en_US.UTF-8` |
| Additional packages | `git` |

Install, reboot, remove the USB drive or ISO, and log in.

## 2. Install the rice (one command)

~~sh
sudo pacman -S --needed git && git clone https://github.com/Aris2159/Riced-Linux ~/dotfiles && ~/dotfiles/install.sh
~~

It installs every package (including AUR ones), copies the configs, builds dwm,
sets up the login screen and services, and applies the wallpaper colours.
It asks for your password a few times. When it finishes:

~~sh
sudo reboot
~~

## 3. After installing (one click each)

| App | Do once |
|---|---|
| **Spotify** | Open it, log in, close it, open it again: it's themed |
| **Discord** (Vesktop) | Log in, then **Settings → Vencord → Themes → Wallust on** |
| **Firefox** | Add **Pywalfox** from addons.mozilla.org, click its icon → **Fetch Pywal colors** |
| **Wi-Fi** | Click the network part of the bar, pick a network (school/enterprise Wi-Fi asks for username and password) |

## Keys (Win = Windows key)

| Keys | Action |
|---|---|
| Win+Shift+Enter | Terminal (kitty) |
| Win+P | App launcher |
| Alt+Tab | Window switcher |
| Win+W | Wallpaper picker (recolours everything) |
| Win+V | Float / unfloat a window (drag with Win+left mouse, resize with Win+right mouse) |
| Win+E / Win+Shift+E | Files: yazi / Thunar |
| Win+O | Opacity of terminals and menus |
| Win+K | Displays: extend / PC only / second only / duplicate |
| Win+L | Lock screen |
| Win+X | Power menu (lock, log out, sleep, restart, power off) |
| Win+Shift+C | Close window |
| Win+1..9 | Switch tag (workspace) |
| Win+Shift+1..9 | Move window to a tag (and follow it) |
| Win+Shift+Q | Log out |
| PrtSc | Screenshot of the whole screen |
| Shift+PrtSc / Win+Shift+S | Screenshot of an area (drag a box, Esc cancels) |
| Ctrl+PrtSc | Screenshot of the active window |

Screenshots go to `~/Pictures/Screenshots` and are copied, so you can paste them with Ctrl+V.

### Laptop keys

| Key | Action |
|---|---|
| Mute / Volume down / Volume up | Volume, with a popup |
| Mic mute | Microphone on/off, with a popup |
| Brightness down / up | Screen brightness, with a popup |
| Display key | Display menu |
| Airplane key | Wi-Fi and Bluetooth off/on |
| Chat key | Discord |
| Star key | Wallpaper picker |
| Play / Next / Previous | Media controls |

Click the parts of the bar for their popups.

## Wallpapers

Put images in `~/wallpapers`, then press **Win+W**.

## Updating the repo after changes

~~sh
~/dotfiles/collect.sh && cd ~/dotfiles && git add -A && git commit -m "Update" && git push
~~

## Running it in VirtualBox

Give the VM at least 4 GB RAM, 4+ cores and a 40 GB disk, and turn **3D acceleration off**
(it causes drawing glitches). In VirtualBox: **File → Preferences → Input → Auto Capture Keyboard**
so the Windows key reaches the VM. Win+L always locks the Windows host, so lock with **Win+X → Lock** in a VM.
The installer detects the VM, turns sleep off and enables the VirtualBox guest tools.
