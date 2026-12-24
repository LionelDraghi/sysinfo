#!/bin/sh
#  ------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ------------------------------------------------------------------------
#  Record the execution environment of a test run in
#  RESULTS_DIR/environment.txt, next to the bbt results. The file is local
#  (docs/tests_results is gitignored); tools/tested_configs.sh turns these
#  files into rows for the "Tested configurations" table.
#
#  Usage: record_env.sh RESULTS_DIR PROFILE COVERAGE

set -eu

results_dir=$1
profile=$2
coverage=$3
mkdir -p "$results_dir"

os=$(uname -s)
platform=$os
os_version=unknown
case $os in
   Darwin*)
      os_version=$(sw_vers -productVersion)
      ;;
   Linux*)
      if [ -r /etc/os-release ]; then
         # shellcheck disable=SC1091
         . /etc/os-release
         os_version=${PRETTY_NAME:-unknown}
      fi
      ;;
   MINGW*|MSYS*|CYGWIN*)
      platform=Windows
      if command -v powershell >/dev/null 2>&1; then
         os_version=$(powershell -NoProfile -Command \
            '[System.Environment]::OSVersion.Version.ToString()' \
            2>/dev/null || echo unknown)
      fi
      ;;
esac
# PowerShell emits CRLF; keep environment.txt clean LF-only.
os_version=$(printf '%s' "$os_version" | tr -d '\r')

{
   printf 'platform=%s\n' "$platform"
   printf 'os_version=%s\n' "$os_version"
   printf 'kernel=%s\n' "$(uname -r)"
   printf 'arch=%s\n' "$(uname -m)"
   printf 'profile=%s\n' "$profile"
   printf 'coverage=%s\n' "$coverage"
   printf 'date=%s\n' "$(date -u +%Y-%m-%d)"
} > "$results_dir/environment.txt"
