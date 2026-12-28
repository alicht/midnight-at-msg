#!/bin/bash
# build_site.sh GODOT   rebuilds the 3D part of the website and its front page, into the folder above this one.
# GODOT is the Godot 4.7 program, with its web export templates installed. Needs python3 with pillow, fonttools and brotli.
# It does not remake the films (f_*.mp4, v_*.mp4): see tools/film.sh and tools/phone_films.txt.
set -e; cd "$(dirname "$0")"; G="$1"; SITE="$(cd .. && pwd)"; W="$(mktemp -d)"
"$G" --headless --path game --import > "$W/import.log" 2>&1 || true
"$G" --headless --path game --export-release Web "$W/index.html" > "$W/export.log" 2>&1 || true
[ -s "$W/index.pck" ] || { echo "The export failed:"; tail -20 "$W/export.log"; exit 1; }
"$G" --headless --path game --script res://../tools/packs.gd -- "$SITE" > "$W/packs.log" 2>&1
gzip -9 -n -c "$W/index.pck" > "$SITE/core.bin"; gzip -9 -n -c "$W/index.wasm" > "$SITE/wasm.bin"; cp "$W"/index.js "$W"/index.audio.*.js "$SITE/"
python3 tools/front_page.py "$SITE" slides/*.jpg; echo "Done. Try it: python3 -m http.server --directory '$SITE' 8000   then open http://localhost:8000"
