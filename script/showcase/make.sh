#!/usr/bin/env bash
# Renders the README media: Documentation/images/playback.gif and the stills.
#
#   script/showcase/make.sh /path/to/amll-background.js [simulator name]
#
# amll-background.js is the ES module bundle of AMLL's BackgroundRender and
# MeshGradientRenderer (@applemusic-like-lyrics/core, AGPL-3.0). It is not
# vendored here; the macOS player ships one under Resources/AMLL.
#
# MELISMA_CAPTURE_TTML=/abs/path.ttml with MELISMA_CAPTURE_START=<seconds>
# renders another lyric file instead of Fixtures/Showcase/sunrise-duet.ttml.
# Only publish lyrics you have the rights to.
#
# Steps: the iOS simulator renders the lyric frames on a transparent canvas;
# a browser renders AMLL's mesh-gradient background frame by frame at the same
# time step; ffmpeg composites the two and encodes the GIF.
set -euo pipefail

AMLL_JS=${1:?usage: make.sh /path/to/amll-background.js [simulator name]}
AMLL_JS=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve(strict=True))' "$AMLL_JS")
DEVICE=${2:-$(xcrun simctl list devices available | grep -m1 -oE 'iPhone [^(]+' | sed 's/ *$//')}
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
WORK=${MELISMA_SHOWCASE_WORK:-$(mktemp -d)}
mkdir -p "$WORK"
WORK=$(cd "$WORK" && pwd)
BG=$(mktemp -d "$WORK/bg.XXXXXXXX")
cd "$ROOT"
FPS=${MELISMA_CAPTURE_FPS:-20}
SECONDS_LONG=${MELISMA_CAPTURE_SECONDS:-18}
SCALE=${MELISMA_CAPTURE_SCALE:-1.25}
PORT=${MELISMA_SHOWCASE_PORT:-8791}
FRAMES=$(python3 -c "print(int($SECONDS_LONG * $FPS))")
OUT="$ROOT/Documentation/images"

echo "==> Lyric frames on $DEVICE"
TEST_RUNNER_MELISMA_CAPTURE_DIR="$WORK" \
TEST_RUNNER_MELISMA_CAPTURE_FPS="$FPS" \
TEST_RUNNER_MELISMA_CAPTURE_SECONDS="$SECONDS_LONG" \
TEST_RUNNER_MELISMA_CAPTURE_SCALE="$SCALE" \
TEST_RUNNER_MELISMA_CAPTURE_TTML="${MELISMA_CAPTURE_TTML:-}" \
TEST_RUNNER_MELISMA_CAPTURE_START="${MELISMA_CAPTURE_START:-}" \
TEST_RUNNER_MELISMA_CAPTURE_STILLS="${MELISMA_CAPTURE_STILLS:-}" \
  xcodebuild test -scheme MelismaKit-Package -destination "platform=iOS Simulator,name=$DEVICE" \
  -only-testing:MelismaKitTests/ShowcaseCaptureTests -quiet

echo "==> AMLL background frames"
python3 -I "$ROOT/script/showcase/server.py" "$AMLL_JS" "$BG" "$PORT" &
SERVER=$!
trap 'kill $SERVER 2>/dev/null || true' EXIT
sleep 1
open "http://localhost:$PORT/capture.html?width=393&height=680&scale=$SCALE&fps=$FPS&frames=$FRAMES"
until [[ -e "$BG/DONE" || -e "$BG/FAILED" ]]; do
  kill -0 "$SERVER" 2>/dev/null || exit 1
  sleep 1
done
[[ -e "$BG/FAILED" ]] && { cat "$BG/FAILED"; exit 1; }

echo "==> Composite and encode"
mkdir -p "$OUT"
# Ordered (Bayer) dithering keeps the gradient free of banding and, unlike
# error diffusion, does not change from frame to frame, which keeps the GIF
# small enough for a README (about 9 MB for 18 seconds).
ffmpeg -loglevel error -y -framerate "$FPS" -i "$BG/bg-%04d.png" -framerate "$FPS" -i "$WORK/frames/frame-%04d.png" \
  -filter_complex "[0:v][1:v]overlay=format=auto,fps=15,scale=340:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=256:stats_mode=full[p];[b][p]paletteuse=dither=bayer:bayer_scale=3" \
  "$OUT/playback.gif"

# Stills: the lyric surface at 2x over the first background frame.
for still in hero word-highlight ruby glow background-vocals interlude-dots; do
  [[ -e "$WORK/$still.png" ]] || continue
  ffmpeg -loglevel error -y -i "$BG/bg-0000.png" -i "$WORK/$still.png" \
    -filter_complex "[0:v][1:v]scale2ref=w=iw:h=ih[bg][fg];[bg][fg]overlay=format=auto" -frames:v 1 "$OUT/$still.png"
done
ls -lh "$OUT"
