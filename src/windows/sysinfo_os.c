//  ------------------------------------------------------------------------
//  sysinfo (https://github.com/LionelDraghi/sysinfo)
//  SPDX-License-Identifier: Apache-2.0
//  SPDX-FileCopyrightText: 2026, Lionel Draghi
//  ------------------------------------------------------------------------

#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <windows.h>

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

static const char *wow64_machine_name (USHORT machine)
{
   switch (machine)
     {
     case IMAGE_FILE_MACHINE_AMD64:
        return "x86_64";
#ifdef IMAGE_FILE_MACHINE_ARM64
     case IMAGE_FILE_MACHINE_ARM64:
        return "aarch64";
#endif
     case IMAGE_FILE_MACHINE_I386:
        return "x86";
#ifdef IMAGE_FILE_MACHINE_ARMNT
     case IMAGE_FILE_MACHINE_ARMNT:
        return "arm";
#endif
     default:
        return "Unknown";
     }
}

static const char *system_machine_name (WORD architecture)
{
   switch (architecture)
     {
     case PROCESSOR_ARCHITECTURE_AMD64:
        return "x86_64";
#ifdef PROCESSOR_ARCHITECTURE_ARM64
     case PROCESSOR_ARCHITECTURE_ARM64:
        return "aarch64";
#endif
     case PROCESSOR_ARCHITECTURE_INTEL:
        return "x86";
#ifdef PROCESSOR_ARCHITECTURE_ARM
     case PROCESSOR_ARCHITECTURE_ARM:
        return "arm";
#endif
     default:
        return "Unknown";
     }
}

int sysinfo_os_name (char *buffer, size_t size)
{
   OSVERSIONINFOW info = {0};

   info.dwOSVersionInfoSize = sizeof info;
   if (GetVersionExW (&info) == 0)
     {
        return -1;
     }

   return copy_name (buffer, size, "Windows");
}

int sysinfo_machine_name (char *buffer, size_t size)
{
   typedef BOOL (WINAPI *IsWow64Process2_Func)
     (HANDLE, USHORT *, USHORT *);
   IsWow64Process2_Func function;
   USHORT process_machine = IMAGE_FILE_MACHINE_UNKNOWN;
   USHORT native_machine = IMAGE_FILE_MACHINE_UNKNOWN;
   HMODULE kernel32;

   if (buffer == NULL || size == 0)
     {
        return -1;
     }

   kernel32 = GetModuleHandleW (L"kernel32.dll");
   if (kernel32 != NULL)
     {
        function = (IsWow64Process2_Func)
          GetProcAddress (kernel32, "IsWow64Process2");
        if (function != NULL
            && function (GetCurrentProcess (), &process_machine,
                         &native_machine) != 0
            && native_machine != IMAGE_FILE_MACHINE_UNKNOWN)
          {
             return copy_name (buffer, size,
                               wow64_machine_name (native_machine));
          }
     }

   {
      SYSTEM_INFO info;
      GetNativeSystemInfo (&info);
      return copy_name (buffer, size,
                        system_machine_name (info.wProcessorArchitecture));
   }
}

int sysinfo_kernel_release (char *buffer, size_t size)
{
   /*  RtlGetVersion is not subject to the application compatibility
       manifest truncation that affects GetVersionExW.  */
   typedef LONG (WINAPI *RtlGetVersion_Func) (OSVERSIONINFOW *);
   RtlGetVersion_Func function;
   OSVERSIONINFOW info = {0};
   HMODULE ntdll;
   char release[64];
   int length;

   if (buffer == NULL || size == 0)
     {
        return -1;
     }

   ntdll = GetModuleHandleW (L"ntdll.dll");
   if (ntdll == NULL)
     {
        return -1;
     }

   function = (RtlGetVersion_Func) GetProcAddress (ntdll, "RtlGetVersion");
   if (function == NULL)
     {
        return -1;
     }

   info.dwOSVersionInfoSize = sizeof info;
   if (function (&info) != 0)
     {
        return -1;
     }

   length = snprintf (release, sizeof release, "%lu.%lu.%lu",
                      info.dwMajorVersion, info.dwMinorVersion,
                      info.dwBuildNumber);
   if (length < 0 || (size_t) length >= sizeof release)
     {
        return -1;
     }

   return copy_name (buffer, size, release);
}
