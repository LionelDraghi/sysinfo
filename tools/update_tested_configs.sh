#!/bin/sh
#  ------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ------------------------------------------------------------------------
#  Refresh the "Tested configurations" block of docs/platform_support.md from
#  the tracked run metadata. The rest of the document is preserved.
#
#  Usage: update_tested_configs.sh DOC_FILE [RUN_ROOT]

set -eu

if [ "$#" -lt 1 ]; then
   echo "Usage: update_tested_configs.sh DOC_FILE [RUN_ROOT]" >&2
   exit 2
fi

doc=$1
root=${2:-docs/test_runs}
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
table=$(mktemp)
tmp_doc=$(mktemp)
trap 'rm -f "$table" "$tmp_doc"' EXIT HUP INT TERM

sh "$script_dir/tested_configs.sh" "$root" "$doc" > "$table"

if ! awk -v table="$table" '
   /<!-- TESTED-CONFIGS:START -->/ {
      print
      while ((getline line < table) > 0)
         print line
      close(table)
      in_block=1
      found_start=1
      next
   }
   /<!-- TESTED-CONFIGS:END -->/ {
      if (!in_block) {
         print "TESTED-CONFIGS:END without START" > "/dev/stderr"
         exit 1
      }
      in_block=0
      found_end=1
      print
      next
   }
   in_block { next }
   { print }
   END {
      if (!found_start || !found_end || in_block) {
         print "Missing or unterminated TESTED-CONFIGS markers" > "/dev/stderr"
         exit 1
      }
   }
' "$doc" > "$tmp_doc"; then
   exit 1
fi

cr=$(printf '\r')
first_line=
IFS= read -r first_line < "$doc" || true
case $first_line in
   *"$cr")
      sed -i 's/\r$//' "$tmp_doc"
      sed -i 's/$/\r/' "$tmp_doc"
      ;;
esac
cat "$tmp_doc" > "$doc"
