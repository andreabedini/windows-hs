---
id: doc-4
title: Roadmap progress as of 2026-11-16
type: other
created_date: '2026-12-02T05:13:50Z'
updated_date: '2026-12-02T05:13:50Z'
---
What each step of the roadmap (decision-5) had delivered by 2026-11-16, and
what was left. Work that is still to do is tracked as backlog tasks and
drafts; this document is the record of how the project got here.

## Before the roadmap (2026-11-09 to 2026-11-10)

- The four founding decisions: generator first (decision-1), dynamic
  loading (decision-2), independence from the `Win32` package (decision-3)
  and a native metadata reader (decision-4).
- The first spike: the `winmd` reader (commit 4810b20; all 45 tables,
  references checked on load, about 0.3 s for the 24 MB file), the
  generator and runtime (9e7b1fc), and `samples/hello` calling
  `MessageBoxW` and `GetTickCount` under wine (a176bb8).
- The first order of work put COM method tables first. The maintainer
  replaced it with the order windows-rs's crates are used in (decision-5),
  and made the `Win32` package's API surface the first coverage target
  (decision-7).

## Step 1: raw bindings for all of Win32 (windows-sys)

Done. Every kind of constant is emitted (eb9c8af), unions and
explicit-layout structs have readable members (ed8de33, decision-10),
several metadata files are linked (b0b167f), and all 325 namespace modules
compile with `-Werror` (edaf1fe). 67 items are skipped on purpose: 56
variadic functions and 11 that use WinRT types. Struct layouts are checked
against the Windows SDK headers, and an unknown mismatch fails the check
(48b2f2b to 1f4b0bc, decision-15). The numbers are in the coverage
measurements and layout triage documents.

## Step 2: errors (windows-result)

Done. `HRESULT` and `WindowsError` live in windows-core (61927ee,
decision-8). Wrappers check `HRESULT`s and throw the last error for `BOOL`
and handle results of `SetLastError` functions (172f093, decision-9).
`WIN32_ERROR` and `NTSTATUS` results keep their C value, as in windows-rs.

## Step 3: strings (windows-strings)

Done for UTF-16. String parameters take any `WideString` (bf4a012,
decision-11). Strings Windows writes come back as `OsString` when the
buffer is sized by an integer parameter or the metadata names the function
that frees them (d968ba9, decision-12). `PSTR` stays raw, and so do buffers
sized through a pointer.

## Step 4: COM (windows-core)

Done. Interfaces are newtypes with callable methods, `IUnknown` and
`QueryInterface` live in `Windows.Core.Com`, functions that return an
interface for an IID are generic in it, and COM classes are CLSID patterns
(2a89dd1, d60a05b; decision-13, decision-14). Checked with the sample's COM
section on Windows 11; the file dialog itself was not shown.

Left open: a NULL interface returned with a success `HRESULT` is not
checked, and COM interfaces cannot be implemented in Haskell.

## Step 5: ergonomic bindings (windows)

Partly done: results follow windows-rs 0.58, and strings and interface
parameters are projected. Not done: `BOOL` parameters as `Bool`, array
parameters, optional parameters other than strings and interfaces, string
buffers sized through a pointer, and releasing handles with the function
the metadata names.

## Step 6: convenience libraries

Not started. windows-rs's example is windows-registry.

## Deferred, by decision

- Variadic functions: Haskell's FFI cannot call them through one fixed
  type.
- Pre-generated packages on Hackage: the eventual goal, a small curated
  set (decision-1).
- windows-rs's header-derived metadata: stay on win32metadata for now
  (decision-6).
- Looking up an item by its short name: deferred until the core was done
  (decision-5); the README documents the workaround.
- WinRT: out of scope.

## Infrastructure

- CI on GitHub Actions (fea7580): Linux builds, tests and runs the Win32
  surface check; Windows 2025 tests windows-core and runs the sample.
- `scripts/check-win32-namespaces.sh` is run by hand after generator
  changes; it is too slow for every push (about 40 minutes, 4 GB).
