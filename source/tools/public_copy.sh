#!/bin/bash
# public_copy.sh GODOT FONT_DIR NEW_FOLDER   a copy of the project for the public version: the pictures and marks that belong to others are swapped for tools/public_art.py before anything is built, so they are never in it
set -e; R="$(cd "$(dirname "$0")/.." && pwd)"; mkdir -p "$3/tools"; cp -r "$R/game" "$3/"; cp "$R/tools/packs.gd" "$R/tools/teaser.json" "$3/tools/"
python3 "$R/tools/public_art.py" "$2" "$3/game/textures" "$R/game/textures/shows.png"
for t in banners ring flag_2017 spock_2025 shows; do rm -f "$3"/game/.godot/imported/$t.png-*; done
sed -i "s/Look up: the Rangers' banners hang over the far end, the Knicks' over the stage\./Look up: there is a banner in the rafters for every one of the shows./" "$3"/game/scripts/*.gd; ! grep -rn "Rangers' banners" "$3"/game/scripts
"$1" --headless --path "$3/game" --import > "$3/import.log" 2>&1; ls "$3"/game/.godot/imported | grep -c "^\(banners\|ring\|flag_2017\|spock_2025\|shows\).png"
