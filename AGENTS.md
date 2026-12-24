# Instructions for coding agents

The shared rules for Lionel's Ada projects live in the [reference
repository on GitHub](https://github.com/LionelDraghi/ada-project-template/blob/main/AGENTS.md)
and apply here in full. A local copy is available at
`../ada-project-template/AGENTS.md`.

## Project identity

- Name: `sysinfo`
- Purpose: provide reliable information about the platform on which an Ada program is running
- Primary language: Ada

## Enabled capabilities

| Capability | Enabled | Project parameter, if any |
|---|---:|---|
| bbt executable specifications | no | No scenarios or runner yet; enable with the first feature page |
| Unit tests | no | N/A |
| SPARK analysis | no | N/A |
| Formal proof | no | N/A |
| Static analysis / metrics | no | N/A |
| Alire release | yes | Crate name `sysinfo` |
| Platform packages | yes | Linux, macOS and Windows first class; BSD incremental |

## Project commands

- Build: `make build`
- Quick validation: `alr --non-interactive build --validation`
- Full validation: `make check` (currently the validation build only; no test suite yet)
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

- This is the initial library scaffold. bbt and unit-test capabilities are
  disabled until the first feature page and its test runner exist. In this
  state, `make check` performs the validation build and reports that no test
  runner is configured; it is not a claim that tests passed.
- The main crate is a library. The `tests` subcrate provides the diagnostic
  executable `sysinfo`; bbt and unit-test runners remain disabled.
