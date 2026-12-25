--  ------------------------------------------------------------------------
--  sysinfo (https://github.com/LionelDraghi/sysinfo)
--  SPDX-License-Identifier: Apache-2.0
--  SPDX-FileCopyrightText: 2026, Lionel Draghi
--  ------------------------------------------------------------------------

package Sysinfo.Backend is

   function Operating_System return String;

   function Native_Architecture return String;

   function Kernel_Release return String;

   function OS_Version return String;

end Sysinfo.Backend;
