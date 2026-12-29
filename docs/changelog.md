# Changelog <!-- omit from toc -->

All notable changes **from a user perspective** to this project are
documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/),
and the version numbering on [Semantic Versioning](https://semver.org/).

During development, entries accumulate under the current `-dev` version
section, dated `????-??-??` until release; the newest entry comes first.

## [0.2.0-dev] - 2026-12-29

## [0.1.1] - 2026-12-26

- [Fixed] Alire package publication.

## [0.1.0] - 2026-12-25

- [Added] Initial system information functions — `Operating_System`,
  `OS_Version`, `Distribution_Id`, `Distribution_Name`,
  `Distribution_Pretty_Name`, `Process_Architecture`, `Native_Architecture`,
  `Kernel_Release`, `Address_Size` and `Version` — on POSIX, macOS and
  Windows; unavailable values return `"Unknown"`. Details in [the feature index](specifications.md#1-feature-index).
