#!/bin/bash
# Videonun küçük resmi (1280×720): Yutpa'nın ağzı açık, önünde alp, köşede logo. Önce cek.sh -s sahne yutma; ffmpeg gerekir.
cd "$(dirname "$0")/../.." || exit 1
AT=$(awk '/AN yuttu/{print $3 - 0.05}' build/tanitim/ham4/yutma.log)
ffmpeg -v error -y -ss "$AT" -i build/tanitim/ham4/yutma.avi -i assets/ui/frames/logo.png -filter_complex \
	"[0]crop=1280:720:320:216,eq=gamma=1.18:contrast=1.05:saturation=1.05[a];[1]scale=iw*3:-1:flags=neighbor[b];[a][b]overlay=W-w-22:14" \
	-frames:v 1 build/tanitim/KUT-kucuk-resim.png </dev/null
