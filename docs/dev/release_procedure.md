# Release parameters <!-- omit from toc -->

The common release procedure lives in the reference repository,
[release_procedure.md](https://github.com/LionelDraghi/ada-project-template/blob/main/release_procedure.md),
and applies in full. This file provides the parameter values and the
project-specific additions; read both documents together.

| Parameter | Value |
|---|---|
| Changelog file | `docs/changelog.md` |
| Validation command | `make check` |
| Release chain | `make release` (clean, release build, full test replay when a test runner exists) |
| Remote | `origin` |
| Release branch | `main` |
| Required CI checks | None yet |

## Project-specific additions

- No release, tag or Alire publication without the owner's explicit consent
  after reviewing the diffs.
- Recheck crate-name availability and update the support matrix before the
  first release.
- Check the roadmap item « Validate and publish the first Alire release »
  only after `alr publish` succeeds, in the return-to-development-mode
  commit (step 10 of the shared procedure); update the support matrix
  version mentions with the release version bump (step 3).
- The initial scaffold has no test runner; a release requires the test and
  diagnostic-example work from Phase A to be completed first.
