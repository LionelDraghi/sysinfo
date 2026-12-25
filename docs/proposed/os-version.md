# F005 — OS version (proposal) <!-- omit from toc -->

Source: Roadmap Phase A item « Add OS versions and distribution detection »;
feature discussion of 2026-12-25.

## Contents <!-- omit from toc -->
- [Need](#need)
- [Intended outcome](#intended-outcome)
- [Scope](#scope)
- [Non-goals](#non-goals)
- [Acceptance criteria](#acceptance-criteria)
- [Specification](#specification)
- [Executable scenarios](#executable-scenarios)
  - [Scenario: OS version option](#scenario-os-version-option)
  - [Scenario: Default display](#scenario-default-display)
- [Verification beyond bbt](#verification-beyond-bbt)
- [Design implications](#design-implications)
- [Open questions](#open-questions)
- [Finalization target](#finalization-target)

## Need

The library exposes the OS family ([F001](../features/F001.md)) and the
kernel release ([F004](../features/F004.md)), but not the OS product version.
Users need to know whether they run Ubuntu 22.04, macOS 14.5 or Windows 11,
which is distinct from the kernel release (Darwin 23.5.0, NT 10.0.x).

## Intended outcome

`Sysinfo.OS_Version` returns the OS product version of the actual execution
environment at runtime, or `"Unknown"` when the information is unavailable.

## Scope

- One new primitive `Sysinfo.OS_Version return String` in the root package.
- Backends: posix (Linux), macos, windows, unknown.
- Diagnostic driver: `--os_version` option and `OS version:` default line.
- Verification: unit failure paths, native oracle checks, bbt scenarios (F003).

## Non-goals

- Distribution detection (`ID`, `ID_LIKE`): stays in the Phase A roadmap item
  and will be specified separately.
- Version format unification or enumeration mapping: OS-provided strings are
  preserved verbatim (S003).
- Windows `DisplayVersion` (22H2) and edition details: later primitives if a
  consumer needs them.
- A second Windows primitive with the numeric NT version: rejected, it does
  not distinguish Windows 10 from 11 and duplicates `Kernel_Release`.

## Acceptance criteria

- `OS_Version` returns the runtime product version on Linux, macOS and
  Windows, and `"Unknown"` on unsupported targets or query failure.
- The result is distinct from `Kernel_Release` on macOS and Windows.
- Native oracle checks compare against `/etc/os-release`, `sw_vers` and the
  Windows registry/CIM respectively.
- The project Ada 95 constraint is respected (AGENTS.md).
- `make check` passes with the new bbt scenarios.

## Specification

`Sysinfo.OS_Version` returns a `String` containing the OS product version of
the actual execution environment. It is queried at runtime and never returns
a value derived from Alire host configuration. It returns `"Unknown"` when the
OS does not expose the information or the query fails.

The version string is returned verbatim; no canonicalization or enumeration
mapping is applied (S003). It is distinct from `Kernel_Release`: on macOS it
is the macOS product version, not the Darwin kernel release; on Windows it is
the product name, not the NT kernel version.

| Platform | Native source | Returned value |
|---|---|---|
| Linux | `/etc/os-release` (or `/usr/lib/os-release`), key `VERSION_ID` | e.g. `22.04`, verbatim |
| macOS | `sysctlbyname("kern.osproductversion")` | e.g. `14.5`, verbatim |
| Windows | Registry `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion`: `ProductName`, with `CurrentBuildNumber >= 22000` correction replacing `Windows 10` with `Windows 11` | e.g. `Windows 11 Pro` |
| Unsupported target or query failure | — | `"Unknown"` |

Rationale for the sources:

- Linux follows the freedesktop.org `os-release` standard (S008), as Rust
  sysinfo and Alire do.
- macOS `kern.osproductversion` returns the same value as
  `sw_vers -productVersion` through a C API, avoiding a runtime subprocess
  (S004). `uname -r` on macOS is the Darwin release and stays the domain of
  `Kernel_Release` (F004).
- On Windows, `ProductName` is not updated by Microsoft on Windows 11 and
  `RtlGetVersion` returns 10.0 even there. The build-based correction
  (`CurrentBuildNumber >= 22000`) is the de facto approach used by Rust
  sysinfo and CPython. WMI `Win32_OperatingSystem.Caption` is reserved as a
  test oracle, not a library source.

## Executable scenarios

Set `SYSINFO_EXE` to the diagnostic executable built for the profile under
test, as in [F003](../features/F003.md).

### Scenario: OS version option

- When I run shell `$SYSINFO_EXE --os_version`
- Then there is output
- And the exit code is `0`

### Scenario: Default display

- When I run shell `$SYSINFO_EXE`
- Then the output contains `OS version:`
- And the exit code is `0`

## Verification beyond bbt

- Unit tests: applicable — failure-path tests in `backend_tests` with invalid
  C buffers, like F004.
- SPARK / proof: not applicable — SPARK analysis is disabled for this project
  (AGENTS.md).
- Other: native oracle checks in `tools/check_native.sh` (Linux `VERSION_ID`,
  macOS `sw_vers -productVersion`) and
  `tools/check_native_windows.ps1` (registry/CIM). macOS and Windows backends
  are implemented but not executed in the development environment;
  contributor test runs are planned
  ([platform_support.md](../platform_support.md)).

## Design implications

- Applies [S001](../specifications.md#s001-runtime-truth) (runtime truth),
  [S003](../specifications.md#s003-public-api-and-result-semantics) (result
  semantics, preserved version strings), [S004](../specifications.md#s004-portability-and-dependencies)
  (no runtime external executable) and [S008](../specifications.md#s008-de-facto-standards)
  (`os-release`).
- Follows the [D001](../dev/design_discussions.md#d001--runtime-facts-rather-than-build-host-facts)
  and [D002](../dev/design_discussions.md#d002--small-ada-first-and-dependency-free)
  decisions; same C adapter pattern as F001/F004.
- Subject to the project Ada 95 constraint: `pragma Import (C, ...)`, C
  imports as procedures with `out` parameters, `-gnat95` (AGENTS.md).

## Open questions

- Linux fallbacks beyond `os-release` (`lsb_release`, `/etc/*-release` files)
  are deferred; initial behavior is `"Unknown"` when `os-release` is absent.
- Distribution detection (`ID`, `ID_LIKE`) remains in the Phase A roadmap
  item and needs its own proposal.

## Finalization target

New durable feature document `docs/features/F005.md`, with updates to F003
(driver scenarios), specifications.md (feature index), roadmap.md (Phase A
checklist) and platform_support.md (support matrix).
