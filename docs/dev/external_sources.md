# External sources <!-- omit from toc -->

How external tools and libraries determine system information values.
This document catalogues the detection mechanisms used by reference
implementations (Rust sysinfo, Python psutil) and tooling (GNAT/GCC, Alire,
Cargo, OPAM, Ada standard) to inform the design of `sysinfo`.

## Table of contents

- [Standard library comparison](#standard-library-comparison)
- [Standards](#standards)
- [OS version fallbacks](#os-version-fallbacks)
- [Detection matrix](#detection-matrix)
- [Sources](#sources)
  - [Alire](#alire)
  - [Rust sysinfo](#rust-sysinfo)
  - [Python psutil](#python-psutil)
  - [Cargo](#cargo)
  - [OPAM](#opam)
  - [Ada standard](#ada-standard)
  - [GCC](#gcc)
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

## OS version fallbacks

When `/etc/os-release` is not available, these are the fallback sources for
OS version detection per platform:

| OS | Primary source | Fallbacks |
|---|---|---|
| Linux | `/etc/os-release` or `/usr/lib/os-release` | `lsb_release -i -s` → `/etc/redhat-release`, `/etc/centos-release`, `/etc/gentoo-release`, `/etc/issue` |
| FreeBSD | `/etc/os-release` (since FreeBSD 13) | `freebsd-version`, `uname -a` |
| OpenBSD | `uname -a` | `sysctl kern.version` |
| NetBSD | `uname -a` | `sysctl kern.version` |
| DragonFly BSD | `uname -a` | — |
| Solaris / SunOS | `/etc/release` | `uname -a`, `showrev -a` |
| AIX | `oslevel`, `oslevel -r` | `uname -a` |

---

## Detection matrix

| Value | Platform | Source | API | Type | Mechanism | Reference |
|---|---|---|---|---|---|---|
| `Host_OS` | Linux | Alire | `Alire_Host_OS` constant | Enum `Operating_Systems` | Hardcoded constant `Alire.Platforms.Linux` in platform body | [alire-platforms-current__linux.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_linux/alire-platforms-current__linux.adb) |
| | | Rust sysinfo | `System::name()` | `String` / `Result<String, Error>` | Read `/etc/os-release` and `/etc/lsb-release` | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| | | psutil | *(internal)* `os.name`, `sys.platform` | `str` | Python stdlib constants, used in `_common.py` to define `LINUX` flag | [_common.py](https://github.com/giampaolo/psutil/blob/master/psutil/_common.py) |
| | | Cargo | *(via rustc)* host triplet `<sys>` field | `String` | Reads `rustc -vV` output — host triplet `x86_64-unknown-linux-gnu` | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| | | OPAM | `os` variable | `string` (OCaml) | `(OpamStd.Sys.uname ()).sysname` via OCaml `Sys.os_type` | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| | | Ada (norme) | `System.Name` | `String` | Implementation-defined, typically compile-time constant | [ARM 13.7](https://www.ada-auth.org/standards/22rm/html/rm-13-7.html) |
| | | GNAT | `System.Name` | `String` | GNAT implementation-defined constant | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| | | GCC | `config.guess` | `String` (target triple) | Uses `uname -s` → kernel name, produces target triple | [config.guess](https://github.com/gcc-mirror/gcc/blob/master/config.guess) |
| | Windows | Alire | `Alire_Host_OS` constant | Enum `Operating_Systems` | Hardcoded constant per platform body | [alire-platforms-current__windows.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_windows/alire-platforms-current__windows.adb) |
| | | Rust sysinfo | `System::name()` | `String` / `Result<String, Error>` | Hardcoded `"Windows"` | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |
| | | psutil | *(internal)* `os.name`, `sys.platform` | `str` | Python stdlib constants, used in `_common.py` to define `WINDOWS` flag | [_common.py](https://github.com/giampaolo/psutil/blob/master/psutil/_common.py) |
| | | Cargo | *(via rustc)* host triplet `<sys>` field | `String` | Reads `rustc -vV` output — host triplet | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| | | OPAM | `os` variable | `string` (OCaml) | `Sys.os_type` → `"Win32"` | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| | | Ada (norme) | `System.Name` | `String` | Implementation-defined, typically compile-time constant | [ARM 13.7](https://www.ada-auth.org/standards/22rm/html/rm-13-7.html) |
| | | GNAT | `System.Name` | `String` | GNAT implementation-defined constant | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| | | GCC | `config.guess` | `String` (target triple) | Uses Windows heuristics, produces target triple | [config.guess](https://github.com/gcc-mirror/gcc/blob/master/config.guess) |
| | macOS | Alire | `Alire_Host_OS` constant | Enum `Operating_Systems` | Hardcoded constant per platform body | [alire-platforms-current__macos.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_macos/alire-platforms-current__macos.adb) |
| | | Cargo | *(via rustc)* host triplet `<sys>` field | `String` | Reads `rustc -vV` output — host triplet | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| | | OPAM | `os` variable | `string` (OCaml) | `(OpamStd.Sys.uname ()).sysname` → `"Darwin"` normalised to `"macos"` | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| | | Ada (norme) | `System.Name` | `String` | Implementation-defined, typically compile-time constant | [ARM 13.7](https://www.ada-auth.org/standards/22rm/html/rm-13-7.html) |
| | | GNAT | `System.Name` | `String` | GNAT implementation-defined constant | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| | | GCC | `config.guess` | `String` (target triple) | Uses `uname -s` → `"Darwin"`, produces target triple | [config.guess](https://github.com/gcc-mirror/gcc/blob/master/config.guess) |
| `Host_Arch` | Unix | Alire | `Alire_Host_Arch` constant | Enum `Architectures` | Execute `uname -m` via subprocess, map to enum | [alire-platforms-common.adb](https://github.com/alire-project/alire/blob/master/src/alire/alire-platforms-common.adb) |
| | | Rust sysinfo | `System::cpu_arch()` | `String` | `libc::uname()` — `machine` field | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| | | psutil | *(internal)* `os.sysconf()` | `int` / `str` | Python stdlib — used for CPU count and memory info | [_pslinux.py](https://github.com/giampaolo/psutil/blob/master/psutil/_pslinux.py) |
| | | Cargo | *(via rustc)* host triplet `<arch>` field | `String` | Reads `rustc -vV` output — host triplet `x86_64-unknown-linux-gnu` | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| | | OPAM | `arch` variable | `string` (OCaml) | `(OpamStd.Sys.uname ()).machine` — normalised (`x86`→`x86_32`, `amd64`→`x86_64`, `aarch64`→`arm64`) | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| | | Ada (norme) | `System.Address'Size`, `System.Word_Size` | `Positive` | Standard attributes — compile-time, not runtime | [ARM 13.3](https://www.ada-auth.org/standards/22rm/html/rm-13-3.html) |
| | | GNAT | `System.Address'Size`, `System.Word_Size` | `Positive` | GNAT implementation of standard attributes | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| | | GCC | `config.guess` | `String` (target triple) | Uses `uname -m` → machine hardware, produces target triple | [config.guess](https://github.com/gcc-mirror/gcc/blob/master/config.guess) |
| | Windows | Alire | `Alire_Host_Arch` constant | Enum `Architectures` | `System.Word_Size` (32 or 64 bits) | [alire-platforms-common.adb](https://github.com/alire-project/alire/blob/master/src/alire/alire-platforms-common.adb) |
| | | Rust sysinfo | `System::cpu_arch()` | `String` | `GetSystemInfo()` → `wProcessorArchitecture` | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |
| | | psutil | *(internal)* C extensions | `int` / `str` | `_psutil` C module — platform-specific arch detection | [_psutil_windows.c](https://github.com/giampaolo/psutil/blob/master/psutil/_psutil_windows.c) |
| | | Cargo | *(via rustc)* host triplet `<arch>` field | `String` | Reads `rustc -vV` output — host triplet | [rustc.rs](https://github.com/rust-lang/cargo/blob/master/src/util/rustc.rs) |
| | | OPAM | `arch` variable | `string` (OCaml) | `OpamStubs.getArchitecture()` — returns enum mapped to string | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| | | Ada (norme) | `System.Address'Size`, `System.Word_Size` | `Positive` | Standard attributes — compile-time, not runtime | [ARM 13.3](https://www.ada-auth.org/standards/22rm/html/rm-13-3.html) |
| | | GNAT | `System.Address'Size`, `System.Word_Size` | `Positive` | GNAT implementation of standard attributes | [s-system.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-system.ads) |
| | | GCC | `config.guess` | `String` (target triple) | Uses Windows heuristics, produces target triple | [config.guess](https://github.com/gcc-mirror/gcc/blob/master/config.guess) |
| `Host_Distro` | Linux | Alire | `Alire_Host_Distro` constant | Enum `Distributions` | Read `/etc/os-release` via `cat`, parse `id` then `id_like` with regex | [alire-platforms-current__linux.adb](https://github.com/alire-project/alire/blob/master/src/alire/os_linux/alire-platforms-current__linux.adb) |
| | | Rust sysinfo | `System::distribution_id()` | `String` | Read `/etc/os-release` — `ID` key | [linux/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/unix/linux/system.rs) |
| | | OPAM | `os-distribution` variable | `string` (OCaml) | Read `/etc/os-release` — `ID` key, fallback `lsb_release -i -s`, fallback `/etc/redhat-release` etc. | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| | | Ada (norme) | *(not in standard)* | — | No standard Ada way to get Linux distribution | — |
| | | GNAT | *(not in GNAT.OS_Lib)* | — | No GNAT-provided function for distro detection | — |
| | Windows | Rust sysinfo | `System::distribution_id()` | `String` | `std::env::consts::OS` (Rust constant) | [windows/system.rs](https://github.com/GuillaumeGomez/sysinfo/blob/master/src/windows/system.rs) |
| | | OPAM | `os-distribution` variable | `string` (OCaml) | Detects Msys2/Cygwin via `cygpath.exe` | [opamSysPoll.ml](https://github.com/ocaml/opam/blob/master/src/state/opamSysPoll.ml) |
| | | Ada (norme) | *(not in standard)* | — | No standard Ada way to get Windows edition | — |
| | | GNAT | *(not in GNAT.OS_Lib)* | — | No GNAT-provided function for Windows edition | — |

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

### GCC

**Platform detection:** `config.guess` / `config.sub` — autoconf scripts at
repo root. Use `uname` commands to detect host platform and produce a
target triple.

**`uname` commands used in `config.guess`:**

| Command | Returns |
|---|---|
| `uname -m` | Machine hardware name (architecture) |
| `uname -s` | Kernel name (OS) |
| `uname -r` | Kernel release |
| `uname -v` | Kernel version |
| `uname -p` | Processor |
| `uname -X` | Extended system info (Systron/Sun) |

**Output:** target triple in format `<arch>-<vendor>-<os>-<abi>`.

**Online:** https://github.com/gcc-mirror/gcc — [config.guess](https://github.com/gcc-mirror/gcc/blob/master/config.guess)

### GNAT

**Platform-specific specs:** `system-*.ads` files in `gcc/ada/libgnat/`
(e.g. `system-linux-x86.ads`, `system-darwin-arm.ads`). Each file defines
Ada constants for a specific target, selected at compile time by GCC.

**Key constants:**
- `System.Name` — enum with single value (e.g. `SYSTEM_NAME_GNAT`)
- `Storage_Unit`, `Word_Size`, `Max_Int`, etc.

**`GNAT.OS_Lib`** (`System.OS_Lib`, `g-os_lib.ads` / `s-os_lib.ads`):
- `Getenv` (returns `String_Access`), file operations, time/date
- **No `uname` equivalent** — requires C binding via `Interfaces.C`

**Return types:** `String` for names, `Positive` for sizes. No enums for
OS/arch at runtime.

**Online:**
- [system-linux-x86.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/system-linux-x86.ads)
- [g-os_lib.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/g-os_lib.ads)
- [s-os_lib.ads](https://github.com/gcc-mirror/gcc/blob/master/gcc/ada/libgnat/s-os_lib.ads)
- [GNAT Reference Manual](https://docs.adacore.com/gnat_rm-docs/html/gnat_rm/gnat_rm/implementation_defined_attributes.html)

---

## Key insight

Alire detects these values at **build time**, not at runtime of the library.
This confirms the S001 rule: Alire constants are build-time facts, never
runtime facts.
