--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------

with Interfaces.C;

package body Sysinfo.Backend is

   use Interfaces.C;

   procedure C_OS_Name
     (Buffer : out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t;
      Result : out Interfaces.C.int);
   pragma Import (C, C_OS_Name, "sysinfo_os_name");

   procedure C_Machine_Name
     (Buffer : out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t;
      Result : out Interfaces.C.int);
   pragma Import (C, C_Machine_Name, "sysinfo_machine_name");

   procedure C_Kernel_Release
     (Buffer : out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t;
      Result : out Interfaces.C.int);
   pragma Import (C, C_Kernel_Release, "sysinfo_kernel_release");

   procedure C_OS_Version
     (Buffer : out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t;
      Result : out Interfaces.C.int);
   pragma Import (C, C_OS_Version, "sysinfo_os_version");

   procedure C_Distribution_Id
     (Buffer : out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t;
      Result : out Interfaces.C.int);
   pragma Import (C, C_Distribution_Id, "sysinfo_distribution_id");

   procedure C_Distribution_Name
     (Buffer : out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t;
      Result : out Interfaces.C.int);
   pragma Import (C, C_Distribution_Name, "sysinfo_distribution_name");

   procedure C_Distribution_Pretty_Name
     (Buffer : out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t;
      Result : out Interfaces.C.int);
   pragma Import (C, C_Distribution_Pretty_Name,
                  "sysinfo_distribution_pretty_name");

   function Operating_System return String is
      Buffer : Interfaces.C.char_array (1 .. 256);
      Result : Interfaces.C.int;
   begin
      C_OS_Name (Buffer, Interfaces.C.size_t (Buffer'Length), Result);
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Operating_System;

   function Native_Architecture return String is
      Buffer : Interfaces.C.char_array (1 .. 256);
      Result : Interfaces.C.int;
   begin
      C_Machine_Name (Buffer, Interfaces.C.size_t (Buffer'Length), Result);
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Native_Architecture;

   function Kernel_Release return String is
      Buffer : Interfaces.C.char_array (1 .. 256);
      Result : Interfaces.C.int;
   begin
      C_Kernel_Release (Buffer, Interfaces.C.size_t (Buffer'Length), Result);
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Kernel_Release;

   function OS_Version return String is
      Buffer : Interfaces.C.char_array (1 .. 256);
      Result : Interfaces.C.int;
   begin
      C_OS_Version (Buffer, Interfaces.C.size_t (Buffer'Length), Result);
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end OS_Version;

   function Distribution_Id return String is
      Buffer : Interfaces.C.char_array (1 .. 256);
      Result : Interfaces.C.int;
   begin
      C_Distribution_Id (Buffer, Interfaces.C.size_t (Buffer'Length), Result);
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Distribution_Id;

   function Distribution_Name return String is
      Buffer : Interfaces.C.char_array (1 .. 256);
      Result : Interfaces.C.int;
   begin
      C_Distribution_Name
        (Buffer, Interfaces.C.size_t (Buffer'Length), Result);
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Distribution_Name;

   function Distribution_Pretty_Name return String is
      Buffer : Interfaces.C.char_array (1 .. 256);
      Result : Interfaces.C.int;
   begin
      C_Distribution_Pretty_Name
        (Buffer, Interfaces.C.size_t (Buffer'Length), Result);
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Distribution_Pretty_Name;

end Sysinfo.Backend;
