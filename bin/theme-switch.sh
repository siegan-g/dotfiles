
#!/usr/bin/env sh

HELP="Usage $0 [--mode]"
LIGHT_WALL="$HOME/wallpapers/light_grid.png"
DARK_WALL="$HOME/wallpapers/dark_grid.png"
STATE_FILE="$HOME/.local/state/theme-mode"

mkdir -p "$(dirname "$STATE_FILE")"

current_mode="$(cat "$STATE_FILE" 2>/dev/null || echo "light")"

## NOTE:swaybg spawns a new process on each call so the old one needs to be killed

PREV_SWAYBG_PIDS=$(pgrep -x swaybg)

if [[ $current_mode == 'dark' ]]; then
    matugen image "$LIGHT_WALL" -m light -t "scheme-monochrome" --source-color-index=0
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
    swaybg -i "$LIGHT_WALL" >/dev/null 2>&1 &
    sleep 0.5
    [[ -n "$PREV_SWAYBG_PIDS" ]] && kill $PREV_SWAYBG_PIDS 2>/dev/null
    echo "light" > $STATE_FILE
elif [[ $current_mode == 'light' ]]; then
    matugen image "$DARK_WALL" -m dark -t "scheme-monochrome" --source-color-index=0
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    swaybg -i "$DARK_WALL" >/dev/null 2>&1 &
    sleep 0.5
    [[ -n "$PREV_SWAYBG_PIDS" ]] && kill $PREV_SWAYBG_PIDS 2>/dev/null
    echo "dark" > $STATE_FILE
fi
