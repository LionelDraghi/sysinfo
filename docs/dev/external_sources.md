# External sources <!-- omit from toc -->

How external tools and libraries determine system information values.
This document catalogues the detection mechanisms used by reference
implementations (Rust sysinfo, Python psutil) and tooling (GNAT/GCC, Alire)
to inform the design of `sysinfo`.

Each row records: the generic value name, the platform (if the mechanism
differs), the source tool, the public API name, the detection mechanism,
and the reference. Rows are grouped by Value, then by Platform.

---

## Detection matrix

| Value | Platform | Source | API | Mechanism | Reference |
|---|---|---|---|---|---|
| `Host_OS` | Linux | Alire | `Alire_Host_OS` constant | Hardcoded constant `Alire.Platforms.Linux` in platform body | [alire-platforms-current__linux.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_linux/alire-platforms-current__linux.adb) |
| `Host_OS` | Linux | Rust sysinfo | `System::name()` | Read `/etc/os-release` and `/etc/lsb-release` | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| `Host_OS` | Linux | psutil | *(internal)* `os.name`, `sys.platform` | Python standard library constants, used in `_common.py` to define `LINUX` flag | [_common.py](https://github.com/giampaolo/psutil/blob/master/psutil/_common.py) |
| `Host_OS` | Windows | Alire | `Alire_Host_OS` constant | Hardcoded constant per platform body | [alire-platforms-current__windows.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_windows/alire-platforms-current__windows.adb) |
| `Host_OS` | Windows | Rust sysinfo | `System::name()` | Hardcoded `"Windows"` | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |
| `Host_OS` | Windows | psutil | *(internal)* `os.name`, `sys.platform` | Python standard library constants, used in `_common.py` to define `WINDOWS` flag | [_common.py](https://github.com/giampaolo/psutil/blob/master/psutil/_common.py) |
| `Host_OS` | macOS | Alire | `Alire_Host_OS` constant | Hardcoded constant per platform body | [alire-platforms-current__macos.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_macos/alire-platforms-current__macos.adb) |
| `Host_OS` | *(to be filled)* | GNAT/GCC | | | |
| `Host_Arch` | Unix | Alire | `Alire_Host_Arch` constant | Execute `uname -m` via subprocess, map to enum | [alire-platforms-common.adb](https://github.com/alire-project/alire/blob/master/src/alire/alire-platforms-common.adb) |
| `Host_Arch` | Unix | Rust sysinfo | `System::cpu_arch()` | `libc::uname()` — `machine` field | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| `Host_Arch` | Unix | psutil | *(internal)* `os.sysconf()` | Python standard library — used for CPU count and memory info | [_pslinux.py](https://github.com/giampaolo/psutil/blob/master/psutil/_pslinux.py) |
| `Host_Arch` | Windows | Alire | `Alire_Host_Arch` constant | `System.Word_Size` (32 or 64 bits) | [alire-platforms-common.adb](https://github.com/alire-project/alire/blob/master/src/alire/alire-platforms-common.adb) |
| `Host_Arch` | Windows | Rust sysinfo | `System::cpu_arch()` | `GetSystemInfo()` → `wProcessorArchitecture` | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |
| `Host_Arch` | Windows | psutil | *(internal)* C extensions | `_psutil` C module — platform-specific arch detection | [_psutil_windows.c](https://github.com/giampaolo/psutil/blob/master/psutil/_psutil_windows.c) |
| `Host_Arch` | *(to be filled)* | GNAT/GCC | | | |
| `Host_Distro` | Linux | Alire | `Alire_Host_Distro` constant | Read `/etc/os-release` via `cat`, parse `id` then `id_like` with regex | [alire-platforms-current__linux.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_linux/alire-platforms-current__linux.adb) |
| `Host_Distro` | Linux | Rust sysinfo | `System::distribution_id()` | Read `/etc/os-release` — `ID` key | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| `Host_Distro` | Windows | Rust sysinfo | `System::distribution_id()` | `std::env::consts::OS` (Rust constant) | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |

## Sources

### Alire

**Generator:** `Alire.Crate_Configuration.Host_Info` in
`src/alire/alire-crate_configuration.adb` (lines ~55-75).

**Detection files:**
- `src/alire/os_linux/alire-platforms-current__linux.adb`
- `src/alire/alire-platforms-common.adb`

**Online:** https://github.com/alire-project/alire

### Rust sysinfo

**Public API:** `src/common/system.rs` — `System::name()`,
`System::kernel_version()`, `System::os_version()`,
`System::long_os_version()`, `System::distribution_id()`,
`System::distribution_id_like()`, `System::cpu_arch()`.

**Platform implementations:**
- Linux: `src/unix/linux/system.rs`
- Windows: `src/windows/system.rs`
- macOS: `src/unix/apple/macos/system.rs`

**Online:** https://github.com/GuillaumeGomez/sysinfo

### Python psutil

**Public API:** `psutil.boot_time()`, `psutil.cpu_count()`,
`psutil.virtual_memory()`, etc. OS/arch/distro info is not exposed as a
public API.

**Internal detection mechanisms:**
- Platform (OS): `os.name` and `sys.platform` Python standard library
  constants, used in `_common.py` to define `POSIX`, `WINDOWS`, `LINUX`,
  `MACOS`, etc. flags.
- Architecture: `os.sysconf()` on Unix, C extensions on Windows.

**Platform implementations:**
- Linux: `psutil/_pslinux.py`, `psutil/_psutil_linux.c`, `psutil/_common.py`
- Windows: `psutil/_pswindows.py`, `psutil/_psutil_windows.c`, `psutil/arch/windows/init.c`
- macOS: `psutil/_psosx.py`, `psutil/arch/osx/`

**Online:** https://github.com/giampaolo/psutil

### GNAT / GCC

*(To be filled)*

---

## Key insight

Alire detects these values at **build time**, not at runtime of the library.
This confirms the S001 rule: Alire constants are build-time facts, never
runtime facts.
