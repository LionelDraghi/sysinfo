# sysinfo <!-- omit from toc -->

[![Made with Ada](https://img.shields.io/badge/-inside-blue?logo=ada&logoColor=white&labelColor=grey&logoSize=auto&style=flat-square)](https://ada-lang.io/)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg?style=flat-square)](https://opensource.org/licenses/Apache-2.0)

The `sysinfo` crate provides the Ada library `Sysinfo` and the `sysinfo`
diagnostic utility. Already available, the library reports real information
about the platform on which a program is actually running, determined at
runtime: OS family, process architecture, native architecture and address
size. Later releases may add OS and kernel versions, distribution, CPU count
and model, memory, filesystems, networks and process inventory; see the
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

## Build and test

```sh
make build   # validation build
make check   # validation build; no test runner is configured yet
make release # clean release build; test replay is not applicable yet
```

See [AGENTS.md](AGENTS.md) for the initial-scaffold exceptions.

## How to contribute

The verification suite can be run on any platform, including your own, and
the results are taken into account in the
[platform support matrix](docs/platform_support.md). The same suite runs in
CI on Linux, macOS and Windows.

1. Run the full validation on your platform: `make release`.
2. The run evidence is written under `docs/test_runs/<platform>/` and
   `docs/tests_results/<platform>/release/`.
3. Share that evidence (commit or pull request) so the tested-configurations
   table can be regenerated from it.

The exact contribution flow (review and integration of the evidence) is still
being defined.
