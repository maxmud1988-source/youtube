#!/usr/bin/env bash
# Монтаж видео 1: 5 сцен по 16:9 с подписями, озвучка content/audio/video-01-voiceover.mp3
# Тайминги сцен взяты из ответа озвучки (начала реплик). Без музыки.
set -euo pipefail
cd "$(dirname "$0")/.."
AUDIO=content/audio/video-01-voiceover.mp3
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
OUT=out/video-01.mp4
mkdir -p out
TOTAL=178.4
# name|start|end|color|title|subtitle
SCENES=(
"s1|0|31.8|0x2b1d4a|Маленькая принцесса|Однажды в маленьком королевстве жила принцесса Лиза"
"s2|31.8|63.8|0x1d4a3a|Волшебная дверца|Дверца в живой изгороди открылась сама"
"s3|63.8|102.5|0x4a3a1d|Ёжик Тим|Тим потерял фонарик и не может найти дорогу домой"
"s4|102.5|133.5|0x1d3a4a|Ручеёк и темнота|Вдвоём не страшно: мостик и светящиеся грибы"
"s5|133.5|178.4|0x4a1d3a|Фонарик нашёлся|Самое красивое волшебство — помогать друг другу"
)
parts=()
i=0
for s in "${SCENES[@]}"; do
  IFS='|' read -r name start end color title sub <<< "$s"
  dur=$(python3 -c "print(round($end-$start,2))")
  seg="out/${name}.mp4"
  ffmpeg -y -loglevel error -f lavfi -i "color=c=${color}:s=1280x720:d=${dur}:r=30" \
    -vf "drawtext=fontfile=${FONT}:text='${title}':fontsize=64:fontcolor=white:x=(w-text_w)/2:y=h*0.36,drawtext=fontfile=${FONT}:text='${sub}':fontsize=34:fontcolor=white@0.9:x=(w-text_w)/2:y=h*0.58" \
    -c:v libx264 -crf 18 -pix_fmt yuv420p "$seg"
  parts+=("$seg")
  i=$((i+1))
done
printf "file '%s'\n" "${parts[@]/#/$PWD/}" > out/list.txt
ffmpeg -y -loglevel error -f concat -safe 0 -i out/list.txt -c copy out/visual.mp4
ffmpeg -y -loglevel error -i out/visual.mp4 -i "$AUDIO" \
  -map 0:v -map 1:a -af "loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000" \
  -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart "$OUT"
echo "готово: $OUT"
