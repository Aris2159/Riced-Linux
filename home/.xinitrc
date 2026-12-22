#!/bin/sh
# ~/.xinitrc - starts everything, then dwm.
# Used by the login screen (dwm-session) and by `startx`.

# My commands live in ~/.local/bin
export PATH="$HOME/.local/bin:$PATH"
export TERMINAL=kitty

# Let notifications (and other services) find this screen
dbus-update-activation-environment --systemd DISPLAY XAUTHORITY

# VirtualBox screen resize + clipboard (skipped on the laptop)
command -v VBoxClient-all >/dev/null && VBoxClient-all

# Keyboard layout and normal cursor
setxkbmap us
xsetroot -cursor_name left_ptr

# Last wallpaper chosen with setwall
WALL="$HOME/wallpapers/wall1.jpg"
[ -f ~/.cache/current-wallpaper ] && WALL="$(cat ~/.cache/current-wallpaper)"
feh --bg-fill "$WALL"

# Compositor (settings in ~/.config/picom/picom.conf)
# Restore the last brightness (software dimming in the VM)
bright set "$(bright)"

"$HOME/.local/bin/picomcolor"   # glow in the wallpaper accent colour
# Lock before sleep (and lid close) and after 10 min idle
xss-lock -- "$HOME/.local/bin/lock" &

# Refresh the bar the moment a song starts, stops or changes (no polling)
(playerctl --follow metadata --format "{{status}} {{title}}" 2>/dev/null | while read -r _; do pkill -USR1 -x statusbar; done) &

picom -b &

# Load the wallpaper colours into dwm once it has started
(sleep 2; xdotool key --clearmodifiers ctrl+shift+F5) &

# Notifications (style in ~/.config/dunst/dunstrc, made by wallust)
(sleep 1; dunst) &   # after picom, so corners can be see-through

# Bar text: bell, network, volume, battery, date
statusbar &

# Run dwm. Alt+Shift+q leaves the loop and logs out.
while true; do
  dwm
  [ -f /tmp/dwm-restart ] && rm /tmp/dwm-restart && continue
  break
done
