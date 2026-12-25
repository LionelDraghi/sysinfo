#  ------------------------------------------------------------------------
#  sysinfo (https://github.com/LionelDraghi/sysinfo)
#  SPDX-License-Identifier: Apache-2.0
#  SPDX-FileCopyrightText: 2026, Lionel Draghi
#  ------------------------------------------------------------------------

$ErrorActionPreference = 'Stop'

function Invoke-Sysinfo($Option)
{
   $value = & $env:SYSINFO_EXE $Option
   if ($LASTEXITCODE -ne 0)
   {
      throw "sysinfo $Option failed with exit code $LASTEXITCODE"
   }
   return $value.Trim()
}

$os = Invoke-Sysinfo '--operating_system'
if ($os -ne 'Windows')
{
   throw "OS is '$os', expected 'Windows'"
}

$system_type = [string](Get-CimInstance Win32_ComputerSystem).SystemType
if ($system_type -match 'x64')
{
   $expected_native = 'x86_64'
}
elseif ($system_type -match 'ARM64')
{
   $expected_native = 'aarch64'
}
elseif ($system_type -match 'x86')
{
   $expected_native = 'x86'
}
else
{
   throw "Unsupported native system type '$system_type'"
}

$native = Invoke-Sysinfo '--native_architecture'
if ($native -ne $expected_native)
{
   throw "Native architecture is '$native', expected '$expected_native'"
}

$version = [string](Get-CimInstance Win32_OperatingSystem).Version
$kernel = Invoke-Sysinfo '--kernel_release'
if ($kernel -ne $version)
{
   throw "Kernel release is '$kernel', expected '$version'"
}

$caption = [string](Get-CimInstance Win32_OperatingSystem).Caption
$expected_os_version = $caption -replace '^Microsoft\s+', ''
$os_version = Invoke-Sysinfo '--os_version'
if ($os_version -ne $expected_os_version)
{
   throw "OS version is '$os_version', expected '$expected_os_version'"
}

$distribution_id = Invoke-Sysinfo '--distribution_id'
if ($distribution_id -ne 'Unknown')
{
   throw "Distribution ID is '$distribution_id', expected 'Unknown'"
}

$distribution_name = Invoke-Sysinfo '--distribution_name'
if ($distribution_name -ne 'Unknown')
{
   throw "Distribution name is '$distribution_name', expected 'Unknown'"
}

$distribution_pretty_name = Invoke-Sysinfo '--distribution_pretty_name'
if ($distribution_pretty_name -ne 'Unknown')
{
   throw "Distribution pretty name is '$distribution_pretty_name', expected 'Unknown'"
}

'Native Windows oracle checks passed'
