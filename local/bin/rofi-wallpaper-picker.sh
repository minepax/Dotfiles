#!/bin/bash

WALL_DIR="$HOME/Pictures/Wallpapers"
CACHE_DIR="$HOME/.cache/rofi-wallpaper-thumbs"
mkdir -p "$CACHE_DIR"

# Gather image files (sorted naturally)
mapfile -t WALLS < <(find "$WALL_DIR" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort -V)

if [ ${#WALLS[@]} -eq 0 ]; then
    notify-send "Wallpaper Picker" "No wallpapers found in $WALL_DIR"
    exit 1
fi

# Build rofi entries with cached thumbnails
ENTRIES=""
for wall in "${WALLS[@]}"; do
    filename=$(basename "$wall")
    name="${filename%.*}"
    thumb="$CACHE_DIR/$filename.png"

    # Generate 16:9 cropped thumbnail once if missing or outdated
    if [ ! -f "$thumb" ] || [ "$wall" -nt "$thumb" ]; then
        if command -v magick >/dev/null 2>&1; then
            magick "$wall" -resize "480x270^" -gravity center -extent 480x270 "$thumb" 2>/dev/null
        elif command -v convert >/dev/null 2>&1; then
            convert "$wall" -resize "480x270^" -gravity center -extent 480x270 "$thumb" 2>/dev/null
        else
            thumb="$wall"
        fi
    fi

    ENTRIES+="${name}\0icon\x1f${thumb}\n"
done

# Launch Rofi with horizontal row-major flow and tight 16:9 card spacing
CHOICE=$(printf "%b" "$ENTRIES" | rofi -dmenu -i -show-icons -theme-str '
    window {
        width: 1050px;
        location: center;
        anchor: center;
    }

    mainbox {
        children: [ "textbox-title", "listview" ];
    }

    textbox-title {
        content: "Wallpaper Picker";
    }

    listview {
        columns: 3;
        lines: 1;
        spacing: 20px;
        fixed-height: true;
    }

    element {
        orientation: vertical;
        border-radius: 12px;
        padding: 16px;
    }

    element-icon {
        size: 250px;
        margin: -42px 0px -44px 0px;
        horizontal-align: 0.5;
        vertical-align: 0.5;
    }

    element-text {
        horizontal-align: 0.5;
        vertical-align: 0.5;
    }
')

[ -z "$CHOICE" ] && exit 0

# Match the chosen name back to its full file path and apply via awww
for wall in "${WALLS[@]}"; do
    filename=$(basename "$wall")
    if [[ "${filename%.*}" == "$CHOICE" ]]; then
        awww img --transition-type random --transition-fps 100 "$wall"
        break
    fi
done
