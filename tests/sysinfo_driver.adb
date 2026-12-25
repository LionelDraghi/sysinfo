--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------
--  Test driver for the sysinfo library.
--  Usage: sysinfo [option]
--  Options (canonical names; --OS is an alias for --operating_system):
--    --operating_system        Display OS family
--    --os_version              Display OS version
--    --distribution_id         Display distribution ID
--    --distribution_name       Display distribution name
--    --distribution_pretty_name Display distribution pretty name
--    --kernel_release          Display kernel release
--    --process_architecture    Display process architecture
--    --native_architecture     Display native machine architecture
--    --address_size            Display address width in bits
--    --version                 Display library version
--    --all                     Display all information (default)
--  ------------------------------------------------------------------------

with Ada.Command_Line;
with Ada.Text_IO;
with Sysinfo;

procedure Sysinfo_Driver is

   use Ada.Command_Line;
   use Ada.Text_IO;

   type Query_Id is
     (OS_Family, OS_Version, Distribution_Id, Distribution_Name,
      Distribution_Pretty_Name, Kernel_Release, Process_Architecture,
      Native_Architecture, Address_Size, Version);

   type String_Access is access String;

   type Option_Entry is record
      Name          : String_Access;
      Usage_Label   : String_Access;
      Display_Label : String_Access;
      Query         : Query_Id;
   end record;

   Options : constant array (Positive range <>) of Option_Entry :=
     (1 => (new String'("--operating_system"), new String'("OS family"),
            new String'("OS"), OS_Family),
      2 => (new String'("--os_version"), new String'("OS version"),
            new String'("OS version"), OS_Version),
      3 => (new String'("--distribution_id"), new String'("Distribution ID"),
            new String'("Distribution id"), Distribution_Id),
      4 => (new String'("--distribution_name"),
            new String'("Distribution name"),
            new String'("Distribution name"), Distribution_Name),
      5 => (new String'("--distribution_pretty_name"),
            new String'("Distribution pretty name"),
            new String'("Distribution pretty name"),
            Distribution_Pretty_Name),
      6 => (new String'("--kernel_release"), new String'("Kernel release"),
            new String'("Kernel release"), Kernel_Release),
      7 => (new String'("--process_architecture"),
            new String'("Process architecture"),
            new String'("Process architecture"), Process_Architecture),
      8 => (new String'("--native_architecture"),
            new String'("Native machine architecture"),
            new String'("Native architecture"), Native_Architecture),
      9 => (new String'("--address_size"), new String'("Address width in bits"),
            new String'("Address size"), Address_Size),
     10 => (new String'("--version"), new String'("Library version"),
            new String'("sysinfo version"), Version));

   function Run_Query (Id : Query_Id) return String is
   begin
      case Id is
         when OS_Family =>
            return Sysinfo.Operating_System;
         when OS_Version =>
            return Sysinfo.OS_Version;
         when Distribution_Id =>
            return Sysinfo.Distribution_Id;
         when Distribution_Name =>
            return Sysinfo.Distribution_Name;
         when Distribution_Pretty_Name =>
            return Sysinfo.Distribution_Pretty_Name;
         when Kernel_Release =>
            return Sysinfo.Kernel_Release;
         when Process_Architecture =>
            return Sysinfo.Process_Architecture;
         when Native_Architecture =>
            return Sysinfo.Native_Architecture;
         when Address_Size =>
            return Positive'Image (Sysinfo.Address_Size);
         when Version =>
            return Sysinfo.Version;
      end case;
   end Run_Query;

   procedure Print_All is
   begin
      for I in Options'Range loop
         Put_Line (Options (I).Display_Label.all & ": " &
                   Run_Query (Options (I).Query));
      end loop;
   end Print_All;

   procedure Usage is
   begin
      Put_Line ("Usage: sysinfo [option]");
      Put_Line ("Options:");
      for I in Options'Range loop
         Put ("  " & Options (I).Name.all);
         for J in 1 .. 27 - Options (I).Name.all'Length loop
            Put (" ");
         end loop;
         Put_Line (Options (I).Usage_Label.all);
      end loop;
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
      elsif Arg = "--OS" then
         Put_Line (Run_Query (OS_Family));
      else
         declare
            Found : Boolean := False;
         begin
            for I in Options'Range loop
               if Arg = Options (I).Name.all then
                  Put_Line (Run_Query (Options (I).Query));
                  Found := True;
                  exit;
               end if;
            end loop;

            if not Found then
               Put_Line ("Unknown option: " & Arg);
               Usage;
               Set_Exit_Status (Failure);
            end if;
         end;
      end if;
   end;

end Sysinfo_Driver;
