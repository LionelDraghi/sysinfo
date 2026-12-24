#!/bin/sh
#  ------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ------------------------------------------------------------------------
#  Generate markdown rows for the "Tested configurations" table of
#  docs/platform_support.md from the environment.txt files written by
#  tools/record_env.sh during `make test-run`.
#
#  Usage: tested_configs.sh [RESULTS_ROOT]   (default: docs/tests_results)
#
#  The output is printed on stdout; merge the rows into the table manually,
#  keeping one row per OS version actually tested.

set -eu

root=${1:-docs/tests_results}

printf '| OS (version) | Architecture | Profile | Coverage | Results |\n'
printf '|---|---|---|---|---|\n'

for env_file in "$root"/*/*/environment.txt; do
   [ -f "$env_file" ] || continue

   platform=unknown
   os_version=unknown
   kernel=unknown
   arch=unknown
   profile=unknown
   coverage=unknown
   date=unknown
   cr=$(printf '\r')
   while IFS= read -r line; do
      line=${line%"$cr"}
      case $line in
         platform=*) platform=${line#platform=} ;;
         os_version=*) os_version=${line#os_version=} ;;
         kernel=*) kernel=${line#kernel=} ;;
         arch=*) arch=${line#arch=} ;;
         profile=*) profile=${line#profile=} ;;
         coverage=*) coverage=${line#coverage=} ;;
         date=*) date=${line#date=} ;;
      esac
   done < "$env_file"

   case $platform in
      Darwin*) os_name=macOS ;;
      Linux*) os_name=Linux ;;
      Windows) os_name=Windows ;;
      MINGW*|MSYS*|CYGWIN*) os_name=Windows ;;
      *) os_name=$platform ;;
   esac

   if [ "$os_version" = unknown ]; then
      os_label=$os_name
   elif [ "$os_name" = Windows ]; then
      # uname -r is not meaningful on Windows; the version comes from PowerShell.
      os_label="Windows $os_version"
   else
      os_label="$os_name $os_version ($platform $kernel)"
   fi

   results_dir=${env_file%/environment.txt}

   printf '| %s | %s | %s | %s | `%s/` (recorded %s) |\n' \
      "$os_label" "$arch" "$profile" "$coverage" "$results_dir" "$date"
done
