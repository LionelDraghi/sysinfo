# Changelog <!-- omit from toc -->

All notable changes **from a user perspective** to this project are
documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/),
and the version numbering on [Semantic Versioning](https://semver.org/).

During development, entries accumulate under the current `-dev` version
section, dated `????-??-??` until release; the newest entry comes first.

## [0.1.0-dev] - 2026-12-22

- [Changed] `Operating_System`, `Process_Architecture` and `Native_Architecture` return strings; unavailable values use `"Unknown"`; see [F001](features/F001.md) and [F002](features/F002.md).
- [Changed] `Native_Architecture` now returns the native OS string; see [F002](features/F002.md).
- [Added] Diagnostic subcrate `sysinfodriver` providing the `sysinfo` executable; see [tests/alire.toml](../tests/alire.toml).
- [Added] Process and native architecture detection; see [F002](features/F002.md).
- [Added] Runtime OS family detection with native backends; see [F001](features/F001.md).
- [Added] Initial Alire library skeleton and manifesto-derived documentation.
