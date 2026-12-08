#!/bin/sh
# Renders the README images into assets/. Needs Microsoft Edge and ffmpeg.
#   sh assets/src/build.sh            from the repo root
# SITE points at the jonathanjansson.dev checkout (read only); the site card screenshots the live site.
set -e
cd "$(dirname "$0")"
SRC=$(pwd -W 2>/dev/null || pwd)
OUT=..
EDGE="${EDGE:-/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe}"
SITE="${SITE:-C:/Users/Jonis/Documents/Dev/jonathanjansson-dev}"
CORNER=0x0d1117   # GitHub dark page colour, behind the cards' rounded corners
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
ffmpeg -v error -y -i "$SRC/site-full.png" -vf "crop=1200:543:40:846" "$SRC/site-work.png"
rm -f "$SRC/site-full.png"
shot card-site.html 450 400 $SCALE "$SRC/card-site-alpha.png"
ffmpeg -v error -y -f lavfi -i "color=c=$CORNER:s=720x640" -i "$SRC/card-site-alpha.png"   -filter_complex "[0:v][1:v]overlay=0:0" -frames:v 1 "$OUT/card-site.png"
rm -f "$SRC/card-site-alpha.png"

# 3. Jumps card: the duel clip (top half, both clients) over the card's slot, as a GIF
shot card-jumps.html 450 400 $SCALE "$SRC/card-jumps-base.png"
X=27; W=666; H=342   # the slot inside its 1px border: (17,17) 416x214 css px, times SCALE
# GIF has no soft alpha, so the corners are filled with GitHub's dark page colour. (A dark and a light GIF
# picked by #gh-dark-mode-only no longer works: GitHub showed both.) In light theme the card reads as a square tile.
# The duel is duel-ingame.gif: JumpCounter's real duel frame drawn in the game client from simulator data
# (from the Jumps repo, docs/media/replay/). It is wider than the slot, so it sits at the slot's bottom at full
# width, and the strip of wood above its frame is stretched (blurred, darker) to fill the space above.
GH=$(( W * 250 / 644 ))
ffmpeg -v error -y -f lavfi -i "color=c=$CORNER:s=720x640:r=12" -loop 1 -i "$SRC/card-jumps-base.png"   -i "$SRC/duel-ingame.gif" -filter_complex "
  [0:v][1:v]overlay=0:0[bg];
  [2:v]fps=12,split[g1][g2];
  [g1]crop=644:20:0:0,scale=$W:$H-$GH:flags=bicubic,boxblur=4:1,eq=brightness=-0.2[blur];
  [g2]scale=$W:$GH:flags=lanczos[sharp];
  [blur][sharp]vstack[v];
  [bg][v]overlay=$X:$X:shortest=1,split[a][b];
  [a]palettegen=max_colors=160:stats_mode=diff[p];
  [b][p]paletteuse=dither=sierra2_4a:diff_mode=rectangle" "$OUT/card-jumps.gif"
rm -f "$SRC/card-jumps-base.png"
ls -la "$OUT"/*.png "$OUT"/*.gif
