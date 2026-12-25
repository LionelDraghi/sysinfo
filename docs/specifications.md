# sysinfo specifications <!-- omit from toc -->

This document holds the project's cross-feature specifications and the index
of the feature pages. The feature pages own every detail; this index may
summarise, never duplicate. The identifiers are stable: a number never changes
meaning, and a removed specification is never reused.

## Contents <!-- omit from toc -->

- [1. Feature index](#1-feature-index)
- [2. Cross-feature specifications](#2-cross-feature-specifications)
  - [S001 — Runtime truth](#s001-runtime-truth)
  - [S002 — Platform model](#s002-platform-model)
  - [S003 — Public API and result semantics](#s003-public-api-and-result-semantics)
  - [S004 — Portability and dependencies](#s004-portability-and-dependencies)
  - [S005 — Read-only and on-demand operation](#s005-read-only-and-on-demand-operation)
  - [S006 — Backend selection and native bindings](#s006-backend-selection-and-native-bindings)
  - [S007 — Testing and quality](#s007-testing-and-quality)
  - [S008 — De facto standards](#s008-de-facto-standards)

## 1. Feature index

Feature pages are numbered by a stable scheme with one prefix per feature
series:

| Prefix | Meaning |
|---|---|
| `Fnnn` | System-information features |

The next free number of the series is `F007`.

| Id | Feature | Summary |
|---|---|---|
| [F001](features/F001.md) | Operating system family | Runtime OS family detection and native backends |
| [F002](features/F002.md) | Process and native architecture | Target and runtime architecture detection |
| [F003](features/F003.md) | Diagnostic executable and verification | Diagnostic CLI, unit tests, native oracles and bbt scenarios |
| [F004](features/F004.md) | Kernel release | Runtime kernel release detection and native backends |
| [F005](features/F005.md) | OS version | Runtime OS product version detection and native backends |
| [F006](features/F006.md) | Distribution | Runtime distribution identification (ID, NAME, PRETTY_NAME) |

The v0.1 feature scope is recorded in [roadmap.md, Phase A](roadmap.md#phase-a--foundation-v01).

## 2. Cross-feature specifications

### [S001] Runtime truth

Sysinfo queries MUST describe the actual execution environment of the running
process, not the machine on which the library was built. Alire host
configuration constants MUST NOT be used as runtime facts.

**Source priority** (by order of preference, most preferred first):

1. **OS** — native runtime queries (`uname`, `sysctl`, `/proc`, native APIs)
2. **Runtime Ada** — Ada attributes, `System` package, compiler predefined values
3. **Alire** — build-time configuration constants (fallback only, never as
   runtime facts)
4. **glib or other third-party libraries** — last resort, must be documented

Under WSL, the execution OS is Linux. Under Rosetta or WOW64, the process
architecture and the native architecture MUST be distinguished when the OS
exposes both. In a VM or container, the library MUST NOT claim visibility of
the physical host. Every metric MUST be documented as describing the process,
guest, container or OS-visible system, as applicable.

### [S002] Platform model

Three independent notions MUST be represented:

| Concept | Meaning | Source |
|---|---|---|
| Runtime OS and architecture | Environment visible to the running process | Native runtime queries |
| Process architecture | ABI of the running executable | Compiler target and process properties |
| Compiler target triplet | Build target of the compiler used for the library | Target compiler, e.g. `gcc -dumpmachine` |

The target triplet is optional build metadata, not a substitute for runtime
detection. If implemented, it MUST be captured from the actual target compiler
without requiring GCC at runtime. Cross-compilation MUST NOT accidentally
select the host compiler.

### [S003] Public API and result semantics

Start with a small root package and simple query functions. Introduce child
packages only when the API grows enough to warrant them. Query functions
return OS-provided strings verbatim; no enumeration type is used for query
results. String results are capped at 255 characters: a longer native value
is returned with an explicit error message prefix followed by the beginning
of the value. The following interface matches the current API and is not
frozen:

```ada
package Sysinfo is
   function Operating_System return String;
   function OS_Version return String;
   function Kernel_Release return String;
   function Distribution_Id return String;
   function Distribution_Name return String;
   function Distribution_Pretty_Name return String;
   function Process_Architecture return String;
   function Native_Architecture return String;
   function Address_Size return Positive;
   function Version return String;
   -- Additional queries for CPU count and memory.
end Sysinfo;
```

Before freezing the interface:

- Define a compact result/status convention for optional queries: available,
  unsupported, unavailable, permission denied, or query failed. Avoid sentinel
  numeric values. Callers MUST NOT need to catch exceptions for ordinary
  absence of information.
- Use explicit units: bytes for memory, bits for address width, seconds for
  uptime, and MHz or Hz with an unambiguous name for frequency. Final names
  such as `Address_Size_In_Bits` are preferred over ambiguous names.
- Preserve OS-provided version and model strings instead of forcing incompatible
  version formats into a common version parser.
- Keep individual queries cheap and independent. Add a snapshot record only if
  there is a concrete use case.
- Document thread safety and ownership. Copy native strings into Ada-managed
  values; release OS resources promptly.

### [S004] Portability and dependencies

Use standard Ada wherever possible, then GNAT facilities and thin bindings to
native system APIs. A small C adapter is permitted only where it materially
simplifies ABI portability and must be documented. The baseline has no
third-party library dependencies, no Rust/Cargo runtime dependency, no external
system-information library and no mandatory external executable.

Keep platform-specific types, constants and ABI details private. Windows,
Linux and macOS are first-class targets; BSD support is incremental. Provide a
fallback backend for unsupported hosted targets where feasible.

If code is adapted from the MIT-licensed Rust project, retain applicable
copyright and license notices and record provenance.

### [S005] Read-only and on-demand operation

The initial scope is observation, not process control, system configuration or
administration. The initial release MUST NOT start background threads, poll,
perform heavyweight initialization or maintain a global mutable cache.

### [S006] Backend selection and native bindings

Select exactly one platform backend at build time using GPRbuild and actual
compiler-target information, not Alire host facts. Alire remains the packaging
and build entry point. Keep platform-specific source selection explicit and
testable.

Use the [candidate native mechanisms](platform_support.md) as implementation
input, not as claims of support. Verify every translated assumption against
official OS documentation. Use POSIX code sharing only where interfaces and
semantics genuinely match. Do not assume that Linux, macOS and BSD share binary
layouts for C structures. Bind using `Interfaces.C`; use a small C adapter or
generated binding for platform-specific layouts where safer than hand-written
representation clauses.

### [S007] Testing and quality

Use Ada unit and integration tests with no mandatory third-party test framework
in the library. A small CLI example is useful for black-box tests, but is not
the primary product. BBT may consume the library and optionally be used as a
development-time black-box test tool, but MUST NOT become a library dependency
or prerequisite for ordinary consumers.

Test native execution on Linux, macOS and Windows; target both x86-64 and
AArch64 where runners/toolchains permit. Add BSD runners when support is
claimed. Verify values against independent native tools or APIs. External tools
may be test or development dependencies, never runtime dependencies of the
library.

Use deterministic fixtures for Linux text parsers; cover missing files,
malformed input, unknown architectures and unavailable metrics. Assert
invariants rather than machine-specific constants: positive CPU count, nonzero
total memory when available, and sensible address width. Validate cross-build
target selection separately from runtime detection. Test emulation cases where
practical; label untested cases explicitly.

Maintain a support matrix per feature and platform: tested, implemented but
untested, unsupported, or not yet implemented. Check clean builds, resource
cleanup, and absence of unintended linked third-party libraries before release.
The standard Ada CPU count is the starting point; test and document affinity,
CPU quotas and OS/runtime semantics rather than promising container-aware counts
without evidence.

### [S008] De facto standards

When querying system information, sysinfo MUST respect the following de facto
standards where applicable:

| Standard | Scope | Requirement |
|---|---|---|
| **freedesktop.org `os-release`** | Linux distribution | MUST read `/etc/os-release` (or `/usr/lib/os-release`) and parse the `ID`, `NAME`, `PRETTY_NAME`, `VERSION_ID` and `ID_LIKE` keys, as defined by the [freedesktop.org os-release specification](https://www.freedesktop.org/software/systemd/man/latest/os-release.html). |
| **`uname -m`** | Machine architecture (Unix) | MUST use `uname -m` output as the source for CPU architecture on Unix-like systems. Map values to internal enums as needed. |
| **Target Triple (GNU/LLVM)** | OS + Arch + ABI | OPTIONAL. If a target triplet is exposed, MUST follow the `<arch>-<vendor>-<os>-<abi>` format. Not required for v0.1. |

For example, with the following `/etc/os-release` content:

```text
ID=ubuntu
NAME="Ubuntu"
PRETTY_NAME="Ubuntu 22.04.3 LTS"
VERSION_ID="22.04"
ID_LIKE=debian
```

the distribution queries return `Distribution_Id` → `ubuntu`,
`Distribution_Name` → `Ubuntu` and `Distribution_Pretty_Name` →
`Ubuntu 22.04.3 LTS`, while `OS_Version` returns `22.04`.

**Distribution detection priority** (for Linux and older Unix systems):

1. `/etc/os-release` or `/usr/lib/os-release` — freedesktop.org standard
2. `lsb_release -i -s` — LSB (legacy, still useful for older systems)
3. `/etc/redhat-release`, `/etc/centos-release`, `/etc/gentoo-release`, `/etc/issue` — distribution-specific files

**Non-Linux Unix systems:**

| OS | Version source | Notes |
|---|---|---|
| FreeBSD | `/etc/os-release` (yes, since FreeBSD 13), `freebsd-version` | Symlink to `/var/run/os-release`. `uname -a` for kernel. |
| OpenBSD | `uname -a`, `sysctl kern.version` | No `/etc/os-release` or `/etc/release` by default. |
| NetBSD | `uname -a`, `sysctl kern.version` | No `/etc/os-release` or `/etc/release` by default. |
| DragonFly BSD | `uname -a` | No `/etc/os-release` or `/etc/release` by default. |
| Solaris / SunOS | `/etc/release` (product version), `uname -a` (kernel) | No `os-release`. `showrev -a` for patches. |
| AIX | `oslevel`, `oslevel -r` | No `/etc/release`. `uname -a` for kernel. No `os-release`. |

These standards are reference points for interoperability. They do not
constrain the internal representation (enums vs strings) of sysinfo's public
API.
