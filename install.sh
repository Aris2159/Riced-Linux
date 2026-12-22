#!/bin/bash
# install.sh - sets up this dwm rice on a fresh Arch install, in one go.
# Run as your normal user (not root), with internet:
#   git clone https://github.com/Aris2159/Riced-Linux ~/dotfiles && ~/dotfiles/install.sh
set -e
R="$(cd "$(dirname "$0")" && pwd)"
[ "$(id -u)" -eq 0 ] && { echo "Run as your normal user, not root."; exit 1; }
command -v pacman >/dev/null || { echo "This is for Arch Linux."; exit 1; }
VM=0; systemd-detect-virt -q && VM=1
say() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }

# ---- Packages --------------------------------------------------------------
say "Updating the system"
sudo pacman -Syu --noconfirm
say "Installing packages"
pk=$(grep -vx 'virtualbox-guest-utils' "$R/pkglist.txt" | grep -Fxf <(pacman -Slq))
[ "$(systemd-detect-virt)" = oracle ] && pk="$pk virtualbox-guest-utils"
sudo pacman -S --needed --noconfirm $pk

if ! command -v yay >/dev/null; then
  say "Installing yay (AUR helper)"
  tmp=$(mktemp -d)
  git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
  rm -rf "$tmp"
fi
if [ -s "$R/aurlist.txt" ]; then
  say "Installing AUR packages (wallust, i3lock-color, spicetify, vesktop, pywalfox...)"
  yay -S --needed --noconfirm $(cat "$R/aurlist.txt")
fi
command -v pywalfox >/dev/null && pywalfox install >/dev/null 2>&1 || true   # Firefox colour helper

# ---- Config files ----------------------------------------------------------
say "Copying config files (old ones saved in ~/.dotfiles-backup)"
B="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
(cd "$R/home" && find . -type f) | while read -r f; do
  if [ -e "$HOME/$f" ]; then mkdir -p "$B/$(dirname "$f")"; cp -a "$HOME/$f" "$B/$f"; fi
  mkdir -p "$HOME/$(dirname "$f")"; cp -a "$R/home/$f" "$HOME/$f"
done
OLD=$(cat "$R/.origin-home")
[ "$OLD" != "$HOME" ] && grep -rlI "$OLD" "$HOME/.config" "$HOME/.local/bin" "$HOME/.xinitrc" "$HOME/.bashrc" 2>/dev/null | xargs -r sed -i "s#$OLD#$HOME#g"
chmod +x "$HOME"/.local/bin/*
rm -f "$HOME/.cache/spicetify-ready"   # Spotify theme sets itself up on first open

# ---- Wallpapers ------------------------------------------------------------
say "Wallpapers"
mkdir -p "$HOME/wallpapers" "$HOME/Pictures/Screenshots" "$HOME/.cache/wal" "$HOME/.config/vesktop/themes" "$HOME/.config/spicetify/Themes/Wallust"
find "$R/wallpapers" -maxdepth 1 -type f ! -name current.txt -exec cp -n {} "$HOME/wallpapers/" \;
cur=$(cat "$R/wallpapers/current.txt" 2>/dev/null)
[ -f "$HOME/wallpapers/$cur" ] || cur=$(ls "$HOME/wallpapers" | grep -vi logo | head -n1)
echo "$HOME/wallpapers/$cur" > "$HOME/.cache/current-wallpaper"

# ---- dwm source ------------------------------------------------------------
say "dwm source"
mkdir -p "$HOME/.local/src"; rm -rf "$HOME/.local/src/dwm"; cp -r "$R/dwm" "$HOME/.local/src/dwm"
# Windows key is the mod key
sed -i 's/#define MODKEY Mod1Mask/#define MODKEY Mod4Mask/' "$HOME/.local/src/dwm/config.h"

# ---- Login screen and services ---------------------------------------------
say "Login screen and system services"
T=/usr/share/sddm/themes/rice
sudo mkdir -p "$T" /etc/sddm.conf.d /usr/share/xsessions
sudo cp -r "$R/system/sddm-theme/." "$T/"
sudo sed -i "s/property string user: \".*\"/property string user: \"$USER\"/" "$T/Main.qml"
sudo cp -f "$HOME/wallpapers/$cur" "$T/background.jpg"
sudo chown "$USER" "$T/background.jpg" "$T/theme.conf"
sudo install -m644 "$R/system/10-theme.conf" /etc/sddm.conf.d/10-theme.conf
sudo install -m755 "$R/system/dwm-session" /usr/local/bin/dwm-session
sudo install -m644 "$R/system/dwm.desktop" /usr/share/xsessions/dwm.desktop
if [ -f "$R/system/sddm-status" ]; then
  sudo install -m755 "$R/system/sddm-status" /usr/local/bin/sddm-status
  sudo install -m644 "$R/system/sddm-status.service" /etc/systemd/system/sddm-status.service
fi
if [ -f "$R/system/autorandr-extend.conf" ]; then
  sudo mkdir -p /etc/systemd/system/autorandr.service.d
  sudo install -m644 "$R/system/autorandr-extend.conf" /etc/systemd/system/autorandr.service.d/extend.conf
fi
sudo systemctl daemon-reload
# Find network printers by name
grep -q mdns_minimal /etc/nsswitch.conf || sudo sed -i 's/^hosts: mymachines /hosts: mymachines mdns_minimal [NOTFOUND=return] /' /etc/nsswitch.conf
sudo systemctl disable lightdm 2>/dev/null || true
for s in NetworkManager bluetooth sddm sddm-status cups.socket avahi-daemon; do sudo systemctl enable "$s" 2>/dev/null || true; done
if [ $VM = 1 ]; then
  sudo systemctl enable vboxservice 2>/dev/null || true
  sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target   # sleep breaks VMs
else
  sudo systemctl enable autorandr 2>/dev/null || true   # monitors plug in automatically
fi

# ---- Laptop hardware (skipped in a VM) -------------------------------------
if [ $VM = 0 ]; then
  say "Laptop: Intel sound + graphics drivers, touchpad, battery saver"
  # sof-firmware: speakers + mic on modern Intel laptops; intel-media-driver: video decoding
  sudo pacman -S --needed --noconfirm sof-firmware alsa-ucm-conf mesa vulkan-intel intel-media-driver tlp
  sudo systemctl enable tlp 2>/dev/null || true
  # Touchpad: tap to click, two-finger right click, ignore palm while typing
  sudo mkdir -p /etc/X11/xorg.conf.d
  printf '%s\n' 'Section "InputClass"' \
    '    Identifier "touchpad"' \
    '    MatchIsTouchpad "on"' \
    '    Driver "libinput"' \
    '    Option "Tapping" "on"' \
    '    Option "ClickMethod" "clickfinger"' \
    '    Option "DisableWhileTyping" "on"' \
    'EndSection' | sudo tee /etc/X11/xorg.conf.d/30-touchpad.conf >/dev/null
fi

# ---- Colours + build dwm ---------------------------------------------------
say "Colours from the wallpaper, then building dwm"
wallust run "$HOME/wallpapers/$cur" >/dev/null || true
sed -i 's/= *#/= /' "$HOME/.config/spicetify/Themes/Wallust/color.ini" 2>/dev/null || true
cd "$HOME/.local/src/dwm" && make clean >/dev/null && sudo make install >/dev/null && cd "$R"

say "Done! Reboot with:  sudo reboot"
echo "Then see 'After installing' in the README (Spotify, Discord and Firefox need one click each)."
