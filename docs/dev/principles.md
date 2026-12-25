# Project principles <!-- omit from toc -->

These principles guide the design and evolution of `sysinfo`. They are
maintainer-facing structural choices: behavioral contracts live in
[the specifications](../specifications.md), and structural decisions with
alternatives and status in [design discussions](design_discussions.md).

- **Small first.** A useful, reliable subset is preferable to a comprehensive
  but fragile library. New features must justify their maintenance cost.
- **Ada first.** Use standard Ada wherever possible, then GNAT facilities and
  thin bindings to native system APIs. Prefer a small C adapter only where it
  materially simplifies ABI portability.
- **Compiler independence.** Library and driver target Ada 95 and use no
  GNAT-specific packages, so they can be built with as many Ada compilers as
  possible. This is a target, not yet validated on non-GNAT compilers.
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
