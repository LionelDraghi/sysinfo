# docs — the user-facing documentation <!-- omit from toc -->

This directory holds what the users need to know about `sysinfo`: the
roadmap, the platform model, the specifications, and the executable
documentation. It is not maintainer-facing documentation: that lives in
[`docs/dev/`](dev/) — the two indexes point to each other, so if you got
lost, follow that way.

## Diagnostic executable

The `tests` subcrate provides the `sysinfo` executable:

```sh
alr -C tests build --validation --profiles=sysinfo=validation
alr -C tests run --skip-build sysinfo
alr -C tests run --skip-build sysinfo --args="--OS"
```

Run the complete validation suite with `make check`. Generated results are
written under `docs/tests_results/<platform>/<profile>/`.

## In this directory

| File | Role |
|---|---|
| [roadmap.md](roadmap.md) | the prioritised development plan and the v0.1 scope |
| [platform_support.md](platform_support.md) | platform model, candidate native APIs and support matrix |
| [specifications.md](specifications.md) | cross-feature specifications and the feature index |
| [features/](features/) | the feature pages: the executable documentation, exercised by their bbt scenarios |
| [proposed/](proposed/) | candidate changes awaiting implementation or integration |
| [tests_results/](tests_results/) | the test results and badges, generated and committed |
| [changelog.md](changelog.md) | notable changes from a user perspective, newest first |
| [references.md](references.md) | external references: reference implementations, standards and tooling documentation |

The shared rules — responsibilities, naming conventions, proposal
lifecycle, changelog conventions — live in the reference repository,
[`documentation_structure.md`](https://github.com/LionelDraghi/ada-project-template/blob/main/documentation_structure.md),
and apply here in full.
