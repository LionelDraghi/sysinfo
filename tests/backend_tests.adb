--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------
--  Focused failure-path tests for the native C adapters.
--  ------------------------------------------------------------------------

with Ada.Command_Line;
with Ada.Text_IO;
with Interfaces.C;

procedure Backend_Tests is

   use type Interfaces.C.int;
   use Ada.Command_Line;
   use Ada.Text_IO;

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

   Failed : Boolean := False;

   procedure Check (Condition : Boolean; Message : String) is
   begin
      if not Condition then
         Failed := True;
         Put_Line (Message);
      end if;
   end Check;

begin
   declare
      Buffer : Interfaces.C.char_array (1 .. 1);
   begin
      Check (C_OS_Name (Buffer, 0) /= 0,
             "sysinfo_os_name accepted a zero-size buffer");
      Check (C_Machine_Name (Buffer, 0) /= 0,
             "sysinfo_machine_name accepted a zero-size buffer");
      Check (C_OS_Name (Buffer, 1) /= 0,
             "sysinfo_os_name accepted a too-small buffer");
      Check (C_Machine_Name (Buffer, 1) /= 0,
             "sysinfo_machine_name accepted a too-small buffer");
      Check (C_Kernel_Release (Buffer, 0) /= 0,
             "sysinfo_kernel_release accepted a zero-size buffer");
      Check (C_Kernel_Release (Buffer, 1) /= 0,
             "sysinfo_kernel_release accepted a too-small buffer");
   end;

   if Failed then
      Set_Exit_Status (Failure);
   else
      Put_Line ("Backend failure tests passed");
   end if;

end Backend_Tests;
