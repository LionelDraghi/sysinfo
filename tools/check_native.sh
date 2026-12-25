#!/bin/sh
#  ------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ------------------------------------------------------------------------

set -eu

: "${SYSINFO_EXE:?Set SYSINFO_EXE to the diagnostic executable}"
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

fail()
{
   echo "Native oracle mismatch: $*" >&2
   exit 1
}

arch_from_triplet()
{
   case $1 in
      x86_64*|amd64*) printf '%s\n' x86_64 ;;
      i386*|i486*|i586*|i686*|x86*) printf '%s\n' x86 ;;
      aarch64*|arm64*) printf '%s\n' aarch64 ;;
      arm*) printf '%s\n' arm ;;
      riscv64*) printf '%s\n' riscv64 ;;
      "") printf '%s\n' Unknown ;;
      *) printf '%s\n' other ;;
   esac
}

actual_os=$("$SYSINFO_EXE" --operating_system)
actual_kernel=$("$SYSINFO_EXE" --kernel_release)
actual_os_version=$("$SYSINFO_EXE" --os_version)
actual_native=$("$SYSINFO_EXE" --native_architecture)
actual_process=$("$SYSINFO_EXE" --process_architecture)
actual_address=$("$SYSINFO_EXE" --address_size)
actual_address=$(printf '%s' "$actual_address" | tr -d '[:space:]')

case $actual_address in
   32|64) ;;
   *) fail "address size is '$actual_address'" ;;
esac

expected_process=$(arch_from_triplet "$(${CC:-gcc} -dumpmachine)")
[ "$actual_process" = "$expected_process" ] || \
   fail "process architecture is '$actual_process', expected '$expected_process'"

kernel=$(uname -s)
case $kernel in
   Linux*|FreeBSD*|OpenBSD*|NetBSD*|DragonFly*|SunOS*|AIX*)
      [ "$actual_os" = "$kernel" ] || \
         fail "OS is '$actual_os', expected '$kernel'"
      [ "$actual_kernel" = "$(uname -r)" ] || \
         fail "kernel release is '$actual_kernel', expected '$(uname -r)'"
      expected_os_version=
      if [ -f /etc/os-release ]; then
         expected_os_version=$(sed -n 's/^VERSION_ID=//p' /etc/os-release \
            | head -n 1 | tr -d '"')
      elif [ -f /usr/lib/os-release ]; then
         expected_os_version=$(sed -n 's/^VERSION_ID=//p' /usr/lib/os-release \
            | head -n 1 | tr -d '"')
      fi
      if [ -n "$expected_os_version" ]; then
         [ "$actual_os_version" = "$expected_os_version" ] || \
            fail "OS version is '$actual_os_version', expected '$expected_os_version'"
      else
         [ "$actual_os_version" = "Unknown" ] || \
            fail "OS version is '$actual_os_version', expected 'Unknown'"
      fi
      [ "$actual_native" = "$(uname -m)" ] || \
         fail "native architecture is '$actual_native', expected '$(uname -m)'"
      ;;
   Darwin*)
      [ "$actual_os" = Darwin ] || fail "OS is '$actual_os', expected Darwin"
      [ "$actual_kernel" = "$(uname -r)" ] || \
         fail "kernel release is '$actual_kernel', expected '$(uname -r)'"
      [ "$actual_os_version" = "$(sw_vers -productVersion)" ] || \
         fail "OS version is '$actual_os_version', expected '$(sw_vers -productVersion)'"
      if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then
         expected_native=arm64
      else
         expected_native=$(sysctl -n hw.machine)
      fi
      [ "$actual_native" = "$expected_native" ] || \
         fail "native architecture is '$actual_native', expected '$expected_native'"
      ;;
   MINGW*|MSYS*|CYGWIN*)
      powershell -NoProfile -File "$script_dir/check_native_windows.ps1"
      ;;
   *)
      echo "Native oracle skipped for $kernel"
      exit 0
      ;;
esac

echo "Native oracle checks passed"
