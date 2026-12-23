#!/bin/bash
# Kareleri oyunun gerçek kaydına dokunmadan, üç süreçte alır: G=<godot> bash tools/kareler.sh <etiket> [kare]...
cd "$(dirname "$0")/.." || exit 1
tag=$1; shift
names=("$@")
[ $# -eq 0 ] && names=(tepegoz yelbegen2 yelbegen otag kaz orman tamu magara oba sabah dag tunel kurgan)
mkdir -p "build/grafik/$tag"
for part in 0 1 2; do
	mine=(); for i in "${!names[@]}"; do [ $((i % 3)) -eq $part ] && mine+=("${names[$i]}"); done
	[ ${#mine[@]} -eq 0 ] && continue
	mkdir -p "build/grafik/kayit$part"
	APPDATA="$(cygpath -w "$PWD/build/grafik/kayit$part")" timeout 200 "$G" --path . --resolution 1920x1080 --windowed --fixed-fps 60 \
		-s res://tools/kareler.gd -- "$tag" "${mine[@]}" 2>&1 | grep -E "KARE|SCRIPT ERROR|Parse Error|Failed|res://.*:[0-9]+" &
done
wait
