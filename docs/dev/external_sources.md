# External sources <!-- omit from toc -->

How external tools and libraries determine system information values.
This document catalogues the detection mechanisms used by reference
implementations (Rust sysinfo, Python psutil) and tooling (GNAT/GCC, Alire,
Cargo, OPAM, Ada standard) to inform the design of `sysinfo`.

## Table of contents

- [Standard library comparison](#standard-library-comparison)
- [Standards](#standards)
- [Detection matrix](#detection-matrix)
- [Sources](#sources)
  - [Alire](#alire)
  - [Rust sysinfo](#rust-sysinfo)
  - [Python psutil](#python-psutil)
  - [Cargo](#cargo)
  - [OPAM](#opam)
  - [Ada standard](#ada-standard)
  - [GNAT](#gnat)
- [Key insight](#key-insight)

---

## Standard library comparison

Different languages provide different levels of system information in their
standard libraries:

| Language | Stdlib provides | Stdlib does NOT provide (needs native calls) |
|---|---|---|
| **Python** | `os.name`, `sys.platform`, full `platform` module (`platform.system()`, `platform.release()`, `platform.machine()`, etc.) | — |
| **Rust** | `std::env::consts::OS`, `std::env::consts::ARCH`, `std::env::consts::FAMILY` (all **compile-time constants**) | Runtime OS version, kernel version, distribution, runtime CPU arch |
| **Ada (norme)** | `System` package: `System.Name`, `System.Version`, `System.Store_Size`, `System.Address'Size`, `System.Word_Size` | Runtime OS version, kernel version, distribution |
| **GNAT** | `GNAT.OS_Lib` package: `Getenv`, file ops, `Non_Filtering` etc. | `uname` equivalent (needs C binding or OS-specific API) |

The key difference: Python has a rich `platform` module in its stdlib, while
Rust and Ada provide only minimal compile-time constants. Runtime system
queries require native OS calls in all three languages.

---

## Standards

Reference standards for OS, architecture and distribution identification:

| Standard | Scope | Format / Values | Reference |
|---|---|---|---|
| **freedesktop.org `os-release`** | Linux distribution | File `/etc/os-release`, keys `ID`, `VERSION_ID`, `ID_LIKE` | [os-release(5)](https://www.freedesktop.org/software/systemd/man/latest/os-release.html) |
| **Target Triple (GNU/LLVM)** | OS + Arch + ABI | `<arch>-<vendor>-<os>-<abi>` (e.g. `x86_64-unknown-linux-gnu`) | Used by Rust, GCC, Clang |
| **PEP 425** (Python) | Python wheels | Tags like `manylinux2014_x86_64`, `win_amd64` | [pep-0425](https://peps.python.org/pep-0425/) |
| **LSB** (Linux) | Legacy, deprecated | `lsb_release -a` | Replaced by `os-release` |
| **`uname -m`** | Machine architecture (Unix) | `x86_64`, `aarch64`, `i386`, `armv7l` | De facto convention, no formal standard |

**Summary:**
- For **Linux distribution**: standard = `os-release` (freedesktop.org)
- For **OS + arch + ABI**: standard = target triple (GNU/LLVM)
- For **architecture alone**: `uname -m` is the de facto Unix convention
- **LSB** is legacy, avoid in favor of `os-release`

---

## Detection matrix

| Value | Platform | Source | API | Mechanism | Reference |
|---|---|---|---|---|---|
| `Host_OS` | Linux | Alire | `Alire_Host_OS` constant | Hardcoded constant `Alire.Platforms.Linux` in platform body | [alire-platforms-current__linux.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_linux/alire-platforms-current__linux.adb) |
| `Host_OS` | Linux | Rust sysinfo | `System::name()` | Read `/etc/os-release` and `/etc/lsb-release` | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| `Host_OS` | Linux | psutil | *(internal)* `os.name`, `sys.platform` | Python stdlib constants, used in `_common.py` to define `LINUX` flag | [_common.py](https://github.com/giampaolo/psutil/blob/master/psutil/_common.py) |
| `Host_OS` | Linux | Cargo | *(via rustc)* host triplet `<sys>` field | Reads `rustc -vV` output — host triplet `x86_64-unknown-linux-gnu` | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| `Host_OS` | Linux | OPAM | `os` variable | `(OpamStd.Sys.uname ()).sysname` via OCaml `Sys.os_type` | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| `Host_OS` | Linux | Ada (norme) | `System.Name` | Implementation-defined, typically compile-time constant | [ARM 13.7](https://www.ada-auth.org/standards/22rm/html/rm-13-7.html) |
| `Host_OS` | Linux | GNAT | `System.Name` | GNAT implementation-defined constant | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| `Host_OS` | Windows | Alire | `Alire_Host_OS` constant | Hardcoded constant per platform body | [alire-platforms-current__windows.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_windows/alire-platforms-current__windows.adb) |
| `Host_OS` | Windows | Rust sysinfo | `System::name()` | Hardcoded `"Windows"` | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |
| `Host_OS` | Windows | psutil | *(internal)* `os.name`, `sys.platform` | Python stdlib constants, used in `_common.py` to define `WINDOWS` flag | [_common.py](https://github.com/giampaolo/psutil/blob/master/psutil/_common.py) |
| `Host_OS` | Windows | Cargo | *(via rustc)* host triplet `<sys>` field | Reads `rustc -vV` output — host triplet | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| `Host_OS` | Windows | OPAM | `os` variable | `Sys.os_type` → `"Win32"` | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| `Host_OS` | Windows | Ada (norme) | `System.Name` | Implementation-defined, typically compile-time constant | [ARM 13.7](https://www.ada-auth.org/standards/22rm/html/rm-13-7.html) |
| `Host_OS` | Windows | GNAT | `System.Name` | GNAT implementation-defined constant | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| `Host_OS` | macOS | Alire | `Alire_Host_OS` constant | Hardcoded constant per platform body | [alire-platforms-current__macos.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_macos/alire-platforms-current__macos.adb) |
| `Host_OS` | macOS | Cargo | *(via rustc)* host triplet `<sys>` field | Reads `rustc -vV` output — host triplet | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| `Host_OS` | macOS | OPAM | `os` variable | `(OpamStd.Sys.uname ()).sysname` → `"Darwin"` normalised to `"macos"` | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| `Host_OS` | macOS | Ada (norme) | `System.Name` | Implementation-defined, typically compile-time constant | [ARM 13.7](https://www.ada-auth.org/standards/22rm/html/rm-13-7.html) |
| `Host_OS` | macOS | GNAT | `System.Name` | GNAT implementation-defined constant | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| `Host_Arch` | Unix | Alire | `Alire_Host_Arch` constant | Execute `uname -m` via subprocess, map to enum | [alire-platforms-common.adb](https://github.com/alire-project/alire/blob/master/src/alire/alire-platforms-common.adb) |
| `Host_Arch` | Unix | Rust sysinfo | `System::cpu_arch()` | `libc::uname()` — `machine` field | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| `Host_Arch` | Unix | psutil | *(internal)* `os.sysconf()` | Python stdlib — used for CPU count and memory info | [_pslinux.py](https://github.com/giampaolo/psutil/blob/master/psutil/_pslinux.py) |
| `Host_Arch` | Unix | Cargo | *(via rustc)* host triplet `<arch>` field | Reads `rustc -vV` output — host triplet `x86_64-unknown-linux-gnu` | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| `Host_Arch` | Unix | OPAM | `arch` variable | `(OpamStd.Sys.uname ()).machine` — normalised (`x86`→`x86_32`, `amd64`→`x86_64`, `aarch64`→`arm64`) | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| `Host_Arch` | Unix | Ada (norme) | `System.Address'Size`, `System.Word_Size` | Standard attributes — compile-time, not runtime | [ARM 13.3](https://www.ada-auth.org/standards/22rm/html/rm-13-3.html) |
| `Host_Arch` | Unix | GNAT | `System.Address'Size`, `System.Word_Size` | GNAT implementation of standard attributes | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| `Host_Arch` | Windows | Alire | `Alire_Host_Arch` constant | `System.Word_Size` (32 or 64 bits) | [alire-platforms-common.adb](https://github.com/alire-project/alire/blob/master/src/alire/alire-platforms-common.adb) |
| `Host_Arch` | Windows | Rust sysinfo | `System::cpu_arch()` | `GetSystemInfo()` → `wProcessorArchitecture` | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |
| `Host_Arch` | Windows | psutil | *(internal)* C extensions | `_psutil` C module — platform-specific arch detection | [_psutil_windows.c](https://github.com/giampaolo/psutil/blob/master/psutil/_psutil_windows.c) |
| `Host_Arch` | Windows | Cargo | *(via rustc)* host triplet `<arch>` field | Reads `rustc -vV` output — host triplet | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| `Host_Arch` | Windows | OPAM | `arch` variable | `OpamStubs.getArchitecture()` — returns enum mapped to string | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| `Host_Arch` | Windows | Ada (norme) | `System.Address'Size`, `System.Word_Size` | Standard attributes — compile-time, not runtime | [ARM 13.3](https://www.ada-auth.org/standards/22rm/html/rm-13-3.html) |
| `Host_Arch` | Windows | GNAT | `System.Address'Size`, `System.Word_Size` | GNAT implementation of standard attributes | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| `Host_Distro` | Linux | Alire | `Alire_Host_Distro` constant | Read `/etc/os-release` via `cat`, parse `id` then `id_like` with regex | [alire-platforms-current__linux.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_linux/alire-platforms-current__linux.adb) |
| `Host_Distro` | Linux | Rust sysinfo | `System::distribution_id()` | Read `/etc/os-release` — `ID` key | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| `Host_Distro` | Linux | OPAM | `os-distribution` variable | Read `/etc/os-release` — `ID` key, fallback `lsb_release -i -s`, fallback `/etc/redhat-release` etc. | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| `Host_Distro` | Linux | Ada (norme) | *(not in standard)* | No standard Ada way to get Linux distribution | — |
| `Host_Distro` | Linux | GNAT | *(not in GNAT.OS_Lib)* | No GNAT-provided function for distro detection | — |
| `Host_Distro` | Windows | Rust sysinfo | `System::distribution_id()` | `std::env::consts::OS` (Rust constant) | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |
| `Host_Distro` | Windows | OPAM | `os-distribution` variable | Detects Msys2/Cygwin via `cygpath.exe` | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| `Host_Distro` | Windows | Ada (norme) | *(not in standard)* | No standard Ada way to get Windows edition | — |
| `Host_Distro` | Windows | GNAT | *(not in GNAT.OS_Lib)* | No GNAT-provided function for Windows edition | — |

## Sources

### Alire

**Generator:** `Alire.Crate_Configuration.Host_Info` in
`src/alire/alire-crate_configuration.adb` (lines ~55-75).

**Enums used:**
- `Operating_Systems` — `(FreeBSD, Linux, MacOS, OpenBSD, Windows, OS_Unknown)`
- `Architectures` — subtype of `Extended_Architectures` (includes `AMD64`, `ARM64`, `AARCH64`, `ARM`, `I386`, `I686`, `X86_64`, `Architecture_Unknown`)
- `Distributions` — `(Arch, Centos, Debian, Fedora, Gentoo, Homebrew, Macports, Msys2, Rhel, Suse, Ubuntu, Distribution_Unknown)`

**Detection files:**
- `src/alire/os_linux/alire-platforms-current__linux.adb`
- `src/alire/alire-platforms-common.adb`
- `src/alire/alire-platforms.ads` (enum definitions)

**Online:** https://github.com/alire-project/alire

### Rust sysinfo

**Public API:** `src/common/system.rs` — `System::name()`,
`System::kernel_version()`, `System::os_version()`,
`System::long_os_version()`, `System::distribution_id()`,
`System::distribution_id_like()`, `System::cpu_arch()`.

**Return types:** all return `String` or `Result<String, Error>`, not enums.

**Platform implementations:**
- Linux: `src/unix/linux/system.rs`
- Windows: `src/windows/system.rs`
- macOS: `src/unix/apple/macos/system.rs`

**Online:** https://github.com/GuillaumeGomez/sysinfo

### Python psutil

**Public API:** `psutil.boot_time()`, `psutil.cpu_count()`,
`psutil.virtual_memory()`, etc. OS/arch/distro info is not exposed as a
public API.

**`os.name` vs `sys.platform`:**

| Constant | Scope | Example values |
|---|---|---|
| `os.name` | OS family (broad) | `"posix"` (Linux, macOS, BSD), `"nt"` (Windows), `"java"` (Jython) |
| `sys.platform` | Specific platform | `"linux"`, `"darwin"` (macOS), `"win32"` (Windows), `"freebsd13"` |

Psutil uses both in `_common.py`:
```python
POSIX = os.name == "posix"               # Unix-like family
WINDOWS = os.name == "nt"                # Windows
LINUX = sys.platform.startswith("linux") # Linux specifically
MACOS = sys.platform.startswith("darwin") # macOS specifically
```

**Internal detection mechanisms:**
- Platform (OS): `os.name` and `sys.platform` Python standard library
  constants, used in `_common.py` to define `POSIX`, `WINDOWS`, `LINUX`,
  `MACOS`, etc. flags. Returns `str`, not an enum.
- Architecture: `os.sysconf()` on Unix, C extensions on Windows.
  Returns `int` or `str`, not an enum.

**Platform implementations:**
- Linux: `psutil/_pslinux.py`, `psutil/_psutil_linux.c`, `psutil/_common.py`
- Windows: `psutil/_pswindows.py`, `psutil/_psutil_windows.c`, `psutil/arch/windows/init.c`
- macOS: `psutil/_psosx.py`, `psutil/arch/osx/`

**Online:** https://github.com/giampaolo/psutil

### Cargo

**Host detection:** reads `rustc -vV` output to get the host target triplet
in format `<arch>-<vendor>-<sys>-<abi>` (e.g. `x86_64-unknown-linux-gnu`).
Cargo does not detect OS/arch itself — it delegates to rustc.

**Key file:** `src/util/rustc.rs` — `Rustc::new()` executes `rustc -vV` and
parses the `host:` line.

**Not detected:** Linux distribution.

**Online:** https://github.com/rust-lang/cargo

### OPAM

**Detection file:** `src/state/opamSysPoll.ml` — functions `poll_os`,
`poll_arch`, `poll_os_distribution`.

**OS detection:** `Sys.os_type` then `(OpamStd.Sys.uname ()).sysname` on
Unix. Normalises `darwin`/`osx` → `macos`.

**Arch detection:** `(OpamStd.Sys.uname ()).machine` on Unix,
`OpamStubs.getArchitecture()` on Windows. Normalises values
(`x86`→`x86_32`, `amd64`→`x86_64`, `aarch64`→`arm64`).

**Distro detection:** on Linux reads `/etc/os-release` (`ID` key), fallback
`lsb_release -i -s`, fallback `/etc/redhat-release` etc. On macOS detects
`brew`/`port`. On Windows detects Msys2/Cygwin via `cygpath.exe`.

**Return types:** `string` (OCaml), not enums.

**Online:** https://github.com/ocaml/opam

### Ada standard

**Relevant standards:**
- ARM 13.7 — The Package `System` (implementation-defined characteristics)
- ARM 13.3 — Items (attributes like `'Size`, `'Address`)

**Key packages:**
- `System` — `Name` (String), `Version` (String), `Store_Size`, `Address_Size`, `Word_Size`
- `System.Storage_Elements` — `Storage_Unit`, `Storage_Offset`

**Return types:** `System.Name` and `System.Version` are `String`, not enums.
`System.Address'Size` and `System.Word_Size` are `Positive` (integers).

**Online:** https://www.ada-auth.org/standards/22rm/html/RM-TOC.html

### GNAT

**Key packages:**
- `GNAT.OS_Lib` (`g-os_lib.ads`) — `Getenv` (returns `String`), file operations, path utilities
- `System` (`s-system.ads`) — implementation-defined constants (`Name`, `Version` are `String`)

**Return types:** `String` for names/versions, `Positive` for sizes. No enums.

**Not available:** `uname` equivalent — requires C binding via
`Interfaces.C` or OS-specific API calls.

**Online:**
- [g-os_lib.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/g-os_lib.ads)
- [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads)
- [GNAT Reference Manual](https://docs.adacore.com/gnat_rm-docs/html/gnat_rm/gnat_rm/implementation_defined_attributes.html)

---

## Key insight

Alire detects these values at **build time**, not at runtime of the library.
This confirms the S001 rule: Alire constants are build-time facts, never
runtime facts.
