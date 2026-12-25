# Development workflow <!-- omit from toc -->

This project follows the shared lifecycle — Explore, Propose,
Implement, Refactor, Finalize, Release — defined in the reference
repository's [lifecycle.md](https://github.com/LionelDraghi/ada-project-template/blob/main/lifecycle.md).
Read it before any work; this file only records what is specific to
this project.

## Project conventions

- Quick validation: `alr --non-interactive build --validation`
- Full validation: `make check` (validation build, unit tests, native oracle
  checks and bbt scenarios)
- Release replay: `make release` (clean release build and full test replay)
- Domain rules the agent must know: [specifications.md](../specifications.md),
  [platform_support.md](../platform_support.md), and
  [design_discussions.md](design_discussions.md)

## CI and test evidence

`.github/workflows/native-tests.yml` runs `make release` on Ubuntu, Windows
and macOS. Each successful job uploads `docs/test_runs/` and
`docs/tests_results/`; the aggregate job regenerates the `TESTED-CONFIGS`
block in an artifact for owner review. It never commits, pushes or opens a
PR automatically. Add ARM64 and BSD runners to the matrix when available.
Release metadata feeds the public tested-configurations table; validation
runs remain internal. The Makefile regenerates missing Alire configuration
after `make clean`.

## Changelog

For every functional change, add under the current `-dev` version
section of `docs/changelog.md` a one-line entry, from the user
perspective, tagged `[Added]`, `[Changed]` or `[Fixed]`, and
referencing the relevant feature file or issue; the newest entry comes
first. The changelog is for users: it does not record internal
refactoring or dev-only changes.

## Conditional readings

- To plan the next phase, read [roadmap.md](../roadmap.md).
- To review or freeze the public API, read [S003](../specifications.md#s003-public-api-and-result-semantics)
  and [D002](design_discussions.md#d002--small-ada-first-and-dependency-free).
- To implement a platform backend, read [S006](../specifications.md#s006-backend-selection-and-native-bindings)
  and [platform_support.md](../platform_support.md).
- To prepare or run a release, read [release_procedure.md](release_procedure.md)
  and the common procedure in the reference repository.
- To write, convert or debug bbt scenarios: load the bbt skill before editing
  executable scenarios.
