#!/bin/zsh
# Text of every visible element with its tap centre. Stale on lock screen and camera: use shot.sh there.
# Usage: ui.sh [filter-text]
adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
adb shell cat /sdcard/ui.xml | python3 -c '
import sys,re
f=(sys.argv[1] if len(sys.argv)>1 else "").lower()
for n in re.findall(r"<node [^>]*>",sys.stdin.read()):
  g=lambda k: (re.search(k+r"=\"([^\"]*)\"",n) or [None,""])[1]
  t,d=g(" text"),g("content-desc")
  if not (t or d) or f not in (t+d).lower(): continue
  x1,y1,x2,y2=map(int,re.findall(r"\d+",g("bounds")))
  c,k=g("clickable"),g(" checked")
  print(f"{t!r} {d!r} click={c} checked={k} tap=({(x1+x2)//2},{(y1+y2)//2})")
' "$1"
