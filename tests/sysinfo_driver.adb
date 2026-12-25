--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------
--  Test driver for the sysinfo library.
--  Usage: sysinfo [option]
--  Options:
--    --OS, --operating_system   Display OS family
--    --kernel_release           Display kernel release
--    --os_version               Display OS version
--    --distribution_id          Display distribution ID
--    --distribution_name        Display distribution name
--    --distribution_pretty_name Display distribution pretty name
--    --process_architecture     Display process architecture
--    --native_architecture      Display native machine architecture
--    --address_size             Display address width in bits
--    --version                  Display library version
--    --all                      Display all information (default)
--  ------------------------------------------------------------------------

with Ada.Command_Line;
with Ada.Text_IO;
with Sysinfo;

procedure Sysinfo_Driver is

   use Ada.Command_Line;
   use Ada.Text_IO;

   procedure Print_All is
   begin
      Put_Line ("OS: " & Sysinfo.Operating_System);
      Put_Line ("OS version: " & Sysinfo.OS_Version);
      Put_Line ("Distribution id: " & Sysinfo.Distribution_Id);
      Put_Line ("Distribution name: " & Sysinfo.Distribution_Name);
      Put_Line ("Distribution pretty name: " &
                Sysinfo.Distribution_Pretty_Name);
      Put_Line ("Kernel release: " & Sysinfo.Kernel_Release);
      Put_Line ("Process architecture: " &
                Sysinfo.Process_Architecture);
      Put_Line ("Native architecture: " &
                Sysinfo.Native_Architecture);
      Put_Line ("Address size: " & Positive'Image (Sysinfo.Address_Size));
      Put_Line ("sysinfo version: " & Sysinfo.Version);
   end Print_All;

   procedure Usage is
   begin
      Put_Line ("Usage: sysinfo [option]");
      Put_Line ("Options:");
      Put_Line ("  --OS, --operating_system   OS family");
      Put_Line ("  --kernel_release           Kernel release");
      Put_Line ("  --os_version               OS version");
      Put_Line ("  --distribution_id         Distribution ID");
      Put_Line ("  --distribution_name       Distribution name");
      Put_Line ("  --distribution_pretty_name Distribution pretty name");
      Put_Line ("  --process_architecture     Process architecture");
      Put_Line ("  --native_architecture      Native machine architecture");
      Put_Line ("  --address_size             Address width in bits");
      Put_Line ("  --version                  Library version");
      Put_Line ("  --all                      Display all information (default)");
   end Usage;

begin
   if Argument_Count = 0 then
      --  Default: display all information
      Print_All;
      return;
   end if;

   if Argument_Count /= 1 then
      Usage;
      Set_Exit_Status (Failure);
      return;
   end if;

   declare
      Arg : constant String := Argument (1);
   begin
      if Arg = "--all" then
         Print_All;
      elsif Arg = "--OS" or else Arg = "--operating_system" then
         Put_Line (Sysinfo.Operating_System);
      elsif Arg = "--kernel_release" then
         Put_Line (Sysinfo.Kernel_Release);
      elsif Arg = "--os_version" then
         Put_Line (Sysinfo.OS_Version);
      elsif Arg = "--distribution_id" then
         Put_Line (Sysinfo.Distribution_Id);
      elsif Arg = "--distribution_name" then
         Put_Line (Sysinfo.Distribution_Name);
      elsif Arg = "--distribution_pretty_name" then
         Put_Line (Sysinfo.Distribution_Pretty_Name);
      elsif Arg = "--process_architecture" then
         Put_Line (Sysinfo.Process_Architecture);
      elsif Arg = "--native_architecture" then
         Put_Line (Sysinfo.Native_Architecture);
      elsif Arg = "--address_size" then
         Put_Line (Positive'Image (Sysinfo.Address_Size));
      elsif Arg = "--version" then
         Put_Line (Sysinfo.Version);
      else
         Put_Line ("Unknown option: " & Arg);
         Usage;
         Set_Exit_Status (Failure);
      end if;
   end;

end Sysinfo_Driver;
