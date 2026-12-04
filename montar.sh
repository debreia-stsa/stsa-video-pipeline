#!/bin/bash
# Uso: montar.sh SAIDA.mp4 CLIPE1:INICIO:FIM [CLIPE2:INICIO:FIM ...]  (env: SRT=legenda.srt  LOGO=logo.png|logo.mp4  CARTAO_SEG=3  MUSIC=faixa.ogg MUSIC_VOL=0.18 MUSIC_START=0)
# Corta cada clipe (com audio) nos pontos, une, normaliza audio, queima legenda e fecha com a marca. Saida 832x1120 (3:4) H.264.
set -e
OUT=$1; shift
W=832; H=1120; i=0; ins=""; fc=""
for spec in "$@"; do
  IFS=: read f a b <<<"$spec"
  ins="$ins -ss $a -to $b -i $f"
  fc="$fc[$i:v]scale=$W:$H,setsar=1,fps=24,format=yuv420p[v$i];[$i:a]aresample=44100,aformat=channel_layouts=stereo[a$i];"
  i=$((i+1))
done
cat=""; for ((k=0;k<i;k++)); do cat="$cat[v$k][a$k]"; done
fc="$fc${cat}concat=n=$i:v=1:a=1[v][a]"
ffmpeg -y -v error $ins -filter_complex "$fc" -map "[v]" -map "[a]" -c:v libx264 -preset veryfast -crf 20 -c:a aac -b:a 192k /tmp/_corpo.mp4
VF="null"
[ -n "$SRT" ] && VF="subtitles=$SRT:force_style='FontName=DejaVu Sans,Bold=1,FontSize=11,Alignment=2,MarginV=60,Outline=2,Shadow=0'"
ffmpeg -y -v error -i /tmp/_corpo.mp4 -vf "$VF" -af "loudnorm=I=-16:TP=-1.5:LRA=11" -c:v libx264 -preset veryfast -crf 20 -c:a aac -b:a 192k /tmp/_leg.mp4
if [ -n "$MUSIC" ]; then
  MV=${MUSIC_VOL:-0.18}; MS=${MUSIC_START:-0}
  D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 /tmp/_leg.mp4)
  FO=$(python3 -c "print(max(0,$D-$MS-1.5))")
  ffmpeg -y -v error -i /tmp/_leg.mp4 -ss 0 -i "$MUSIC" -filter_complex "[1:a]atrim=0:$(python3 -c "print($D-$MS)"),asetpts=PTS-STARTPTS,volume=$MV,afade=t=in:d=1,afade=t=out:st=$FO:d=1.5,adelay=$(python3 -c "print(int($MS*1000))")|$(python3 -c "print(int($MS*1000))")[m];[0:a][m]amix=inputs=2:duration=first:normalize=0[a]" -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k /tmp/_mus.mp4
  mv /tmp/_mus.mp4 /tmp/_leg.mp4
fi
if [ -n "$LOGO" ]; then
  S=${CARTAO_SEG:-3}
  case "$LOGO" in
    *.mp4) ffmpeg -y -v error -i "$LOGO" -vf "scale=$W:$H:force_original_aspect_ratio=decrease,pad=$W:$H:(ow-iw)/2:(oh-ih)/2:color=white,fps=24,format=yuv420p" -an -c:v libx264 -preset veryfast -crf 20 /tmp/_cartao.mp4;;
    *) ffmpeg -y -v error -loop 1 -t $S -i "$LOGO" -vf "scale=$W:$H:force_original_aspect_ratio=decrease,pad=$W:$H:(ow-iw)/2:(oh-ih)/2:color=white,fps=24,format=yuv420p" -an -c:v libx264 -preset veryfast -crf 20 /tmp/_cartao.mp4;;
  esac
  ffmpeg -y -v error -i /tmp/_leg.mp4 -i /tmp/_cartao.mp4 -f lavfi -t 30 -i anullsrc=r=44100:cl=stereo -filter_complex "[0:v][0:a][1:v][2:a]concat=n=2:v=1:a=1[v][a]" -map "[v]" -map "[a]" -shortest -c:v libx264 -preset veryfast -crf 20 -c:a aac "$OUT"
else cp /tmp/_leg.mp4 "$OUT"; fi
echo ok "$OUT"
