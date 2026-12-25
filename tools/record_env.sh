#!/bin/sh
#  ------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ------------------------------------------------------------------------
#  Record the execution environment of a test run in RESULTS_DIR/environment.txt
#  and in tracked metadata under docs/test_runs/. Each run is keyed by platform,
#  profile, OS version and architecture. The second copy lets
#  tools/tested_configs.sh accumulate runs from all platforms for `make doc`.
#
#  Usage: record_env.sh RESULTS_DIR PROFILE COVERAGE [RUN_ROOT]

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd)
sysinfo_version=unknown
if [ -r "$repo_root/alire.toml" ]; then
   sysinfo_version=$(awk -F '"' '/^version = / { print $2; exit }' "$repo_root/alire.toml")
   sysinfo_version=${sysinfo_version:-unknown}
fi
results_dir=$1
profile=$2
coverage=$3
run_root=${4:-$repo_root/docs/test_runs}
implemented=unknown
if [ -n "${SYSINFO_EXE:-}" ] && [ -x "$SYSINFO_EXE" ]; then
   if all_output=$("$SYSINFO_EXE" --all 2>/dev/null); then
      implemented=$(printf '%s\n' "$all_output" | awk '
         /^OS:/ { os=1 }
         /^OS version:/ { os_version=1 }
         /^Distribution id:/ { distribution=1 }
         /^Kernel release:/ { kernel=1 }
         /^Process architecture:/ { process=1 }
         /^Native architecture:/ { native=1 }
         /^Address size:/ { address=1 }
         /^sysinfo version:/ { version=1 }
         END {
            sep=""
            if (os) { printf "%sOS family", sep; sep="; " }
            if (os_version) { printf "%sOS version", sep; sep="; " }
            if (distribution) { printf "%sDistribution", sep; sep="; " }
            if (kernel) { printf "%sKernel release", sep; sep="; " }
            if (process && address) { printf "%sProcess architecture and address width", sep; sep="; " }
            if (native) { printf "%sNative architecture", sep; sep="; " }
            if (version) { printf "%sVersion", sep }
         }')
      implemented=${implemented:-unknown}
   fi
fi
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

write_env()
{
   {
      printf 'platform=%s\n' "$platform"
      printf 'os_version=%s\n' "$os_version"
      printf 'sysinfo_version=%s\n' "$sysinfo_version"
      printf 'implemented=%s\n' "$implemented"
      printf 'kernel=%s\n' "$(uname -r)"
      printf 'arch=%s\n' "$(uname -m)"
      printf 'profile=%s\n' "$profile"
      printf 'coverage=%s\n' "$coverage"
      printf 'date=%s\n' "$(date -u +%Y-%m-%d)"
      printf 'results_dir=%s\n' "$results_dir"
   } > "$1/environment.txt"
}

key_os=$(printf '%s' "$os_version" | tr -c 'A-Za-z0-9_.-' '_')
run_dir="$run_root/$platform/${profile}_${key_os}_$(uname -m)"
mkdir -p "$run_dir"
write_env "$results_dir"
write_env "$run_dir"
