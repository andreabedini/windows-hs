---
id: doc-1
title: windows-rs no longer generates from win32metadata (2026-11-10)
type: other
created_date: '2026-12-02T05:13:47Z'
updated_date: '2026-12-02T05:57:01Z'
---
Checked on 2026-11-10. Sources are listed at the end. This is why
decision-6 keeps windows-hs on win32metadata, and why the function wrapper
rules (decision-9) cite windows-rs 0.58.

## What changed in windows-rs

windows-rs stopped generating from win32metadata. It now builds its own
Win32 metadata from the Windows SDK headers:

```
SDK/WDK headers --windows-clang (libclang)--> .rdl text --windows-rdl--> .winmd --windows-bindgen--> Rust
```

- PR #4649 (merged 2026-07-08) added the tools; PR #4689 (merged
  2026-07-13) moved `windows` and `windows-sys` onto them. PR #5233
  (2026-10-28, "Replace legacy header extraction with compiler-backed
  windows-clang") is the current form.
- The metadata is committed as RDL text under `metadata/win32` (691 files,
  one per C header), with `metadata/wdk` and `metadata/winrt` beside it.
- Modules are named after C headers (`accctrl`, `aclapi`, `minidumpapiset`;
  577 modules under `crates/libs/sys/src/Windows/Win32`), not after
  win32metadata's namespaces (`System.Diagnostics.Debug`).
- `windows-clang` keeps only what the headers state: SAL annotations,
  `__declspec`, calling conventions, packing, IDL attributes, and the DLL
  of each function, taken from the import libraries. The new pipeline emits
  11 attributes.
- Signatures are lower level. Enums built from loose `#define` constants and
  handle types that say how to free them are gone; `ReadFile` takes a raw
  pointer and a count.
- The RDL metadata records alignment (`#[align(16)]`,
  `Windows::Win32::Metadata::Alignment`). win32metadata 71.0.45-preview has
  no alignment attribute, so `DECLSPEC_ALIGN` types (`M128A`, x64 `CONTEXT`)
  come out 8-aligned there. windows-sys at tag 72 (2026-01-08, still
  win32metadata) has the same gap: x64 `CONTEXT` is plain `#[repr(C)]`.

## Release status

- windows-bindgen 0.58 was generated from win32metadata. windows-bindgen
  0.59 to 0.66 (January 2025 to January 2026) still read it and keep the
  same function wrapper rules, moved to `types/cpp_method.rs`.
- windows-bindgen 0.100.0 and windows-clang 0.100.0 (2026-09-03) are the
  first releases built on the new metadata.
- `windows` 0.62.2 and `windows-sys` 0.61.2 (October 2025) were still the
  latest on crates.io, both built from win32metadata. The August 2026
  newsletter says the team is still checking the new metadata's quality on
  that API surface.
- The docs site microsoft.github.io/windows-docs-rs was last pushed
  2026-01-05, so it still shows the win32metadata namespace paths that the
  windows-hs README recommends for looking up names.

## Why windows-rs left

From Kenny Kerr's report and the two PRs:

- Hand-curation is the cost. win32metadata adds things the headers do not
  contain: enums built from `#define` constants, handle types that say how
  to free them (`RAIIFree`), struct-size fields, `SetLastError`,
  documentation URLs, OS-version availability, and the category namespaces
  (`Win32.UI.WindowsAndMessaging`). All of it lives in hand-written
  configuration (`libMappings.rsp`, `enums.json`, remap and patch files)
  that drifts with every SDK release.
- The extras serve C#, not Rust. Kerr's view is that conveniences like RAII
  and `Result` belong in hand-written Rust wrappers.
- Correctness. The newsletter says the switch fixed "many systemic parsing
  and type- and arch-correctness issues that were practically impossible to
  fix in the Win32Metadata project". Reading the headers also found ABI
  bugs: MSVC's reversed vtable order for overloaded virtual methods, and
  lost `_COM_Outptr_opt_` optionality.
- Reviewability. The metadata is text, so changes are readable diffs, and
  builds are reproducible byte for byte.

## win32metadata is still maintained

- Microsoft.Windows.SDK.Win32Metadata 71.0.45-preview was published
  2026-11-05, the third release of 2026 (v69 to v71). Recent work:
  deterministic winmd output, Direct3D 12 split into its own winmd, new
  `FreeWith` annotations (`CredFree`).
- Its NuGet package holds two files, `Windows.Win32.winmd` and
  `Microsoft.Direct3D.D3D12.winmd`; the first refers to Direct3D 12 types
  in the second.
- Other projections still use it: CsWin32 (Microsoft, C#), and community
  projections for Beef, D, Dart, Python, Zig and .NET Standard.
- The win32metadata README calls the `.winmd` files MIT, but the NuGet
  package names the Windows SDK licence (`sdk_license.txt`, acceptance
  required) as its licence. windows-hs therefore never commits them.

## What it means for windows-hs

- The `winmd` reader could parse the new `.winmd` (it is still ECMA-335),
  but the generator's rules could not be applied to it: the generator reads
  `SetLastError`, `NativeArrayInfo`, `FreeWith`,
  `CanReturnMultipleSuccessValues`, `NativeEncoding` and the
  constant-derived enums, and the new metadata drops most of these. This
  list comes from comparing the two by hand; check it again before relying
  on it.
- win32metadata 71.0.45-preview marks one parameter of a function with
  `RetValAttribute` (COM methods carry it widely), so windows-rs's newer
  `[RetVal]` rules cannot be applied to its functions either.

## Sources

- Kerr's report: https://gist.github.com/kennykerr/05c9fd30c5f544e01b1d14df79a8976f
- https://github.com/microsoft/windows-rs/pull/4649
- https://github.com/microsoft/windows-rs/pull/4689
- Rust for Windows newsletter, August 2026: https://github.com/microsoft/windows-rs/issues/4867
- https://github.com/microsoft/win32metadata (README, releases)
- https://crates.io/crates/windows-bindgen/versions
