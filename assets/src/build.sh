#!/bin/sh
# Renders the README images into assets/. Needs Microsoft Edge and ffmpeg.
#   sh assets/src/build.sh            from the repo root
# SITE points at the jonathanjansson.dev checkout (read only) for the duel clip.
set -e
cd "$(dirname "$0")"
SRC=$(pwd -W 2>/dev/null || pwd)
OUT=..
EDGE="${EDGE:-/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe}"
SITE="${SITE:-C:/Users/Jonis/Documents/Dev/jonathanjansson-dev}"
SCALE=1.6   # cards: 450x400 css px -> 720x640

shot() { # file width height scale out
  "$EDGE" --headless=new --disable-gpu --hide-scrollbars --default-background-color=00000000 --force-device-scale-factor="$4" \
    --window-size="$2,$3" --virtual-time-budget=3000 --screenshot="$(cd "$(dirname "$5")"; pwd -W)/$(basename "$5")" \
    "file:///$SRC/$1" 2>/dev/null
}

# 1. Banner, 2x
shot banner.html 1280 400 2 "$OUT/banner.png"

# 2. Site card: the live "Selected work" section (not the hero: it carries the LIA badge), then the card around it
"$EDGE" --headless=new --disable-gpu --hide-scrollbars --force-prefers-reduced-motion --window-size=1280,2000   --virtual-time-budget=5000 --screenshot="$SRC/site-full.png" https://jonathanjansson.dev/ 2>/dev/null
ffmpeg -v error -y -i "$SRC/site-full.png" -vf "crop=1140:586:70:800" "$SRC/site-work.png"
rm -f "$SRC/site-full.png"
shot card-site.html 450 400 $SCALE "$OUT/card-site.png"

# 3. Jumps card: the duel clip (top half, both clients) over the card's slot, as a GIF
shot card-jumps.html 450 400 $SCALE "$SRC/card-jumps-base.png"
X=27; W=666; H=342   # the slot inside its 1px border: (17,17) 416x214 css px, times SCALE
# GIF has no soft alpha, so the corners are filled with GitHub's page colour: one GIF per theme,
# picked in the README with <picture> and prefers-color-scheme.
for t in dark:0x0d1117 light:0xffffff; do
  ffmpeg -v error -y -f lavfi -i "color=c=${t#*:}:s=720x640:r=12" -loop 1 -i "$SRC/card-jumps-base.png"     -i "$SITE/public/media/jumps-duel.mp4" -filter_complex "
    [0:v][1:v]overlay=0:0[bg];
    [2:v]crop=776:400:0:40,setpts=PTS/1.6,fps=12,scale=$W:$H:flags=lanczos[v];
    [bg][v]overlay=$X:$X:shortest=1,split[a][b];
    [a]palettegen=max_colors=128:stats_mode=diff[p];
    [b][p]paletteuse=dither=sierra2_4a:diff_mode=rectangle" "$OUT/card-jumps-${t%%:*}.gif"
done
rm -f "$SRC/card-jumps-base.png"
ls -la "$OUT"/*.png "$OUT"/*.gif
