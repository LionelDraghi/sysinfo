# sysinfo <!-- omit from toc -->

[![Made with Ada](https://img.shields.io/badge/-inside-blue?logo=ada&logoColor=white&labelColor=grey&logoSize=auto&style=flat-square)](https://ada-lang.io/)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg?style=flat-square)](https://opensource.org/licenses/Apache-2.0)

The `sysinfo` crate provides the Ada library `Sysinfo` and the `sysinfo`
diagnostic utility. Already available, the library reports real information
about the platform on which a program is actually running, determined at
runtime: OS family, OS version, kernel release, distribution identification,
process architecture, native architecture and address size. Later releases
may add CPU count and model, memory, filesystems, networks and process
inventory; see the
[roadmap](docs/roadmap.md). The library is intended for general-purpose Ada
applications, including test runners, diagnostic tools and portable
command-line utilities.

The library and driver target **Ada 95** and use no GNAT-specific packages,
with the goal of building with as many Ada compilers as possible. This
compatibility target is **not yet tested** on compilers other than GNAT.

The Rust [sysinfo project](https://github.com/GuillaumeGomez/sysinfo), its
[API documentation](https://docs.rs/sysinfo/latest/sysinfo/) and Python
[psutil](https://github.com/giampaolo/psutil) are references for feature
discovery and platform-specific implementation approaches; API compatibility,
feature parity and a direct port are not goals.

## Documentation

- [Roadmap](docs/roadmap.md) — development plan and v0.1 scope
- [Platform support](docs/platform_support.md) — feature support matrix
- [Specifications](docs/specifications.md) — API semantics and conventions

## Project principles

- **Runtime truth.** The library distinguishes itself by reporting real
  information about the platform, determined at runtime for the most part,
  not at compile time: it describes the environment in which the program
  runs, never the build host.

The full list of principles lives in
[docs/dev/principles.md](docs/dev/principles.md).

## How to get it

Build from source:

```sh
alr --non-interactive build --validation
```

Build and run the diagnostic driver (see [docs/README.md](docs/README.md)
for details):

```sh
alr -C tests build --validation --profiles=sysinfo=validation
alr -C tests run --skip-build sysinfo
```

## Build and test

```sh
make build   # validation build
make check   # validation build; full test suite
make release # clean release build; full test replay
```

## How to contribute

The verification suite can be run on any platform, including your own, and
the results are taken into account in the
[platform support matrix](docs/platform_support.md). The same suite runs in
CI on Linux, macOS and Windows.

The simplest way to report your platform is to run the full release
validation and share the evidence it writes under `docs/test_runs/`:

```sh
make release
```

To produce the environment record alone, build the driver in release mode
and run the recording script from the repository root:

```sh
alr --non-interactive build --release
alr -C tests build --release --profiles=sysinfo=release
SYSINFO_EXE=tests/bin/sysinfo sh tools/record_env.sh /tmp/sysinfo-report release "platform report"
cat /tmp/sysinfo-report/environment.txt
```

Paste the `environment.txt` content in an issue or pull request so the
[tested-configurations table](docs/platform_support.md) can be regenerated
from it. On Windows, use `tests/bin/sysinfo.exe` and run the commands from
an MSYS shell, as in CI.

The exact contribution flow (review and integration of the evidence) is still
being defined.
