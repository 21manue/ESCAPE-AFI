#!/bin/sh
# Renders the 4 preset views to shots/viewN.png (real GPU render via Movie Maker mode).
GODOT="${GODOT:-/c/Users/boghi/Desktop/Godot_v4.7-stable_win64.exe}"
cd "$(dirname "$0")/.."
mkdir -p shots/tmp
for v in ${@:-1 2 3 4}; do
  rm -f shots/tmp/*
  timeout 240 "$GODOT" --path . --resolution 1600x900 --fixed-fps 10 --quit-after 40 --write-movie shots/tmp/f.png -- --view=$v >/dev/null 2>&1
  last=$(ls shots/tmp/*.png | sort | tail -n 1)
  cp "$last" shots/view$v.png && echo "view$v ok"
done
rm -rf shots/tmp
