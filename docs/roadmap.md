# Roadmap <!-- omit from toc -->

This is the development plan derived from the sysinfo manifesto. Each phase
is independently releasable.

The Alire crate name was checked on 2026-12-22 with no search hit; this does
not reserve the name. The initial license is Apache-2.0.

| Priority | Phase | Outcome | Status |
|---|---|---|---|
| P1 | A — Foundation | Portable crate and build skeleton | Implementing |
| P1 | B — Identification and basic resources | v0.1 runtime information API | Planned |
| P2 | C — Portability and descriptive enrichment | BSD and richer system description | Planned |
| P2 | D — Resource inventory | Filesystems, networks and optional process inventory | Planned |
| P3 | E — Monitoring | Optional sampling and sensors | Not committed |

## Phase A — Foundation

- [x] Check availability of the `sysinfo` crate name and select project
  license. No Alire index hit was found on 2026-12-22; Apache-2.0 was selected.
  Recheck the name before publishing.
- [x] Create independent repository, Alire manifest and GPR project. The
  manifest and GPR skeleton exist; git repository initialized.
- [x] Define runtime semantics, result/status conventions and platform
  selection mechanism. See [specifications.md](specifications.md). Basic API
  (OS_Kind, Architecture_Kind, query functions) declared in src/sysinfo.ads.
- [ ] Establish minimal Linux, macOS and Windows CI builds.
- [ ] Restore the Alire bbt package in development and CI when bbt 7.0 is
  released; until then, use the 0.7.0-dev development line.
- [x] Add a small diagnostic example and unsupported-platform backend.
- [x] Add deterministic, native-oracle and bbt test suites; see
  [F003](features/F003.md).

**Exit criterion:** the same public Ada API builds and runs on all three
primary OSes without third-party dependencies.

## Phase B — Identification and basic resources (v0.1)

The first release deliberately focuses on identification and basic
characteristics. If a field delays portability or reliability, defer it
explicitly.

| Information | Release requirement |
|---|---|
| OS family (Windows, Linux, macOS) | Required on all three |
| OS version | Required on all three |
| Kernel version | Where meaningful and available |
| Linux distribution name and version | Where available |
| Process architecture and address width | Required on all three |
| Native architecture | Required when supported by native APIs; explicit unknown otherwise |
| Number of CPUs available to the program | Required on all three |
| Total physical memory visible to the OS | Required on all three, with scope documented |
| CPU model and vendor | Optional for v0.1; best effort |
| Compiler target triplet | Optional build metadata |

- [x] Implement OS family detection; see [F001](features/F001.md).
- [x] Implement process and native architecture; see [F002](features/F002.md).
- [ ] Implement CPU count and basic resources.
- [ ] Add OS/kernel versions, distribution detection and total memory.
- [ ] Add CPU model/vendor and target triplet only if straightforward.
- [ ] Document per-field support, semantics, known limitations and native API
  provenance.
- [ ] Validate and publish the first Alire release.

**Exit criterion:** required fields are tested on Linux, Windows and macOS;
unsupported optional fields are explicit; a separate Ada application can
consume the crate with `alr with sysinfo` (assuming the name is available).

## Phase C — Portability and descriptive enrichment

- [ ] FreeBSD first, then NetBSD and OpenBSD according to toolchain and CI
  availability.
- [ ] Physical core count, CPU topology and capabilities (e.g. AVX2, NEON).
- [ ] Available memory, swap, hostname, uptime and boot time.
- [ ] Improve handling of emulation, containers and affinity.

## Phase D — Resource inventory

- [ ] Filesystems, mount points, disk capacity and available space.
- [ ] Network interfaces and addresses.
- [ ] Optional process inventory: PID, parent, executable and basic resource
  usage.
- [ ] GPU identification if justified by consumers.

## Phase E — Monitoring (optional, not a commitment)

- [ ] Investigate CPU usage, process CPU usage, disk and network counters.
- [ ] Introduce explicit sampling/snapshot objects if needed for delta-based
  metrics.
- [ ] Consider sensors, temperatures, motherboard and product information only
  if maintainable.

Do not introduce monitoring complexity until a real consumer needs it.
