# sysinfo <!-- omit from toc -->

[![Made with Ada](https://img.shields.io/badge/-inside-blue?logo=ada&logoColor=white&labelColor=grey&logoSize=auto&style=flat-square)](https://ada-lang.io/)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg?style=flat-square)](https://opensource.org/licenses/Apache-2.0)

Sysinfo is a small, standalone Ada library providing information about the
platform on which a program is actually running. It can report CPU, memory,
disk, network, and process information. It is intended for general-
purpose Ada applications, including test runners, diagnostic tools and
portable command-line utilities.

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

- **Small first.** A useful, reliable subset is preferable to a comprehensive
  but fragile library. New features must justify their maintenance cost.
- **Ada first.** Use standard Ada wherever possible, then GNAT facilities and
  thin bindings to native system APIs. Prefer a small C adapter only where it
  materially simplifies ABI portability.
- **No third-party library dependencies.** The baseline relies only on the Ada
  runtime and native OS facilities. No Rust, Cargo, external system-information
  library or mandatory external executable. A build-time C compiler is
  acceptable if needed and documented.
- **Runtime truth.** Report the actual execution environment, not the machine on
  which the library was built. Alire host configuration constants must not be
  used as runtime facts.
- **Explicit semantics.** Distinguish native machine architecture, process
  architecture, compiler target, logical processors visible to the OS and CPUs
  available to the process. Do not conflate physical hardware with what a guest
  or container can observe.
- **Portable public API.** Keep platform-specific types, constants and ABI
  details private. Windows, Linux and macOS are first-class targets; BSD support
  is incremental.
- **Honest partial support.** Missing information is not an error in the entire
  library. Never substitute fabricated values or present an unsupported query as
  zero.
- **Read-only by design.** The initial scope is observation, not process control,
  system configuration or administration.
- **On demand.** No background threads, polling, heavyweight initialization or
  global mutable cache in the initial release.

Success is measured by portability, correctness, clear semantics and ease of
integration, not by the number of features implemented.

## How to get it

The crate is not published yet. `alr search --crates sysinfo` returned no hit on
2026-12-22; this is not a reservation of the name, so recheck it before release.
Once published, consumers will be able to use `alr with sysinfo`.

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

## Licence

Apache-2.0.

## References

- [Rust sysinfo repository](https://github.com/GuillaumeGomez/sysinfo) — reference
  implementation and feature roadmap.
- [Rust sysinfo API](https://docs.rs/sysinfo/latest/sysinfo/) — public feature
  catalogue.
- [Rust platform implementations](https://github.com/GuillaumeGomez/sysinfo/tree/main/src) —
  native API exploration.
- [Python psutil](https://github.com/giampaolo/psutil) — reference
  implementation for process and system utilities in Python.
- [Ada Reference Manual D.16](http://www.ada-auth.org/standards/22rm/html/rm-D-16.html) —
  standard CPU count semantics.
- [GNAT User’s Guide](https://gcc.gnu.org/onlinedocs/gnat_ugn/index.html) —
  mixed-language builds and platform-specific implementation mechanisms.
- [Alire documentation](https://alire.ada.dev/docs/) — crate packaging and
  platform-specific build configuration.
