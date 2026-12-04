#!/bin/bash
# Uso: kenburns.sh SAIDA.mp4 SEG_POR_IMAGEM img1 img2 ...  (zoom lento alternando entrada/saida, 832x1120, 24fps, sem audio)
set -e
OUT=$1; SEG=$2; shift 2; W=832; H=1120; FR=$((SEG*24)); i=0; ins=""; fc=""
for im in "$@"; do
  ins="$ins -i $im"
  if [ $((i%2)) -eq 0 ]; then Z="min(zoom+0.0007,1.15)"; else Z="if(eq(on,0),1.15,max(zoom-0.0007,1.0))"; fi
  fc="$fc[$i:v]scale=1664:2240:force_original_aspect_ratio=increase,crop=1664:2240,zoompan=z='$Z':d=$FR:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=${W}x${H}:fps=24,setsar=1,format=yuv420p[v$i];"
  i=$((i+1))
done
cat=""; for ((k=0;k<i;k++)); do cat="$cat[v$k]"; done
ffmpeg -y -v error $ins -filter_complex "$fc${cat}concat=n=$i:v=1:a=0[v]" -map "[v]" -c:v libx264 -preset veryfast -crf 20 "$OUT"
echo ok "$OUT"
