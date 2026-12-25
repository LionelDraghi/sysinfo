//  ------------------------------------------------------------------------
//  sysinfo (https://github.com/LionelDraghi/sysinfo)
//  SPDX-License-Identifier: Apache-2.0
//  SPDX-FileCopyrightText: 2026, Lionel Draghi
//  ------------------------------------------------------------------------

#include <stddef.h>
#include <stdio.h>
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

void sysinfo_os_version (char *buffer, size_t size, int *result)
{
   static const char *const paths[] =
     { "/etc/os-release", "/usr/lib/os-release" };
   char line[512];
   FILE *file;
   size_t index;

   if (buffer == NULL || size == 0)
     {
        *result = -1;
        return;
     }

   file = NULL;
   for (index = 0; index < sizeof paths / sizeof paths[0]; index++)
     {
        file = fopen (paths[index], "r");
        if (file != NULL)
          break;
     }

   if (file == NULL)
     {
        *result = -1;
        return;
     }

   while (fgets (line, sizeof line, file) != NULL)
     {
        if (strncmp (line, "VERSION_ID=", 11) == 0)
          {
             char *value = line + 11;
             size_t length;

             value[strcspn (value, "\r\n")] = '\0';
             length = strlen (value);
             if (length >= 2 && value[0] == '"' && value[length - 1] == '"')
               {
                  value[length - 1] = '\0';
                  value++;
               }

             if (value[0] == '\0')
               *result = -1;
             else
               *result = copy_name (buffer, size, value);
             fclose (file);
             return;
          }
     }

   fclose (file);
   *result = -1;
}
