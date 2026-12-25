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

os_release_value()
{
   # Print the value of the given os-release key, or nothing if absent.
   if [ -f /etc/os-release ]; then
      sed -n "s/^$1=//p" /etc/os-release | head -n 1 | tr -d '"'
   elif [ -f /usr/lib/os-release ]; then
      sed -n "s/^$1=//p" /usr/lib/os-release | head -n 1 | tr -d '"'
   fi
}

check_os_release_value()
{
   # $1 = os-release key, $2 = actual value, $3 = label
   expected=$(os_release_value "$1")
   if [ -n "$expected" ]; then
      [ "$2" = "$expected" ] || \
         fail "$3 is '$2', expected '$expected'"
   else
      [ "$2" = "Unknown" ] || fail "$3 is '$2', expected 'Unknown'"
   fi
}

actual_os=$("$SYSINFO_EXE" --operating_system)
actual_kernel=$("$SYSINFO_EXE" --kernel_release)
actual_os_version=$("$SYSINFO_EXE" --os_version)
actual_distribution_id=$("$SYSINFO_EXE" --distribution_id)
actual_distribution_name=$("$SYSINFO_EXE" --distribution_name)
actual_distribution_pretty_name=$("$SYSINFO_EXE" --distribution_pretty_name)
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
      check_os_release_value VERSION_ID "$actual_os_version" "OS version"
      check_os_release_value ID "$actual_distribution_id" "Distribution ID"
      check_os_release_value NAME "$actual_distribution_name" \
         "Distribution name"
      check_os_release_value PRETTY_NAME "$actual_distribution_pretty_name" \
         "Distribution pretty name"
      [ "$actual_native" = "$(uname -m)" ] || \
         fail "native architecture is '$actual_native', expected '$(uname -m)'"
      ;;
   Darwin*)
      [ "$actual_os" = Darwin ] || fail "OS is '$actual_os', expected Darwin"
      [ "$actual_kernel" = "$(uname -r)" ] || \
         fail "kernel release is '$actual_kernel', expected '$(uname -r)'"
      [ "$actual_os_version" = "$(sw_vers -productVersion)" ] || \
         fail "OS version is '$actual_os_version', expected '$(sw_vers -productVersion)'"
      [ "$actual_distribution_id" = "Unknown" ] || \
         fail "Distribution ID is '$actual_distribution_id', expected 'Unknown'"
      [ "$actual_distribution_name" = "Unknown" ] || \
         fail "Distribution name is '$actual_distribution_name', expected 'Unknown'"
      [ "$actual_distribution_pretty_name" = "Unknown" ] || \
         fail "Distribution pretty name is '$actual_distribution_pretty_name', expected 'Unknown'"
      if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then
         expected_native=arm64
      else
         expected_native=$(sysctl -n hw.machine)
      fi
      [ "$actual_native" = "$expected_native" ] || \
         fail "native architecture is '$actual_native', expected '$expected_native'"
      ;;
   MINGW*|MSYS*|CYGWIN*)
      # The Windows check uses the registry to avoid language differences
      # between edition names, such as "Home" and "Famille".
      powershell -NoProfile -ExecutionPolicy Bypass -File "$script_dir/check_native_windows.ps1"
      ;;
   *)
      echo "Native oracle skipped for $kernel"
      exit 0
      ;;
esac

echo "Native oracle checks passed"
