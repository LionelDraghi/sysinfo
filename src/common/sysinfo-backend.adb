--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------

with Interfaces.C;

package body Sysinfo.Backend is

   use type Interfaces.C.int;

   function C_OS_Name
     (Buffer : in out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t) return Interfaces.C.int
   with
     Import,
     Convention => C,
     External_Name => "sysinfo_os_name";

   function C_Machine_Name
     (Buffer : in out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t) return Interfaces.C.int
   with
     Import,
     Convention => C,
     External_Name => "sysinfo_machine_name";

   function C_Kernel_Release
     (Buffer : in out Interfaces.C.char_array;
      Size   : Interfaces.C.size_t) return Interfaces.C.int
   with
     Import,
     Convention => C,
     External_Name => "sysinfo_kernel_release";

   function Operating_System return String is
      Buffer : Interfaces.C.char_array (1 .. 255);
      Result : constant Interfaces.C.int :=
        C_OS_Name (Buffer, Interfaces.C.size_t (Buffer'Length));
   begin
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Operating_System;

   function Native_Architecture return String is
      Buffer : Interfaces.C.char_array (1 .. 255);
      Result : constant Interfaces.C.int :=
        C_Machine_Name (Buffer, Interfaces.C.size_t (Buffer'Length));
   begin
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Native_Architecture;

   function Kernel_Release return String is
      Buffer : Interfaces.C.char_array (1 .. 255);
      Result : constant Interfaces.C.int :=
        C_Kernel_Release (Buffer, Interfaces.C.size_t (Buffer'Length));
   begin
      if Result /= 0 then
         return "Unknown";
      end if;

      return Interfaces.C.To_Ada (Buffer);
   end Kernel_Release;

end Sysinfo.Backend;
