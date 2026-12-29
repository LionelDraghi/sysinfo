#!/bin/sh
#  ------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ------------------------------------------------------------------------
#  Generate the markdown table for "Tested configurations" in
#  docs/platform_support.md from the tracked environment.txt files written by
#  tools/record_env.sh during `make test-run`.
#
#  Usage: tested_configs.sh [RUN_ROOT] [SUPPORT_MATRIX]
#
#  The Support column distinguishes implemented features not tested from
#  failed tests on the run's platform. Unimplemented features are ignored.
#  The support matrix supplies feature names and platform test status; the
#  implemented list comes from each run's metadata. The Coverage column lists
#  the test suites that actually ran, so a partial run (e.g. without the bbt
#  scenarios) is not mistaken for a full one. Results are clickable links.

set -eu

root=${1:-docs/test_runs}
matrix=${2:-docs/platform_support.md}
[ -r "$matrix" ] || {
   echo "Support matrix not found: $matrix" >&2
   exit 1
}

exceptions_for()
{
   awk -v platform="$1" -v implemented="$2" -v matrix="$3" '
      BEGIN {
         FS="|"
         count=split(implemented, items, /; /)
         for (i=1; i<=count; i++) implemented_set[items[i]]=1
      }
      $0 ~ /^\| Feature \|/ {
         found_table=1
         for (i=1; i<=NF; i++) {
            cell=$i
            gsub(/^ +| +$/, "", cell)
            if (cell == platform) col=i
         }
         next
      }
      !found_table { next }
      col && $0 !~ /^\|/ { exit }
      col && $0 ~ /^\|/ {
         feature=$2
         gsub(/^ +| +$/, "", feature)
         if (feature ~ /^-+$/) next
         if (!(feature in implemented_set)) next
         cell=$col
         gsub(/^ +| +$/, "", cell)
         if (cell ~ /N\/A/) {
            next
         } else if (tolower(cell) ~ /fail/) {
            if (failed != "") failed=failed ", "
            failed=failed feature
         } else if (cell !~ /\(tested/) {
            if (not_tested != "") not_tested=not_tested ", "
            not_tested=not_tested feature
         }
         next
      }
      END {
         if (!found_table || !col || implemented == "unknown" || implemented == "") {
            print "Unknown"
         } else {
            result=""
            if (not_tested != "") result="Not tested: " not_tested
            if (failed != "") {
               if (result != "") result=result "; "
               result=result "Failed: " failed
            }
            if (result == "") result="All implemented features"
            print result
         }
      }
   ' "$matrix"
}

printf '| OS (version) | Sysinfo | Architecture | Support | Coverage | Results |\n'
printf '|---|---|---|---|---|---|\n'

for env_file in "$root"/*/*/environment.txt; do
   [ -f "$env_file" ] || continue

   platform=unknown
   os_version=unknown
   sysinfo_version=unknown
   implemented=unknown
   kernel=unknown
   arch=unknown
   profile=unknown
   coverage=unknown
   date=unknown
   results_dir=
   results=
   cr=$(printf '\r')
   while IFS= read -r line; do
      line=${line%"$cr"}
      case $line in
         platform=*) platform=${line#platform=} ;;
         os_version=*) os_version=${line#os_version=} ;;
         sysinfo_version=*) sysinfo_version=${line#sysinfo_version=} ;;
         implemented=*) implemented=${line#implemented=} ;;
         kernel=*) kernel=${line#kernel=} ;;
         arch=*) arch=${line#arch=} ;;
         profile=*) profile=${line#profile=} ;;
         coverage=*) coverage=${line#coverage=} ;;
         date=*) date=${line#date=} ;;
         results_dir=*) results_dir=${line#results_dir=} ;;
         results=*) results=${line#results=} ;;
      esac
   done < "$env_file"

   [ "$profile" = release ] || continue

   case $platform in
      Darwin*) os_name=macOS ;;
      Linux*) os_name=Linux ;;
      Windows) os_name=Windows ;;
      MINGW*|MSYS*|CYGWIN*) os_name=Windows ;;
      *) os_name=$platform ;;
   esac

   if [ "$os_version" = unknown ]; then
      os_label="$os_name (version not recorded)"
   elif [ "$os_name" = Windows ]; then
      # uname -r is not meaningful on Windows; the version comes from PowerShell.
      os_label="Windows $os_version"
   else
      os_label="$os_name $os_version ($platform $kernel)"
   fi

   if [ -z "$results_dir" ]; then
      results_dir=${env_file%/environment.txt}
   fi

   support=$(exceptions_for "$os_name" "$implemented" "$matrix")
   link_dir=$results_dir
   case $link_dir in
      docs/*) link_dir=${link_dir#docs/} ;;
   esac
   case $link_dir in
      */) link=$link_dir ;;
      *) link=$link_dir/ ;;
   esac

   if [ -n "$results" ]; then
      printf '| %s | %s | %s | %s | %s | %s |\n' \
         "$os_label" "$sysinfo_version" "$arch" "$support" "$coverage" "$results"
   else
      printf '| %s | %s | %s | %s | %s | [results](%s) (recorded %s) |\n' \
         "$os_label" "$sysinfo_version" "$arch" "$support" "$coverage" "$link" "$date"
   fi
done
