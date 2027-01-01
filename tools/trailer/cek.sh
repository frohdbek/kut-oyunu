#!/bin/bash
# Çekimleri oyundan videoya alır, üçü aynı anda: G=<godot> bash tools/trailer/cek.sh [-s <betik>] [-k] agac dusus ...
# -s: çekimlerin betiği (cekim | sahne), -k: küçük ve hızlı deneme (960x540, ham klasörü "deneme")
cd "$(dirname "$0")/../.." || exit 1
export G BETIK=cekim HAM=ham4 EN=1920 BOY=1080
while [[ $1 == -* ]]; do case $1 in -s) BETIK=$2; shift 2;; -k) HAM=deneme EN=960 BOY=540; shift;; esac; done
mkdir -p build/tanitim/$HAM
# 1080p ve iyi görüntü yalnızca çekim sürerken: oyunun kendi ayarı değişmez
printf '[display]\nwindow/size/window_width_override=%s\nwindow/size/window_height_override=%s\nwindow/size/borderless=true\n[editor]\nmovie_writer/mjpeg_quality=0.97\n' $EN $BOY > override.cfg
trap 'rm -f override.cfg' EXIT
printf '%s\n' "$@" | xargs -P 4 -I{} bash -c '
mkdir -p build/tanitim/kayit_{}; export APPDATA="$(cygpath -w "$PWD/build/tanitim/kayit_{}")"
timeout 400 "$G" --path . --resolution ${EN}x$BOY --fixed-fps 60 --write-movie "build/tanitim/$HAM/{}.avi" -s res://tools/trailer/$BETIK.gd -- {} > build/tanitim/$HAM/{}.log 2>&1 </dev/null
echo "{}: $(grep -E "^(AN|SON|YAVRU)|SCRIPT ERROR|Parse Error|at: .*trailer" build/tanitim/$HAM/{}.log | tr "\n" ";" | cut -c1-700)"'
