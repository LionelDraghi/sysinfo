# Instructions for coding agents

The shared rules for Lionel's Ada projects live in the [reference
repository on GitHub](https://github.com/LionelDraghi/ada-project-template/blob/main/AGENTS.md)
and apply here in full. A local copy is available at
`../ada-project-template/AGENTS.md`.

## Project identity

- Name: `sysinfo`
- Purpose: provide reliable information about the platform on which an Ada program is running
- Primary language: Ada
- Ada standard: library and driver target **Ada 95** (GNAT `-gnat95` in the
  GPR files); avoid post-Ada95 constructs. The C interop (`Interfaces.C`)
  sets the practical floor — strict Ada 83 is not reachable.

## Enabled capabilities

| Capability | Enabled | Project parameter, if any |
|---|---:|---|
| bbt executable specifications | yes | `docs/features/F003.md`; run by `make check` |
| Unit tests | yes | `tests/backend_tests.adb` and `tools/test_detect_target.sh` |
| SPARK analysis | no | N/A |
| Formal proof | no | N/A |
| Static analysis / metrics | no | N/A |
| Alire release | yes | Crate name `sysinfo` |
| Platform packages | yes | Linux, macOS and Windows first class; BSD incremental |

## Project commands

- Build: `make build`
- Quick validation: `alr --non-interactive build --validation`
- Full validation: `make check` (validation build, unit tests, native oracle and bbt scenarios)
- Release replay: `make release` (clean release build and full test replay)
- Generate reports: `make doc`
- Build diagnostic: `alr -C tests build --validation --profiles=sysinfo=validation`
- Run diagnostic: `alr -C tests run --skip-build sysinfo`

## Project-specific paths or release parameters

- Shared template: `../ada-project-template/`
- User documentation: `docs/README.md`
- Maintainer documentation: `docs/dev/README.md`
- Cross-feature specifications: `docs/specifications.md`
- Platform support matrix: `docs/platform_support.md`
- Development plan: `docs/roadmap.md`

## Exceptions

- bbt scenarios are durable in `docs/features/F003.md`. bbt and native/reference
  tools are development or CI dependencies only.
- The main crate is a library. The `tests` subcrate provides the diagnostic
  executable `sysinfo` and the `backend_tests` executable; `make check` runs
  them with the mapping and native oracle tests.
