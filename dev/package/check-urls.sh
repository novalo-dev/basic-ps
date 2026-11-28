#!/bin/sh
# Checks that every file a stylesheet of a built module folder asks for with
# url() is in that folder. The PrestaShop 9 zip once left out the icon font
# the menu draws with: the stylesheet loaded, the font answered 404, and each
# icon was written out as its name.
#
# Usage: dev/package/check-urls.sh MODULE_DIR
set -eu
DIR="$1"
MISSING=0
for CSS in $(find "$DIR/views" -name '*.css'); do
  # One url() per line; data: and absolute addresses are not files of the folder.
  for URL in $(grep -oE 'url\([^)]*\)' "$CSS" | sed -e 's/^url(//' -e 's/)$//' -e "s/[\"']//g" -e 's/[?#].*$//' | grep -vE '^(data:|https?:|//|/)' || true); do
    if [ ! -f "$(dirname "$CSS")/$URL" ]; then
      echo "${CSS#"$DIR"/} asks for $URL, which is not in the folder" >&2
      MISSING=1
    fi
  done
done
exit $MISSING
