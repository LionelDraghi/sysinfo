# Design discussions <!-- omit from toc -->

This document records structural choices, alternatives, rationale, and status.
It does not duplicate behavioral specifications. An open decision may be indexed
as a concern when it blocks work or creates material risk.

| Decision | Status | Date |
|---|---|---|
| D001 — Runtime facts rather than build-host facts | Accepted | 2026-12-22 |
| D002 — Small, Ada-first and dependency-free | Accepted | 2026-12-22 |
| D003 — Build-time platform backend selection | Accepted | 2026-12-22 |

Statuses: Discussing | Accepted | Rejected | Superseded.

## D001 — Runtime facts rather than build-host facts

Status: Accepted  
Date: 2026-12-22  
Related: [S001 and S002](../specifications.md)

### Context

Alire configuration describes the build host. Sysinfo must instead describe the
environment in which the consumer program runs, including guests, containers,
WSL, Rosetta and WOW64.

### Options considered

### Option A — Use Alire host constants

- Benefits: simple and already available.
- Costs and risks: reports build facts and breaks cross-compilation and runtime
  portability.

### Option B — Query the running environment

- Benefits: truthful runtime semantics and explicit scope.
- Costs and risks: requires native APIs and careful platform backends.

### Decision

Choose option B. Compiler target triplet may be retained only as optional build
metadata.

### Rationale

Runtime correctness is a primary project principle and a release requirement.

### Consequences

Native backends and tests for target selection are required before the API is
considered complete.

## D002 — Small, Ada-first and dependency-free

Status: Accepted  
Date: 2026-12-22  
Related: [S003 through S005](../specifications.md)

### Context

A broad system inventory could introduce fragile native bindings and a large
maintenance burden. BBT and Rust sysinfo are useful references but are not
architectural constraints.

### Options considered

### Option A — Port the Rust feature catalogue

- Benefits: broad feature coverage.
- Costs and risks: incompatible API, third-party dependencies and delayed
  portability.

### Option B — Start with a small Ada API

- Benefits: reliable subset, simple integration and incremental growth.
- Costs and risks: fewer features initially; each addition needs a consumer or
  clear justification.

### Decision

Choose option B. Use standard Ada first, then GNAT and thin native bindings. A
small C adapter is allowed only for material ABI portability benefits.

### Rationale

The manifesto prioritizes correctness, portability and ease of integration over
feature count or Rust parity.

### Consequences

The public API remains illustrative until result/status semantics and units are
reviewed. No third-party runtime dependency is permitted in the baseline.

## D003 — Build-time platform backend selection

Status: Accepted  
Date: 2026-12-22  
Related: [S006](../specifications.md) and [platform support](../platform_support.md)

### Context

Linux, macOS, Windows and BSD need different native interfaces. Alire host
facts cannot select a backend for a cross-compiled consumer.

### Options considered

### Option A — Select sources from Alire host configuration

- Benefits: simple local builds.
- Costs and risks: incorrect cross-builds and runtime/host confusion.

### Option B — Select exactly one backend with GPRbuild

- Benefits: explicit target-driven selection and a fallback for unsupported
  hosted targets.
- Costs and risks: requires target-aware project logic and backend tests.

### Decision

Choose option B. Keep platform-specific source selection explicit and testable.
The initial source layout may grow as follows, while the template documentation
layout remains authoritative:

```text
alire.toml
sysinfo.gpr
src/
  sysinfo.ads
  sysinfo.adb
  common/
  posix/
  linux/
  macos/
  windows/
  unknown/
tests/
examples/
docs/
  platform_support.md
  roadmap.md
```

### Rationale

The target compiler is the reliable build-time selector; native runtime queries
remain responsible for runtime facts.

### Consequences

Backend directories are created when their implementations are added. POSIX
sharing is allowed only where interfaces and semantics match; C layouts must
not be assumed portable.
