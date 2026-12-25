//  ------------------------------------------------------------------------
//  sysinfo (https://github.com/LionelDraghi/sysinfo)
//  SPDX-License-Identifier: Apache-2.0
//  SPDX-FileCopyrightText: 2026, Lionel Draghi
//  ------------------------------------------------------------------------

#include <stddef.h>
#include <string.h>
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

void sysinfo_os_name (char *buffer, size_t size, int *result)
{
   struct utsname value;

   if (uname (&value) != 0)
     *result = -1;
   else
     *result = copy_name (buffer, size, value.sysname);
}

void sysinfo_machine_name (char *buffer, size_t size, int *result)
{
   struct utsname value;

   if (uname (&value) != 0)
     *result = -1;
   else
     *result = copy_name (buffer, size, value.machine);
}

void sysinfo_kernel_release (char *buffer, size_t size, int *result)
{
   struct utsname value;

   if (uname (&value) != 0)
     *result = -1;
   else
     *result = copy_name (buffer, size, value.release);
}
