# External sources <!-- omit from toc -->

How external tools and libraries determine system information values.
This document catalogues the detection mechanisms used by reference
implementations (Rust sysinfo, Python psutil) and tooling (GNAT/GCC, Alire)
to inform the design of `sysinfo`.

Each entry records: the value being detected, the mechanism used, and the
source (online reference or cloned repository).

---

## Alire

### Generated configuration constants

Alire generates a `<crate>_config.ads` package in the `output_dir` specified
in `alire.toml`. The host-related constants are produced by
`Alire.Crate_Configuration.Host_Info`.

**Source:** cloned repo `alire-project/alire`, file
`src/alire/alire-crate_configuration.adb`, function `Host_Info` (lines ~55-75).
Online: https://github.com/alire-project/alire

### Detection mechanisms

| Constant | Detection mechanism | Source file |
|---|---|---|
| `Alire_Host_OS` | Hardcoded constant per platform body. Linux: `Alire.Platforms.Linux`. Each OS has its own body file. | `src/alire/os_linux/alire-platforms-current__linux.adb` |
| `Alire_Host_Arch` | `Machine_Hardware_Name`: on Windows uses `System.Word_Size`; on Unix executes `uname -m` via subprocess, maps result to enum. | `src/alire/alire-platforms-common.adb` |
| `Alire_Host_Distro` | `Detected_Distribution`: reads `/etc/os-release` via `cat`, parses `id` then `id_like` keys with regex, caches result. | `src/alire/os_linux/alire-platforms-current__linux.adb` |
| `Crate_Version` | From `version` field in `alire.toml`. | — |

**Source:** cloned repo `alire-project/alire`,
`src/alire/alire-platforms-current__linux.adb` and
`src/alire/alire-platforms-common.adb`.
Online: https://github.com/alire-project/alire

### Key insight

These values are detected at **build time** by Alire, not at runtime of the
library. This confirms the S001 rule: Alire constants are build-time facts,
never runtime facts.

---

## Rust sysinfo

*(To be filled)*

## Python psutil

*(To be filled)*

## GNAT / GCC

*(To be filled)*
