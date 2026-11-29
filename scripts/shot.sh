#!/bin/zsh
# Screenshot of the phone, resized so it is cheap to read.
# Usage: shot.sh <out-dir>   -> writes <out-dir>/s1.png and prints the tap scale factor.
D=${1:?out dir}
adb exec-out screencap -p > "$D/s.png" || exit 1
sips -Z 1170 "$D/s.png" --out "$D/s1.png" >/dev/null
W=$(adb shell wm size | grep -o '[0-9]*x' | tr -d x)
IW=$(sips -g pixelWidth "$D/s1.png" | awk '/pixelWidth/{print $2}')
echo "image=$D/s1.png  tap = image_xy * $(python3 -c "print(round($W/$IW,3))")"
