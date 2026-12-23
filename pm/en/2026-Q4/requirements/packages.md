# Packages

What the shell offers to apps that are built on it as packages.

Goal of all requirements here:
[app shell architecture](../goals/app-shell-architecture.md).

## req-pack-001: The shell is available as packages

- Status: accepted
- Priority: must
- Statement: The shell is available as packages, and its core runs without
  Flutter
- Why: decided by Gabriel on 2026-12-23, a second app will run on the shell
- Acceptance:
  - the prototype runs on the packages and keeps only its demo
  - no package below `gg_shell` depends on Flutter

## req-pack-002: The frame can be replaced

- Status: accepted
- Priority: must
- Statement: An app can replace the frame of the shell and keep its controls
- Why: decided by Gabriel on 2026-12-23, a second app will run on the shell
- Acceptance:
  - a test runs a shell with another frame and the ready-made controls

## req-pack-003: Colors and type can be set

- Status: accepted
- Priority: must
- Statement: An app can set the colors and the type of the shell
- Why: decided by Gabriel on 2026-12-23, a second app will run on the shell
- Acceptance:
  - a test sets other colors and another type
  - without any setting the shell looks as before

## req-pack-004: What is behind a place can show through

- Status: accepted
- Priority: must
- Statement: A place can let what is behind it show through and be touched. By
  default it does not
- Why: decided by Gabriel on 2026-12-23, a second app will run on the shell
- Acceptance:
  - a test touches what is behind a place that allows it
  - behind any other place the same touch has no effect

## req-pack-005: Several shells in one process

- Status: accepted
- Priority: must
- Statement: Several shells run in one process without touching each other
- Why: decided by Gabriel on 2026-12-23, a second app will run on the shell
- Acceptance:
  - a test runs two shells in one parent scope, and navigating in one leaves
    the other alone

## req-pack-006: A shell as a view

- Status: accepted
- Priority: must
- Statement: A shell runs as a view inside another app, without taking the
  address of the platform or the window
- Why: decided by Gabriel on 2026-12-23, a second app will run on the shell
- Acceptance:
  - a test shows a shell inside an app of its own, and the address of the
    platform stays the same

## req-pack-007: Icons of a package

- Status: accepted
- Priority: must
- Statement: A package can bring icons of its own, SVG included
- Why: decided by Gabriel on 2026-12-23, a second app will run on the shell
- Acceptance:
  - a test shows an SVG icon that a module has registered

## req-pack-008: Texts in any language

- Status: accepted
- Priority: must
- Statement: The texts of an app and of the shell can be in any language
- Why: decided by Gabriel on 2026-12-23, a second app will run on the shell
- Acceptance:
  - a test shows a text, and an answer of the shell, in a language the shell
    does not ship
