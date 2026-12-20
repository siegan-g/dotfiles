#!/usr/bin/env sh

COLOR_CONF="$HOME/.config/bemenu/colors.conf"

if [[ -f "$COLOR_CONF" ]]; then
    source "$COLOR_CONF"
fi

font="FiraCode Nerd Font Propo Bold 10.5"
height=35
cursor_height=20
cursor_width=1
entry_padding=10


while [[ $# -gt 0 ]]; do
    case "$1" in
        --run)
            mode="run"
            shift
            ;;
        --clipboard)
            mode="clipboard"
            shift
            ;;
        -h|--help)
            echo "Usage $0 [--run|--clipboard]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

set -- \
    -H "$height" \
    --ch "$cursor_height" \
    --cw "$cursor_width" \
    --hp "$entry_padding" \
    --fn "$font" \
    --tb "$BG" \
    --tf "$FG" \
    --fb "$BG" \
    --ff "$FG" \
    --cb "$BG" \
    --cf "$FG" \
    --nb "$BG" \
    --nf "$FG" \
    --hb "$HIGHLIGHT_BG" \
    --hf "$HIGHLIGHT_FG" \
    --sb "$BG" \
    --sf "$FG" \
    --ab "$BG" \
    --af "$FG"

if [[ $mode == 'run' ]]; then
   bemenu-run "$@" --prompt $mode
elif [[ $mode == 'clipboard' ]]; then
    cliphist list | bemenu --prompt $mode "$@" | cliphist decode | wl-copy
fi
