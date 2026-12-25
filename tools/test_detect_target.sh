#!/bin/sh
#  ------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ------------------------------------------------------------------------

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/sysinfo-target-tests.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

fake_compiler=$work/fake-compiler
cat > "$fake_compiler" <<'EOF'
#!/bin/sh
printf '%s\n' "$FAKE_TRIPLET"
EOF
chmod +x "$fake_compiler"

assert_contains()
{
   if ! grep -F "$2" "$1" >/dev/null; then
      echo "Missing expected text: $2" >&2
      exit 1
   fi
}

check_case()
{
   case_triplet=$1
   expected_arch=$2
   expected_os=$3

   (
      cd "$work"
      FAKE_TRIPLET=$case_triplet
      CC=$fake_compiler
      export FAKE_TRIPLET CC
      sh "$script_dir/detect_target.sh"
   )

   generated_ada=$work/src/Alire_config/sysinfo_target.ads
   generated_gpr=$work/src/Alire_config/sysinfo_target_config.gpr
   assert_contains "$generated_ada" \
      "Process_Architecture : constant String := \"$expected_arch\";"
   assert_contains "$generated_ada" \
      "Target_Triplet : constant String := \"$case_triplet\";"
   assert_contains "$generated_gpr" \
      "Target_OS : OS_Kind := \"$expected_os\";"
}

check_case x86_64-unknown-linux-gnu x86_64 linux
check_case i686-pc-linux-gnu x86 linux
check_case aarch64-apple-darwin aarch64 macos
check_case armv7-unknown-linux-gnueabihf arm linux
check_case riscv64-unknown-linux-gnu riscv64 linux
check_case mips-unknown-linux-gnu other linux
check_case amd64-pc-mingw64 x86_64 windows
check_case x86_64-unknown-freebsd13.2 x86_64 freebsd
check_case aarch64-unknown-openbsd7.3 aarch64 openbsd
check_case sparc-sun-solaris2.11 other solaris
check_case x86_64-pc-solaris2.11 x86_64 solaris
check_case powerpc-ibm-aix7.2.0.0 other aix
check_case x86_64-ibm-aix7.1 x86_64 aix
check_case "" Unknown unknown

echo "Target mapping tests passed"
