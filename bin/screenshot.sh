#!/usr/bin/env sh

DIR="$(xdg-user-dir PICTURES)/screenshots"
FILE="$DIR/$(date +'%s.png')"
mode=screen
clipboard=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --screen)
            mode="screen"
            shift
            ;;
        --region)
            mode="region"
            shift
            ;;
        --clipboard)
            clipboard=true
            shift
            ;;
        -h|--help)
            echo "Usage $0 [--screen|--region] [--clipboard]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Usage $0 [--screen|--region] [--clipboard]" >&2
            exit 1
            ;;
    esac
done

if [[ ! -d "$DIR" ]]; then
    mkdir -p "$DIR"
fi

if [[ "$mode" == "region" ]]; then
    if [[ "$clipboard" == true ]]; then
        grim -g "$(slurp)" - | wl-copy && notify-send "Screenshot Copied To Clipboard"
    else
        grim -g "$(slurp)" $FILE && notify-send -i $FILE "Screenshot Saved"
    fi
else
    if [[ "$clipboard" == true ]]; then
        grim - | wl-copy && notify-send "Screenshot Copied To Clipboard"
    else
        grim $FILE && notify-send -i $FILE "Screenshot Saved"
    fi
fi
