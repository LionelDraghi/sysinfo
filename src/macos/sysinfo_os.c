//  ------------------------------------------------------------------------
//  sysinfo (https://github.com/LionelDraghi/sysinfo)
//  SPDX-License-Identifier: Apache-2.0
//  SPDX-FileCopyrightText: 2026, Lionel Draghi
//  ------------------------------------------------------------------------

#include <stddef.h>
#include <string.h>
#include <sys/sysctl.h>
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

void sysinfo_kernel_release (char *buffer, size_t size, int *result)
{
   struct utsname value;

   if (uname (&value) != 0)
     *result = -1;
   else
     *result = copy_name (buffer, size, value.release);
}

void sysinfo_machine_name (char *buffer, size_t size, int *result)
{
   char machine[256];
   int arm64 = 0;
   size_t length = sizeof arm64;

   if (buffer == NULL || size == 0)
     {
        *result = -1;
        return;
     }

   if (sysctlbyname ("hw.optional.arm64", &arm64, &length, NULL, 0) == 0
       && length == sizeof arm64 && arm64 != 0)
     {
        *result = copy_name (buffer, size, "arm64");
        return;
     }

   length = sizeof machine;
   if (sysctlbyname ("hw.machine", machine, &length, NULL, 0) != 0
       || length == 0 || length > sizeof machine)
     {
        *result = -1;
        return;
     }

   if (length < sizeof machine)
     {
        machine[length] = '\0';
     }
   else
     {
        machine[length - 1] = '\0';
     }

   *result = copy_name (buffer, size, machine);
}

void sysinfo_os_version (char *buffer, size_t size, int *result)
{
   char version[256];
   size_t length = sizeof version;

   if (buffer == NULL || size == 0)
     {
        *result = -1;
        return;
     }

   if (sysctlbyname ("kern.osproductversion", version, &length, NULL, 0) != 0
       || length == 0 || length > sizeof version)
     {
        *result = -1;
        return;
     }

   if (length < sizeof version)
     {
        version[length] = '\0';
     }
   else
     {
        version[length - 1] = '\0';
     }

   *result = copy_name (buffer, size, version);
}

void sysinfo_distribution_id (char *buffer, size_t size, int *result)
{
   (void) buffer;
   (void) size;
   *result = -1;
}

void sysinfo_distribution_name (char *buffer, size_t size, int *result)
{
   (void) buffer;
   (void) size;
   *result = -1;
}

void sysinfo_distribution_pretty_name (char *buffer, size_t size, int *result)
{
   (void) buffer;
   (void) size;
   *result = -1;
}
