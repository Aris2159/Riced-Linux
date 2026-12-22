#!/bin/sh
# collect.sh - copy the live rice from this machine into the repo.
# Run it again whenever you change something, then commit and push.
set -e
R="$(cd "$(dirname "$0")" && pwd)"
H="$R/home"
mkdir -p "$H/.config" "$R/wallpapers"
echo "$HOME" > "$R/.origin-home"   # install.sh swaps this for the new home folder

# Shell and X startup
cp -f ~/.xinitrc ~/.bashrc ~/.bash_profile "$H/"

# App configs
for d in picom rofi kitty dunst wallust gtk-3.0 autorandr pacman; do
  [ -d "$HOME/.config/$d" ] && { rm -rf "$H/.config/$d"; cp -r "$HOME/.config/$d" "$H/.config/"; }
done

# Spotify and Discord themes only (never any login data)
if [ -d ~/.config/spicetify/Themes/Wallust ]; then
  mkdir -p "$H/.config/spicetify/Themes"; rm -rf "$H/.config/spicetify/Themes/Wallust"
  cp -r ~/.config/spicetify/Themes/Wallust "$H/.config/spicetify/Themes/"
fi
if [ -d ~/.config/vesktop/themes ]; then
  mkdir -p "$H/.config/vesktop"; rm -rf "$H/.config/vesktop/themes"
  cp -r ~/.config/vesktop/themes "$H/.config/vesktop/"
fi

# Scripts (statusbar, setwall, lock, popups, screenshot, mediakey...)
rm -rf "$H/.local/bin"; mkdir -p "$H/.local/bin"
find ~/.local/bin -maxdepth 1 -type f -exec cp -f {} "$H/.local/bin/" \;

# Patched dwm source, without build files
rm -rf "$R/dwm"; cp -r ~/.local/src/dwm "$R/dwm"
(cd "$R/dwm" && make clean >/dev/null 2>&1 || true; rm -rf .git *.orig *.rej)

# Login screen and system files
S="$R/system"; rm -rf "$S"; mkdir -p "$S/sddm-theme"
cp -r /usr/share/sddm/themes/rice/. "$S/sddm-theme/"
cp /etc/sddm.conf.d/10-theme.conf /usr/local/bin/dwm-session /usr/share/xsessions/dwm.desktop "$S/"
[ -f /usr/local/bin/sddm-status ] && cp /usr/local/bin/sddm-status /etc/systemd/system/sddm-status.service "$S/"
[ -f /etc/systemd/system/autorandr.service.d/extend.conf ] && cp /etc/systemd/system/autorandr.service.d/extend.conf "$S/autorandr-extend.conf"

# Wallpapers (and which one is current)
cp -f ~/wallpapers/* "$R/wallpapers/" 2>/dev/null || true
basename "$(cat ~/.cache/current-wallpaper)" > "$R/wallpapers/current.txt"

# Package lists (official repos / AUR)
pacman -Qqen | grep -vxE '.*-debug' > "$R/pkglist.txt"
pacman -Qqem | grep -vxE 'yay-bin|yay|.*-debug' > "$R/aurlist.txt" || true

echo "=== collected into $R ==="
