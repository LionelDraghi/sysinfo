--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------

package Sysinfo is

   --  String results are capped at 255 characters: a longer native value
   --  is returned with an explicit error message prefix followed by the
   --  beginning of the native value.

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

   --  Distribution identification of the actual execution environment, as
   --  defined by the freedesktop.org os-release specification:
   --  https://www.freedesktop.org/software/systemd/man/latest/os-release.html
   --  On Linux, Distribution_Id, Distribution_Name and
   --  Distribution_Pretty_Name return the verbatim os-release ID, NAME and
   --  PRETTY_NAME values respectively. They return "Unknown" when the
   --  information is not exposed or the query fails.
   --
   --  For example, with this /etc/os-release content:
   --
   --     ID=ubuntu
   --     NAME="Ubuntu"
   --     PRETTY_NAME="Ubuntu 22.04.3 LTS"
   --     VERSION_ID="22.04"
   --     ID_LIKE=debian
   --
   --  Distribution_Id returns "ubuntu", Distribution_Name returns "Ubuntu"
   --  and Distribution_Pretty_Name returns "Ubuntu 22.04.3 LTS".
   function Distribution_Id return String;
   function Distribution_Name return String;
   function Distribution_Pretty_Name return String;

   --  Returns the address width of the running process, in bits.
   function Address_Size return Positive;

   --  Returns the library version string (e.g. "0.1.0-dev").
   function Version return String;

end Sysinfo;
