#!/usr/bin/env bash
# ~/scripts/ask-ai.sh — Super+A: floating "ask AI" popup backed by Codex (GPT-6-Luna + live web search).
#
#   Enter       answer here, in the popup (follow-ups remember this popup's conversation)
#   Alt+Enter   open the question in a full Codex session in a normal kitty window
#   Esc         close (also Super+A again, or Ctrl+D)
#   Ctrl+C      cancel an answer that's still being generated
#
# Nothing runs while the popup is closed. Each answer is a one-off `codex exec --ephemeral`
# (no session files); the conversation lives in a temp dir in RAM that is deleted on close.

CLASS=ask-ai
MODEL=gpt-6-luna
EFFORT=low

# ---------- outside: toggle the popup ----------
if [ "$1" != "--inside" ]; then
    pkill -f -- "kitty --class $CLASS " && exit 0          # open → close it
    exec kitty --class "$CLASS" \
        -o font_size=11.5 -o background_opacity=1 -o cursor_trail=0 -o confirm_os_window_close=0 -o window_padding_width=12 \
        "$0" --inside
fi

# ---------- inside the popup ----------
TMP=$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/ask-ai.XXXXXX")  # tmpfs: never touches the disk
CPID=
cleanup() { [ -n "$CPID" ] && kill "$CPID" 2>/dev/null; rm -rf "$TMP"; }
trap cleanup EXIT
trap 'exit 0' HUP TERM                                     # window closed / Super+A

P=$'\e[34m'; DIM=$'\e[90m'; B=$'\e[1m'; R=$'\e[0m'           # blue = purple in the mono kitty theme
FULL='@@ask-ai-full@@'; QUIT='@@ask-ai-quit@@'

# readline keys for `read -e`: Alt+Enter and Esc submit the line with a marker
cat > "$TMP/inputrc" <<EOF
\$include /etc/inputrc
set keyseq-timeout 25
set bell-style none
set horizontal-scroll-mode off
"\e\r": "\C-e $FULL\C-j"
"\e": "\C-a\C-k$QUIT\C-j"
EOF
export INPUTRC="$TMP/inputrc"

SYS="Be concise and direct.
Use markdown (headings, lists, short code blocks with a language tag; avoid wide tables).
Don't hard-wrap prose: write each paragraph or list item as one line; the terminal wraps it.
Use web search for anything recent or time-sensitive. Don't read files or run commands; just answer."

GLOW_STYLE="$HOME/.config/glow/ask-ai.json"   # monochrome + purple, matches the kitty theme
# markdown → terminal: glow if installed (runs only while printing an answer), else a tiny sed fallback
render() {
    if command -v glow >/dev/null; then
        # setsid: no controlling tty, so glow can't send colour/cursor queries whose replies
        # would land in the next prompt as junk; CLICOLOR_FORCE keeps the colours on.
        # -w 0: no hard wrapping, so kitty soft-wraps and the text reflows when the window is resized
        CLICOLOR_FORCE=1 COLORTERM=truecolor setsid -w \
            glow -s "$GLOW_STYLE" -w 0 "$1" </dev/null 2>/dev/null
    else
        sed -E -e "s/\*\*([^*]+)\*\*/${B}\1${R}/g" \
               -e "s/\`([^\`]+)\`/${P}\1${R}/g" \
               -e "s/^#{1,6} +(.*)/${B}\1${R}/" "$1"
    fi
}

with_context() {  # $1 = question → prompt including this popup's earlier Q&A
    if [ -s "$TMP/chat.txt" ]; then
        printf 'Conversation so far:\n%s\n\nFollow-up question: %s' "$(tail -c 12000 "$TMP/chat.txt")" "$1"
    else
        printf '%s' "$1"
    fi
}

printf '%sHow may I help you sir%s\n\n' "$B" "$R"
while :; do
    q=
    IFS= read -e -r -p $'\001'"${P}"$'\002'"❯"$'\001'"${R}"$'\002'" " q || exit 0           # Ctrl+D also closes
    [[ $q == *"$QUIT"* ]] && exit 0
    if [[ $q == *"$FULL"* ]]; then                          # Alt+Enter → full session
        q=${q//" $FULL"/}; q=${q//$FULL/}
        [ -z "${q//[[:space:]]/}" ] && continue
        setsid -f kitty --directory "$HOME" codex --search -m "$MODEL" "$(with_context "$q")" >/dev/null 2>&1
        exit 0
    fi
    [ -z "${q//[[:space:]]/}" ] && continue
    history -s -- "$q"

    printf '%sthinking…%s' "$DIM" "$R"
    codex --search exec --ephemeral --skip-git-repo-check -s read-only \
        -m "$MODEL" -c "model_reasoning_effort=\"$EFFORT\"" -C "$TMP" \
        -o "$TMP/answer.md" "$SYS

$(with_context "$q")" >"$TMP/log.txt" 2>&1 &
    CPID=$!
    trap 'kill $CPID 2>/dev/null' INT                       # Ctrl+C cancels this answer
    wait "$CPID"; rc=$?
    trap - INT; CPID=
    printf '\r\e[K'

    if [ $rc -eq 0 ] && [ -s "$TMP/answer.md" ]; then
        render "$TMP/answer.md"; echo
        printf 'Q: %s\nA: %s\n\n' "$q" "$(cat "$TMP/answer.md")" >> "$TMP/chat.txt"
    elif [ $rc -ge 128 ]; then
        printf '%scancelled%s\n\n' "$DIM" "$R"
    else
        printf '\e[31mcodex failed (exit %s):%s\n' "$rc" "$R"; tail -n 5 "$TMP/log.txt"; echo
    fi
    rm -f "$TMP/answer.md"
done
