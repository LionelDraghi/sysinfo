--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------

with System;
with Sysinfo_Config;

package body Sysinfo is

   function Operating_System return OS_Kind is
   begin
      --  TODO: implement platform-specific detection (Phase B).
      return Unknown_OS;
   end Operating_System;

   function Process_Architecture return Architecture_Kind is
   begin
      --  TODO: implement platform-specific detection (Phase B).
      return Unknown_Architecture;
   end Process_Architecture;

   function Native_Architecture return Architecture_Kind is
   begin
      --  TODO: implement platform-specific detection (Phase B).
      return Unknown_Architecture;
   end Native_Architecture;

   function Address_Size return Positive is
   begin
      --  Size of the system address type, in bits (32 or 64 typically).
      return System.Address'Size;
   end Address_Size;

   function Version return String is
   begin
      return Sysinfo_Config.Crate_Version;
   end Version;

end Sysinfo;
