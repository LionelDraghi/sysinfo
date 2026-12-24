# Platform support <!-- omit from toc -->

Support matrix for `sysinfo`. Each cell gives the version from which the
feature is supported on that platform, or `—` if not yet implemented.

## Support matrix

| Feature | Linux | macOS | Windows | BSD |
|---|---|---|---|---|
| OS family | 0.1.0-dev (tested) | 0.1.0-dev (implemented, untested) | 0.1.0-dev (implemented, untested) | 0.1.0-dev (implemented, untested) |
| OS version | — | — | — | — |
| Kernel version | — | — | — | — |
| Distribution name and version | — | — | — | — |
| Process architecture and address width | 0.1.0-dev (tested) | 0.1.0-dev (implemented, untested) | 0.1.0-dev (implemented, untested) | 0.1.0-dev (implemented, untested) |
| Native architecture | 0.1.0-dev (tested) | 0.1.0-dev (implemented, untested) | 0.1.0-dev (implemented, untested) | 0.1.0-dev (implemented, untested) |
| CPUs available to the program | — | — | — | — |
| Total physical memory visible to the OS | — | — | — | — |
| CPU model and vendor | — | — | — | — |
| Compiler target triplet | — | — | — | — |

## Candidate native mechanisms

These mechanisms are to be validated during implementation. They are derived
from the manifesto and the Rust and Python implementations are only guides,
not runtime dependencies.

| Feature | Linux | macOS | Windows | BSD |
|---|---|---|---|---|
| OS/kernel | `uname` | `uname`, `sysctlbyname` | Native version APIs | `uname` |
| Distribution / product version | `/etc/os-release` | `kern.osproductversion` via `sysctlbyname` | Version APIs | OS-specific |
| Architecture | `uname`, ABI metadata | `sysctlbyname`, ABI metadata | `IsWow64Process2`, `GetNativeSystemInfo` | `uname`, ABI metadata |
| CPU count available to process | `System.Multiprocessors.Number_Of_CPUs` | Same | Same | Same |
| CPU model | `/proc/cpuinfo` | `sysctlbyname` | Native registry or processor APIs | `sysctl` |
| Memory | `sysconf`, `/proc/meminfo` | `sysctlbyname` | `GlobalMemoryStatusEx` | `sysctl` |

## Validation notes

- The standard Ada CPU count is the starting point. Affinity, CPU quotas and
  OS/runtime semantics must be tested and documented before making promises
  about containers.
- Do not assume that Linux, macOS and BSD share binary layouts for C structures.
  Use `Interfaces.C` and, where safer, a small C adapter or generated binding.
- Under WSL, report Linux as the execution OS. Under Rosetta or WOW64,
  distinguish process and native architecture when exposed. In a VM or
  container, do not claim visibility of the physical host.
- Missing information is not an error in the entire library. Unsupported or
  unavailable values MUST be explicit, never fabricated or reported as zero.
- The verification suite in [F003](features/F003.md) passed `make check` and
  `make release` on Linux x86_64 in the validation and release profiles. Native
  oracle scripts cover POSIX, macOS and Windows, but only Linux has been
  executed; the other platform cells remain untested.
