#!/bin/bash
# Play Store rasmlarini qayta yasash: ./render.sh
cd "$(dirname "$0")"; C="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
r(){ "$C" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files --virtual-time-budget=4000 --window-size=$2 --screenshot="$PWD/../$3" "file://$PWD/index.html#$1" 2>/dev/null; }
r s1 1080,1920 1_bosh_sahifa.png; r s2 1080,1920 2_teri_testi.png; r s3 1080,1920 3_mahsulot.png; r s4 1080,1920 4_tillar.png; r fg 1024,500 feature_graphic_1024x500.png
