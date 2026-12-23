#!/bin/bash
# Çekimleri oyundan videoya alır, üçü aynı anda: G=<godot> bash tools/trailer/cek.sh agac dusus ...
cd "$(dirname "$0")/../.." || exit 1
mkdir -p build/tanitim/ham2
export G
# 1080p ve iyi görüntü yalnızca çekim sürerken: oyunun kendi ayarı değişmez
printf '[display]\nwindow/size/window_width_override=1920\nwindow/size/window_height_override=1080\nwindow/size/borderless=true\n[editor]\nmovie_writer/mjpeg_quality=0.97\n' > override.cfg
trap 'rm -f override.cfg' EXIT
printf '%s\n' "$@" | xargs -P 3 -I{} bash -c '
mkdir -p build/tanitim/kayit_{}; export APPDATA="$(cygpath -w "$PWD/build/tanitim/kayit_{}")"
timeout 400 "$G" --path . --resolution 1920x1080 --fixed-fps 60 --write-movie "build/tanitim/ham2/{}.avi" -s res://tools/trailer/cekim.gd -- {} > build/tanitim/ham2/{}.log 2>&1
echo "{}: $(grep -E "^(AN|SON)|SCRIPT ERROR|Movie|resolution" build/tanitim/ham2/{}.log | tr "\n" ";" | cut -c1-400)"'
