#!/bin/bash
# film.sh GODOT YEAR FRAMES_FOLDER OUT.mp4   renders one show, start to end, as the film the web page plays while the 3D loads
set -e; mkdir -p "$3"
LAZY=1 FILM="$2:0:9999:$3" xvfb-run -a -s "-screen 0 1280x720x24" "$1" --path "$(dirname "$0")/../game" --resolution 1280x720 --fixed-fps 24 > "$3/log.txt" 2>&1 || true
ffmpeg -y -loglevel error -framerate 24 -i "$3/%05d.jpg" -an -c:v libx264 -preset slow -crf 25 -maxrate 3M -bufsize 6M -profile:v high -pix_fmt yuv420p -movflags +faststart "$4"
