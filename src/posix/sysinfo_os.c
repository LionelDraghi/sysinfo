//  ------------------------------------------------------------------------
//  sysinfo (https://github.com/LionelDraghi/sysinfo)
//  SPDX-License-Identifier: Apache-2.0
//  SPDX-FileCopyrightText: 2026, Lionel Draghi
//  ------------------------------------------------------------------------

#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <sys/utsname.h>

/*  Copies name into buffer.  Returns 0 on success, -1 on error.  When the
    value does not fit, the buffer receives an explicit error message
    followed by the beginning of the value, capped at size - 1 chars.  */
static int copy_name (char *buffer, size_t size, const char *name)
{
   static const char message[] = "Error: string exceeds 255 characters: ";
   size_t length;
   size_t message_length = sizeof message - 1;

   if (buffer == NULL || size == 0 || name == NULL)
     {
        return -1;
     }

   length = strlen (name);
   if (length < size)
     {
        memcpy (buffer, name, length + 1);
        return 0;
     }

   if (size <= message_length + 1)
     {
        return -1;
     }

   memcpy (buffer, message, message_length);
   length = size - 1 - message_length;
   memcpy (buffer + message_length, name, length);
   buffer[size - 1] = '\0';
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

/*  Reads key from os-release into value.  Returns the copy_name status:
    0 on success (including the overflow message), -1 on other errors
    (no file, key absent, empty value, overlong line).  */
static int read_os_release (const char *key, char *value, size_t value_size)
{
   static const char *const paths[] =
     { "/etc/os-release", "/usr/lib/os-release" };
   char line[512];
   size_t key_length = strlen (key);
   FILE *file;
   size_t index;

   file = NULL;
   for (index = 0; index < sizeof paths / sizeof paths[0]; index++)
     {
        file = fopen (paths[index], "r");
        if (file != NULL)
          break;
     }

   if (file == NULL)
     {
        return -1;
     }

   while (fgets (line, sizeof line, file) != NULL)
     {
        if (strncmp (line, key, key_length) == 0
            && line[key_length] == '=')
          {
             char *start = line + key_length + 1;
             size_t length;

             if (strchr (start, '\n') == NULL && !feof (file))
               {
                  fclose (file);
                  return -1;
               }

             start[strcspn (start, "\r\n")] = '\0';
             length = strlen (start);
             if (length >= 2 && start[0] == '"' && start[length - 1] == '"')
               {
                  start[length - 1] = '\0';
                  start++;
                  length -= 2;
               }

             if (length == 0)
               {
                  fclose (file);
                  return -1;
               }

             fclose (file);
             return copy_name (value, value_size, start);
          }
     }

   fclose (file);
   return -1;
}

void sysinfo_os_version (char *buffer, size_t size, int *result)
{
   *result = read_os_release ("VERSION_ID", buffer, size);
}

void sysinfo_distribution_id (char *buffer, size_t size, int *result)
{
   *result = read_os_release ("ID", buffer, size);
}

void sysinfo_distribution_name (char *buffer, size_t size, int *result)
{
   *result = read_os_release ("NAME", buffer, size);
}

void sysinfo_distribution_pretty_name (char *buffer, size_t size, int *result)
{
   *result = read_os_release ("PRETTY_NAME", buffer, size);
}
