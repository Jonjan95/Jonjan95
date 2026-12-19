#!/bin/sh
# Renders the README images into assets/. Needs Microsoft Edge and ffmpeg.
#   sh assets/src/build.sh [banner] [site] [jumps]    from the repo root; no arguments builds all three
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

ARGS="$*"
has() { [ -z "$ARGS" ] && return 0; case " $ARGS " in *" $1 "*) return 0;; esac; return 1; }

# 1. Banner, 2x
if has banner; then
shot banner.html 1280 400 2 "$OUT/banner.png"
fi

# 2. Requires Node and Playwright installed in the portfolio checkout.
# Site card: the daylight view of Kopparberg, framed in a small browser window.
#    1440x652 is the slot's shape, so the whole hero fits without cropping.
if has site; then
"$EDGE" --headless=new --disable-gpu --hide-scrollbars --force-prefers-reduced-motion   --blink-settings=preferredColorScheme=0 --window-size=1440,652 --virtual-time-budget=8000   --screenshot="$SRC/site-hero.png" "https://jonathanjansson.dev/?previewTheme=light" 2>/dev/null
shot card-site.html 450 400 $SCALE "$SRC/card-site-alpha.png"
ffmpeg -v error -y -f lavfi -i "color=c=$CORNER:s=720x640" -i "$SRC/card-site-alpha.png"   -filter_complex "[0:v][1:v]overlay=0:0" -frames:v 1 "$OUT/card-site.png"
rm -f "$SRC/card-site-alpha.png"
SITE="$SITE" node "$SRC/scroll.cjs"
fi

# 3. Jumps card, as a GIF. The duel is duel-real.gif from the Jumps repo (docs/media/replay/): a simulated duel,
# with JumpCounter's real windows recorded in the game client. Its top half (both clients and the message arc)
# fills the card's slot, and label.html marks it as simulated. GIF has no soft alpha, so the corners are filled
# with GitHub's dark page colour; in light theme the card reads as a square tile. (A dark and a light GIF picked by
# #gh-dark-mode-only doesn't work: GitHub showed both.)
if has jumps; then
shot card-jumps.html 450 400 $SCALE "$SRC/card-jumps-base.png"
shot label.html 300 40 $SCALE "$SRC/label-full.png"
LW=$(( 300 * 16 / 10 )); LH=$(( 40 * 16 / 10 ))   # the pill sits in the bottom-right of this transparent strip
X=27; W=666; H=342   # the slot inside its 1px border: (17,17) 416x214 css px, times SCALE
ffmpeg -v error -y -f lavfi -i "color=c=$CORNER:s=720x640:r=8" -loop 1 -i "$SRC/card-jumps-base.png"   -i "$SRC/duel-real.gif" -loop 1 -i "$SRC/label-full.png" -filter_complex "
  [0:v][1:v]overlay=0:0[bg];
  [2:v]crop=775:400:0:40,scale=$W:$H:flags=lanczos[v];
  [bg][v]overlay=$X:$X:shortest=1[c];
  [c][3:v]overlay=$X+$W-$LW-10:$X+$H-$LH-8:shortest=1,split[a][b];
  [a]palettegen=max_colors=128:stats_mode=diff[p];
  [b][p]paletteuse=dither=sierra2_4a:diff_mode=rectangle" "$OUT/card-jumps.gif"
rm -f "$SRC/card-jumps-base.png" "$SRC/label-full.png"
fi
ls -la "$OUT"/*.png "$OUT"/*.gif
