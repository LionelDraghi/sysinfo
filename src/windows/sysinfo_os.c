//  ------------------------------------------------------------------------
//  sysinfo (https://github.com/LionelDraghi/sysinfo)
//  SPDX-License-Identifier: Apache-2.0
//  SPDX-FileCopyrightText: 2026, Lionel Draghi
//  ------------------------------------------------------------------------

#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <wchar.h>
#include <windows.h>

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

void sysinfo_os_name (char *buffer, size_t size, int *result)
{
   OSVERSIONINFOW info = {0};

   info.dwOSVersionInfoSize = sizeof info;
   if (GetVersionExW (&info) == 0)
     *result = -1;
   else
     *result = copy_name (buffer, size, "Windows");
}

void sysinfo_machine_name (char *buffer, size_t size, int *result)
{
   typedef BOOL (WINAPI *IsWow64Process2_Func)
     (HANDLE, USHORT *, USHORT *);
   IsWow64Process2_Func function;
   USHORT process_machine = IMAGE_FILE_MACHINE_UNKNOWN;
   USHORT native_machine = IMAGE_FILE_MACHINE_UNKNOWN;
   HMODULE kernel32;

   if (buffer == NULL || size == 0)
     {
        *result = -1;
        return;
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
             *result = copy_name (buffer, size,
                                  wow64_machine_name (native_machine));
             return;
          }
     }

   {
      SYSTEM_INFO info;
      GetNativeSystemInfo (&info);
      *result = copy_name (buffer, size,
                           system_machine_name (info.wProcessorArchitecture));
   }
}

void sysinfo_kernel_release (char *buffer, size_t size, int *result)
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
        *result = -1;
        return;
     }

   ntdll = GetModuleHandleW (L"ntdll.dll");
   if (ntdll == NULL)
     {
        *result = -1;
        return;
     }

   function = (RtlGetVersion_Func) GetProcAddress (ntdll, "RtlGetVersion");
   if (function == NULL)
     {
        *result = -1;
        return;
     }

   info.dwOSVersionInfoSize = sizeof info;
   if (function (&info) != 0)
     {
        *result = -1;
        return;
     }

   length = snprintf (release, sizeof release, "%lu.%lu.%lu",
                      info.dwMajorVersion, info.dwMinorVersion,
                      info.dwBuildNumber);
   if (length < 0 || (size_t) length >= sizeof release)
     {
        *result = -1;
        return;
     }

   *result = copy_name (buffer, size, release);
}

void sysinfo_os_version (char *buffer, size_t size, int *result)
{
   HKEY key;
   DWORD type;
   WCHAR product[256];
   WCHAR build[32];
   DWORD product_size = sizeof product;
   DWORD build_size = sizeof build;
   char name[512];
   int length;

   if (buffer == NULL || size == 0)
     {
        *result = -1;
        return;
     }

   if (RegOpenKeyExW (HKEY_LOCAL_MACHINE,
                      L"SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion",
                      0, KEY_READ, &key) != ERROR_SUCCESS)
     {
        *result = -1;
        return;
     }

   if (RegQueryValueExW (key, L"ProductName", NULL, &type,
                         (BYTE *) product, &product_size) != ERROR_SUCCESS
       || RegQueryValueExW (key, L"CurrentBuildNumber", NULL, &type,
                            (BYTE *) build, &build_size) != ERROR_SUCCESS)
     {
        RegCloseKey (key);
        *result = -1;
        return;
     }
   RegCloseKey (key);

   /*  ProductName is not updated by Microsoft on Windows 11 and
       RtlGetVersion still reports 10.0 there.  The build-based correction
       is the approach used by Rust sysinfo and CPython.  */
   if (wcstol (build, NULL, 10) >= 22000)
     {
        WCHAR *position = wcsstr (product, L"Windows 10");

        if (position != NULL)
          {
             position[9] = L'1';
          }
     }

   length = WideCharToMultiByte (CP_UTF8, 0, product, -1,
                                 name, (int) sizeof name, NULL, NULL);
   if (length <= 0)
     {
        *result = -1;
        return;
     }

   *result = copy_name (buffer, size, name);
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
