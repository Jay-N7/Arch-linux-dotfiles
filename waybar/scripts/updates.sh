#!/bin/sh
# waybar custom/updates: number of pending official-repo (pacman) updates. No AUR.
# Checks the internet at most once a day. Every other run just reads a small cache file.
# If you install/upgrade something, it recounts offline (no download) so the number stays right.
# Needs: pacman-contrib (checkupdates)

DIR="${XDG_CACHE_HOME:-$HOME/.cache}/waybar-updates"
COUNT="$DIR/count"          # last known number
STAMP="$DIR/last-check"     # when we last checked online
mkdir -p "$DIR"

now=$(date +%s)
last=$(stat -c %Y "$STAMP" 2>/dev/null || echo 0)

if [ $((now - last)) -ge 86400 ]; then
    # once a day: sync a private copy of the package db (never touches pacman's real one)
    out=$(checkupdates 2>/dev/null); rc=$?
    if [ "$rc" -eq 0 ] || [ "$rc" -eq 2 ]; then      # 0 = updates, 2 = none
        printf '%s' "$out" | grep -c . > "$COUNT"
        touch "$STAMP"
    fi                                                # offline/failed: keep old number, retry next hour
elif [ /var/lib/pacman/local -nt "$COUNT" ]; then
    # you installed or upgraded something since the last count: recount offline
    out=$(checkupdates --nosync 2>/dev/null); rc=$?
    if [ "$rc" -eq 0 ] || [ "$rc" -eq 2 ]; then
        printf '%s' "$out" | grep -c . > "$COUNT"
    else
        touch "$COUNT"
    fi
fi

n=$(cat "$COUNT" 2>/dev/null || echo 0)
if [ "${n:-0}" -gt 0 ]; then
    printf '{"text": "%s", "tooltip": "%s pacman updates (click to update)"}\n' "$n" "$n"
else
    echo '{"text": ""}'
fi
