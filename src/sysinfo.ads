--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------

package Sysinfo is

   --  Operating system family of the actual execution environment.
   type OS_Kind is
     (Windows,
      Linux,
      MacOS,
      FreeBSD,
      OpenBSD,
      NetBSD,
      DragonFly,
      Other_OS,
      Unknown_OS);

   --  CPU architecture. Distinguishes process architecture from native
   --  machine architecture (see S002 in docs/specifications.md).
   type Architecture_Kind is
     (X86,
      X86_64,
      ARM,
      AArch64,
      RISCV64,
      Other_Architecture,
      Unknown_Architecture);

   --  Returns the OS family name exposed by the actual execution environment.
   --  Under WSL, returns "Linux". Never returns a build-time value.
   --  Returns "Unknown" when the query fails.
   function Operating_System return String;

   --  Returns the architecture name of the running executable, derived from
   --  the target triplet of the compiler that built the library.
   function Process_Architecture return String;

   --  Returns the native machine architecture name exposed by the OS.
   --  Under Rosetta or WOW64, may differ from Process_Architecture.
   --  Returns "Unknown" when not exposed or when the query fails.
   function Native_Architecture return String;

   --  Returns the kernel release name of the actual execution environment
   --  (uname -r on POSIX). Returns "Unknown" when not exposed or when the
   --  query fails.
   function Kernel_Release return String;

   --  Returns the OS product version of the actual execution environment
   --  (VERSION_ID on Linux, macOS product version, Windows product name).
   --  Distinct from Kernel_Release. Returns "Unknown" when not exposed or
   --  when the query fails.
   function OS_Version return String;

   --  Returns the address width of the running process, in bits.
   function Address_Size return Positive;

   --  Returns the library version string (e.g. "0.1.0-dev").
   function Version return String;

end Sysinfo;
