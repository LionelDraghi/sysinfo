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

   use Interfaces.C;
   use Ada.Command_Line;
   use Ada.Text_IO;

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
      Result : Interfaces.C.int;
   begin
      C_OS_Name (Buffer, 0, Result);
      Check (Result /= 0, "sysinfo_os_name accepted a zero-size buffer");
      C_Machine_Name (Buffer, 0, Result);
      Check (Result /= 0, "sysinfo_machine_name accepted a zero-size buffer");
      C_OS_Name (Buffer, 1, Result);
      Check (Result /= 0, "sysinfo_os_name accepted a too-small buffer");
      C_Machine_Name (Buffer, 1, Result);
      Check (Result /= 0, "sysinfo_machine_name accepted a too-small buffer");
      C_Kernel_Release (Buffer, 0, Result);
      Check (Result /= 0,
             "sysinfo_kernel_release accepted a zero-size buffer");
      C_Kernel_Release (Buffer, 1, Result);
      Check (Result /= 0,
             "sysinfo_kernel_release accepted a too-small buffer");
      C_OS_Version (Buffer, 0, Result);
      Check (Result /= 0,
             "sysinfo_os_version accepted a zero-size buffer");
      C_OS_Version (Buffer, 1, Result);
      Check (Result /= 0,
             "sysinfo_os_version accepted a too-small buffer");
      C_Distribution_Id (Buffer, 0, Result);
      Check (Result /= 0,
             "sysinfo_distribution_id accepted a zero-size buffer");
      C_Distribution_Id (Buffer, 1, Result);
      Check (Result /= 0,
             "sysinfo_distribution_id accepted a too-small buffer");
      C_Distribution_Name (Buffer, 0, Result);
      Check (Result /= 0,
             "sysinfo_distribution_name accepted a zero-size buffer");
      C_Distribution_Name (Buffer, 1, Result);
      Check (Result /= 0,
             "sysinfo_distribution_name accepted a too-small buffer");
      C_Distribution_Pretty_Name (Buffer, 0, Result);
      Check (Result /= 0,
             "sysinfo_distribution_pretty_name accepted a zero-size "
             & "buffer");
      C_Distribution_Pretty_Name (Buffer, 1, Result);
      Check (Result /= 0,
             "sysinfo_distribution_pretty_name accepted a too-small "
             & "buffer");
   end;

   if Failed then
      Set_Exit_Status (Failure);
   else
      Put_Line ("Backend failure tests passed");
   end if;

end Backend_Tests;
