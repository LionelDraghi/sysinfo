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

   --  Returns the OS family of the actual execution environment.
   --  Under WSL, returns Linux. Never returns a build-time value.
   function Operating_System return OS_Kind;

   --  Returns the ABI architecture of the running executable.
   function Process_Architecture return Architecture_Kind;

   --  Returns the native machine architecture, when the OS exposes it.
   --  Under Rosetta or WOW64, may differ from Process_Architecture.
   --  Returns Unknown_Architecture when not exposed by the OS.
   function Native_Architecture return Architecture_Kind;

   --  Returns the address width of the running process, in bits.
   function Address_Size return Positive;

   --  Returns the library version string (e.g. "0.1.0-dev").
   function Version return String;

end Sysinfo;
