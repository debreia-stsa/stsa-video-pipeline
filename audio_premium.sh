#!/bin/bash
# Uso: audio_premium.sh ENTRADA(.mp3/.wav/.ogg/.m4a/.mp4) SAIDA.wav  [PERFIL: palestrante|neutro]
# SO trata a gravacao REAL dele (limpeza, equalizacao, compressao, volume). Nao sintetiza nem clona voz.
IN=$1; OUT=$2; P=${3:-palestrante}
case $P in
 palestrante) EQ="equalizer=f=110:t=h:w=100:g=2,equalizer=f=300:t=q:w=1.2:g=-1.5,equalizer=f=3200:t=q:w=1.5:g=2.5,equalizer=f=9000:t=h:w=2000:g=1.5";;
 *) EQ="equalizer=f=3200:t=q:w=1.5:g=1";;
esac
ffmpeg -y -v error -i "$IN" -vn -af "highpass=f=75,afftdn=nr=12:nf=-30,adeclick,$EQ,deesser=i=0.35:m=0.5:f=0.5,acompressor=threshold=0.1:ratio=3:attack=15:release=220:makeup=2,loudnorm=I=-16:TP=-1.5:LRA=9" -ar 48000 -ac 1 "$OUT"
for f in "$IN" "$OUT"; do echo "$f"; ffmpeg -v info -i "$f" -af ebur128=peak=true -f null - 2>&1 | grep -E "^\s+(I|LRA|Peak):" | tail -3 | tr '\n' ' '; echo; done
