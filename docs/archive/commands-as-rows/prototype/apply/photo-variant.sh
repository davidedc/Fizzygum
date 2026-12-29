#!/bin/sh
# photo-variant.sh <label> [nobuild] : BUILD the proving tree as it stands (dev) and photograph a text's own menu
# on it, for the owner's review page: a paragraph's menu and a text box's, each with the Fonts menu its font row
# opens. Writes review/menu-paragraph-<label>.png and review/menu-text-<label>.png.
V="$(cd "$(dirname "$0")/.." && pwd)"; W="$V/Fizzygum-all"; F="$W/Fizzygum"; L="$1"
if [ "$2" != nobuild ]; then
  FG_TEST_RAILS=1 FG_TMP="$V/fgtmp" "$F/fg" build > "$V/logs/photo-$L-build.log" 2>&1 || { echo "build FAILED for $L"; exit 1; }
fi
for subject in paragraph text; do
  ( cd / && node "$V/prototype/picture-text-menu.js" --build="$W/Fizzygum-builds/latest" --out="$V/review/menu-$subject-$L.png" --subject=$subject ) || { echo "picture FAILED: $subject $L"; exit 1; }
done
ls -la "$V/review" | awk '{print $5, $9}' | grep "$L"
echo "PHOTOS $L DONE"
