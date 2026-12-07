#!/usr/bin/env bash
# Safe update: snapper pre-snapshot -> pacman -Syu -> snapper post-snapshot.
# Keeps only the last KEEP update pairs (deleted through snapper, so its records stay consistent).
# Roll back: boot the "pre" snapshot from the GRUB menu (grub-btrfs), or
#            sudo snapper -c root undochange <pre>..<post>

set -euo pipefail

CONFIG="root"
DESC="update_safely"
KEEP=2   # update pairs to keep (each pair = pre + post)

if [[ $EUID -ne 0 ]]; then
    echo "Run as root."
    exit 1
fi

pre=$(snapper -c "$CONFIG" create -t pre -p -d "$DESC")
echo "Pre-update snapshot: #$pre"

rc=0
pacman -Syu || rc=$?

post=$(snapper -c "$CONFIG" create -t post --pre-number "$pre" -p -d "$DESC")
echo "Post-update snapshot: #$post"

# Prune old update snapshots (only ones this script made; timeline snapshots are untouched).
mapfile -t old < <(
    snapper -c "$CONFIG" --csvout list --columns number,description \
        | awk -F, -v d="$DESC" '$2 == d {print $1}' \
        | sort -n | head -n "-$((KEEP * 2))"
)
if (( ${#old[@]} )); then
    echo "Deleting old update snapshots: ${old[*]}"
    snapper -c "$CONFIG" delete "${old[@]}"
fi

exit "$rc"
