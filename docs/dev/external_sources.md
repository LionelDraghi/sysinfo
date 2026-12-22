# External sources <!-- omit from toc -->

How external tools and libraries determine system information values.
This document catalogues the detection mechanisms used by reference
implementations (Rust sysinfo, Python psutil) and tooling (GNAT/GCC, Alire)
to inform the design of `sysinfo`.

Each row records: the generic value name, the source tool, the platform
(if the mechanism differs), the detection mechanism, and the reference.

---

## Detection matrix

| Generic value | Source | Platform | Mechanism | Reference |
|---|---|---|---|---|
| `Host_OS` | Alire | Linux | Hardcoded constant `Alire.Platforms.Linux` in platform body | `alire-platforms-current__linux.adb` |
| `Host_OS` | Alire | Windows | Hardcoded constant per platform body | `alire-platforms-current__windows.adb` |
| `Host_OS` | Alire | macOS | Hardcoded constant per platform body | `alire-platforms-current__macos.adb` |
| `Host_Arch` | Alire | Windows | `System.Word_Size` (32 or 64 bits) | `alire-platforms-common.adb` |
| `Host_Arch` | Alire | Unix | Execute `uname -m` via subprocess, map to enum | `alire-platforms-common.adb` |
| `Host_Distro` | Alire | Linux | Read `/etc/os-release` via `cat`, parse `id` then `id_like` with regex | `alire-platforms-current__linux.adb` |
| `Crate_Version` | Alire | — | From `version` field in `alire.toml` | `alire-crate_configuration.adb` |
| `Host_OS` | Rust sysinfo | *(to be filled)* | | |
| `Host_Arch` | Rust sysinfo | *(to be filled)* | | |
| `Host_OS` | psutil | *(to be filled)* | | |
| `Host_Arch` | psutil | *(to be filled)* | | |
| `Host_OS` | GNAT/GCC | *(to be filled)* | | |
| `Host_Arch` | GNAT/GCC | *(to be filled)* | | |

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
