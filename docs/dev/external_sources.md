# External sources <!-- omit from toc -->

How external tools and libraries determine system information values.
This document catalogues the detection mechanisms used by reference
implementations (Rust sysinfo, Python psutil) and tooling (GNAT/GCC, Alire)
to inform the design of `sysinfo`.

Each row records: the generic value name, the platform (if the mechanism
differs), the source tool, the detection mechanism, and the reference.

---

## Detection matrix

| Value | Platform | Source | Mechanism | Reference |
|---|---|---|---|---|
| `Host_OS` | Linux | Alire | Hardcoded constant `Alire.Platforms.Linux` in platform body | [alire-platforms-current__linux.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_linux/alire-platforms-current__linux.adb) |
| `Host_OS` | Windows | Alire | Hardcoded constant per platform body | [alire-platforms-current__windows.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_windows/alire-platforms-current__windows.adb) |
| `Host_OS` | macOS | Alire | Hardcoded constant per platform body | [alire-platforms-current__macos.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_macos/alire-platforms-current__macos.adb) |
| `Host_Arch` | Windows | Alire | `System.Word_Size` (32 or 64 bits) | [alire-platforms-common.adb](https://github.com/alire-project/alire/blob/master/src/alire/alire-platforms-common.adb) |
| `Host_Arch` | Unix | Alire | Execute `uname -m` via subprocess, map to enum | [alire-platforms-common.adb](https://github.com/alire-project/alire/blob/master/src/alire/alire-platforms-common.adb) |
| `Host_Distro` | Linux | Alire | Read `/etc/os-release` via `cat`, parse `id` then `id_like` with regex | [alire-platforms-current__linux.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_linux/alire-platforms-current__linux.adb) |
| `Host_OS` | *(to be filled)* | Rust sysinfo | | |
| `Host_Arch` | *(to be filled)* | Rust sysinfo | | |
| `Host_OS` | *(to be filled)* | psutil | | |
| `Host_Arch` | *(to be filled)* | psutil | | |
| `Host_OS` | *(to be filled)* | GNAT/GCC | | |
| `Host_Arch` | *(to be filled)* | GNAT/GCC | | |

## Sources

### Alire

**Generator:** `Alire.Crate_Configuration.Host_Info` in
`src/alire/alire-crate_configuration.adb` (lines ~55-75).

**Detection files:**
- `src/alire/os_linux/alire-platforms-current__linux.adb`
- `src/alire/alire-platforms-common.adb`

**Online:** https://github.com/alire-project/alire

### Rust sysinfo

*(To be filled)*

### Python psutil

*(To be filled)*

### GNAT / GCC

*(To be filled)*

---

## Key insight

Alire detects these values at **build time**, not at runtime of the library.
This confirms the S001 rule: Alire constants are build-time facts, never
runtime facts.
