#!/bin/bash
# Uso: qa_video.sh VIDEO.mp4  -> confere duracao, resolucao, audio, volume (LUFS), silencio e extrai 6 quadros em /tmp/qa_<nome>/ para olhar
V=$1; N=$(basename "$V" .mp4); D=/tmp/qa_$N; mkdir -p $D
ffprobe -v error -show_entries stream=codec_type,codec_name,width,height,r_frame_rate -show_entries format=duration -of default=nw=1 "$V"
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$V")
ffmpeg -v info -i "$V" -af ebur128=peak=true -f null - 2>&1 | grep -E "I:|Peak:" | tail -2
echo "silencios >2s:"; ffmpeg -v info -i "$V" -af silencedetect=n=-45dB:d=2 -f null - 2>&1 | grep -E "silence_(start|end)" | head
for k in 1 2 3 4 5 6; do T=$(python3 -c "print($DUR*$k/7)"); ffmpeg -y -v error -ss $T -i "$V" -frames:v 1 -vf scale=360:-1 $D/q$k.jpg; done
ffmpeg -y -v error -i $D/q1.jpg -i $D/q2.jpg -i $D/q3.jpg -i $D/q4.jpg -i $D/q5.jpg -i $D/q6.jpg -filter_complex hstack=inputs=6 $D/contato.jpg
echo "quadros: $D/contato.jpg"
