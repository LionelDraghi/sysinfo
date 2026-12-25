//  ------------------------------------------------------------------------
//  sysinfo (https://github.com/LionelDraghi/sysinfo)
//  SPDX-License-Identifier: Apache-2.0
//  SPDX-FileCopyrightText: 2026, Lionel Draghi
//  ------------------------------------------------------------------------

#include <stddef.h>
#include <string.h>
#include <sys/sysctl.h>
#include <sys/utsname.h>

static int copy_name (char *buffer, size_t size, const char *name)
{
   size_t length;

   if (buffer == NULL || size == 0 || name == NULL)
     {
        return -1;
     }

   length = strlen (name);
   if (length >= size)
     {
        return -1;
     }

   memcpy (buffer, name, length + 1);
   return 0;
}

int sysinfo_os_name (char *buffer, size_t size)
{
   struct utsname value;

   if (uname (&value) != 0)
     {
        return -1;
     }

   return copy_name (buffer, size, value.sysname);
}

int sysinfo_kernel_release (char *buffer, size_t size)
{
   struct utsname value;

   if (uname (&value) != 0)
     {
        return -1;
     }

   return copy_name (buffer, size, value.release);
}

int sysinfo_machine_name (char *buffer, size_t size)
{
   char machine[256];
   int arm64 = 0;
   size_t length = sizeof arm64;

   if (buffer == NULL || size == 0)
     {
        return -1;
     }

   if (sysctlbyname ("hw.optional.arm64", &arm64, &length, NULL, 0) == 0
       && length == sizeof arm64 && arm64 != 0)
     {
        return copy_name (buffer, size, "arm64");
     }

   length = sizeof machine;
   if (sysctlbyname ("hw.machine", machine, &length, NULL, 0) != 0
       || length == 0 || length > sizeof machine)
     {
        return -1;
     }

   if (length < sizeof machine)
     {
        machine[length] = '\0';
     }
   else
     {
        machine[length - 1] = '\0';
     }

   return copy_name (buffer, size, machine);
}
