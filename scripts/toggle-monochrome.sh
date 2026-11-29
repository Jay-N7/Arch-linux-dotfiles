#!/bin/bash
# Super+Shift+B: switch between the two looks.
#   mono    = monochrome bar + spotlight rofi with coloured icons
#   minimal = i3bar-style bar + dmenu-style rofi
# waybar/config.jsonc, waybar/style.css and rofi/config.rasi are symlinks; this just re-points them.
# Nothing runs in the background. Rofi reads its config fresh on next launch.
set -e

W="$HOME/.config/waybar"
R="$HOME/.config/rofi"

if [ "$(readlink "$W/config.jsonc")" = "mono.jsonc" ]; then next=minimal; else next=mono; fi

ln -sfn "$next.jsonc" "$W/config.jsonc"
ln -sfn "$next.css"   "$W/style.css"
ln -sfn "$next.rasi"  "$R/config.rasi"

# Rofi slide direction: from the top for mono (dropdown), from the bottom for minimal (dmenu strip).
# SetRofiSlide is defined in ~/.config/hypr/hyprland.lua.
if [ "$next" = minimal ]; then on=true; else on=false; fi
hyprctl eval "SetRofiSlide($on)" >/dev/null

# Restart waybar so it loads the new look, but only if it was showing (Super+B hides it).
if pkill -x waybar; then
    while pgrep -x waybar >/dev/null; do sleep 0.05; done
    setsid waybar >"$HOME/.cache/waybar-launch.log" 2>&1 </dev/null &
fi
