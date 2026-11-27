#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# Rename the example board: vendor/acme + acme-kit -> vendor/<customer> +
# <board>. Run once in a fresh copy of this template.
#
# usage: ./rename-board.sh <customer> <board>
#   e.g. ./rename-board.sh foo foo-evb
#        ./rename-board.sh foo acme-kit   (rename the customer only)
#
# The board name becomes part of C identifiers (foo_evb_fw_header.c,
# FOO_EVB_*), so it must start with a lowercase letter.

set -eu

if [ "$#" -ne 2 ]; then
  echo "usage: $0 <customer> <board>" >&2
  exit 2
fi

customer=$1
board=$2
case "$customer" in
  "" | -* | *[!a-z0-9-]*)
    echo "$0: customer '$customer': use lowercase letters, digits and '-'" >&2
    exit 2
    ;;
esac
case "$board" in
  [a-z]*) ;;
  *)
    echo "$0: board '$board': must start with a lowercase letter" >&2
    exit 2
    ;;
esac
case "$board" in
  *[!a-z0-9-]*)
    echo "$0: board '$board': use lowercase letters, digits and '-'" >&2
    exit 2
    ;;
esac

cd "$(dirname "$0")"
src=boards/bl616cl/acme-kit
dst=boards/bl616cl/$board
# A customer-only rename keeps the acme-kit directory, so check the
# defconfig, not the directory, to refuse a second run.
if ! grep -qx 'CONFIG_ARCH_BOARD_CUSTOM_DIR="../vendor/acme/boards/bl616cl/acme-kit"' \
  "$src/configs/nsh/defconfig" 2>/dev/null; then
  echo "$0: not the original template (already renamed?); restore it with git first" >&2
  exit 1
fi

lower=$(echo "$board" | tr '-' '_')                   # acme_kit
upper=$(echo "$board" | tr 'a-z-' 'A-Z_')             # ACME_KIT
customer_upper=$(echo "$customer" | tr 'a-z-' 'A-Z_') # ACME

if [ "$board" != acme-kit ]; then
  mv "$src" "$dst"
  for f in "$dst"/src/acme_kit_*; do
    mv "$f" "$dst/src/${lower}_${f##*/acme_kit_}"
  done
fi

grep -rlI . "$dst" | while read -r f; do
  sed -i \
    -e "s/acme-kit/$board/g" \
    -e "s/acme_kit/$lower/g" \
    -e "s/ACME_KIT/$upper/g" \
    -e "s#vendor/acme\([/\"]\)#vendor/$customer\1#g" \
    -e "s/VENDOR_ACME_/VENDOR_${customer_upper}_/g" \
    "$f"
done

echo "renamed to vendor/$customer/$dst"
echo "next: check 'git status', then build with ./vela build $board/nsh"
