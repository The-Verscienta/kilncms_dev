#!/bin/sh
# Runs inside the built image, as the user the app runs as: makes a short MP4,
# then does the three things Kiln does with ffmpeg.
set -eu
[ "$(id -un)" = nobody ]
d=$(mktemp -d)
ffmpeg -nostdin -v error -f lavfi -i testsrc=duration=2:size=320x240:rate=10 \
  -f lavfi -i sine=duration=2 -c:v libx264 -pix_fmt yuv420p -c:a aac \
  -metadata title=private "$d/in.mp4"

# Duration
case "$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$d/in.mp4")" in
  2.*) ;;
  *) echo "ffprobe read the wrong duration" >&2; exit 1 ;;
esac

# Poster
ffmpeg -nostdin -v error -ss 1 -i "$d/in.mp4" -frames:v 1 -f image2 "$d/poster.jpg"
[ -s "$d/poster.jpg" ]

# Metadata strip
ffmpeg -nostdin -v error -i "$d/in.mp4" -map_metadata -1 -map_chapters -1 -c copy \
  -movflags +faststart "$d/out.mp4"
[ "$(ffprobe -v error -show_entries format_tags=title -of csv=p=0 "$d/in.mp4")" = private ]
[ -z "$(ffprobe -v error -show_entries format_tags=title -of csv=p=0 "$d/out.mp4")" ]
echo "ffmpeg and ffprobe work"
