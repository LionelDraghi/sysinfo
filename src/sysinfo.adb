--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------

with System;
with Sysinfo_Config;
with Sysinfo.Backend;
with Sysinfo_Target;

package body Sysinfo is

   function Operating_System return String is
   begin
      return Sysinfo.Backend.Operating_System;
   end Operating_System;

   function Process_Architecture return String is
   begin
      return Sysinfo_Target.Process_Architecture;
   end Process_Architecture;

   function Native_Architecture return String is
   begin
      return Sysinfo.Backend.Native_Architecture;
   end Native_Architecture;

   function Kernel_Release return String is
   begin
      return Sysinfo.Backend.Kernel_Release;
   end Kernel_Release;

   function OS_Version return String is
   begin
      return Sysinfo.Backend.OS_Version;
   end OS_Version;

   function Distribution_Id return String is
   begin
      return Sysinfo.Backend.Distribution_Id;
   end Distribution_Id;

   function Distribution_Name return String is
   begin
      return Sysinfo.Backend.Distribution_Name;
   end Distribution_Name;

   function Distribution_Pretty_Name return String is
   begin
      return Sysinfo.Backend.Distribution_Pretty_Name;
   end Distribution_Pretty_Name;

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
