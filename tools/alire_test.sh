#!/bin/sh
#  ----------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ----------------------------------------------------------------------------

set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

exe_suffix=
case $(uname -s) in
  MINGW*|MSYS*|CYGWIN*) exe_suffix=.exe ;;
esac

alr --non-interactive build --validation
alr -C tests --non-interactive build --validation --profiles=sysinfo=validation
alr -C tests --non-interactive run --skip-build "backend_tests$exe_suffix"
sh tools/test_detect_target.sh
alr -C tests --non-interactive run --skip-build "sysinfo$exe_suffix" --args="--version"
