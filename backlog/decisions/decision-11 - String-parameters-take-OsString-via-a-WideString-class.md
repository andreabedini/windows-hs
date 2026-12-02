---
id: decision-11
title: String parameters take OsString via a WideString class
date: '2026-12-02T05:16:11Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-core (`Windows.Core.WideString`), windows-bindgen (`wideParam` in `Windows.Bindgen.Emit`).

W functions take `PWSTR`: UTF-16 that Windows does not validate (file names, registry keys and environment variables can hold lone surrogates). A functions take `PSTR` in the process's active code page (UTF-8 only if the manifest opts in), and other `PSTR` parameters are bytes defined per function. win32metadata marks W and A functions with `UnicodeAttribute` and `AnsiAttribute`, and read-only strings with `ConstAttribute`; `NativeArrayInfo`, `NotNullTerminated` and `NullNullTerminated` mark strings that are counted or not terminated by a single NUL. Nothing marks paths.

os-string's `OsString` is exactly UTF-16 on Windows (`WindowsString`, a `ShortByteString`), lossless including lone surrogates, and `OsPath` is the same type (filepath 1.5). `Text` loses lone surrogates; `String` needs encoding on every call.

Plain `OsString` parameters cannot express `MAKEINTRESOURCE` values (`IDC_ARROW` = 32512 passed as a pointer to `LoadCursorW`, `LoadIconW`, `FindResourceW`, or `CreateWindowExW`'s class atom) or `PWSTR` string constants such as `WC_BUTTONW`. The metadata has no attribute saying which parameters accept them (the attribute types in `Windows.Win32.Foundation.Metadata` include none for this): in the C headers they are plain `LPCWSTR`, and `MAKEINTRESOURCE` is a cast macro.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
- windows-core depends on os-string, a GHC boot package. The maintainer said: "I think it's very reasonable to depend on os-string", and chose `OsString` over a separate `WString` type.
- windows-core defines `class WideString a where withWideString :: a -> (Ptr Word16 -> IO b) -> IO b`, with an `OsString` instance (copied with a NUL appended, through os-string's `useAsCWString`) and `(a ~ OsString) => WideString (Maybe a)`, so a bare `Nothing` is NULL without an ambiguous type. Generated modules add `instance Core.WideString PWSTR`, so constants, `MAKEINTRESOURCE` values and raw pointers still work.
- Wrapper parameters that are `[In][Const] PWSTR` and not `NativeArrayInfo`, `MemorySize`, `NotNullTerminated` or `NullNullTerminated` take `Core.WideString sN => sN` (one type variable each). Optional ones have the same type (not `Maybe s`, which would make `Nothing` ambiguous); the Haddock comment lists them. `PSTR` parameters stay raw. `--sys` keeps raw signatures.
- The maintainer chose this class design over plain `OsString` with a second raw function per name, and over a sum type, after the `MAKEINTRESOURCE` problem was found (2026-11-10).
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Each string parameter adds a constraint to the signature; a required parameter also accepts `Nothing` (NULL), as in C.
- Literals are written `[osstr|...|]` (`OsString` has no `IsString` instance). Using that quasiquote made Template Haskell load windows-core, which failed on Linux because of its static kernel32 imports; those are now stubs that throw off Windows (commit 7eb0c13).
- On Linux, where `OsString` is UTF-8, `withWideString` decodes and re-encodes; it only runs in tests there.
- Strings that Windows writes are covered by decision-12.
- On the `Win32` package's surface, 95 functions take string parameters, 40 of them optional ones.
- Checked on Windows on 2026-11-10: `lstrlenW [osstr|héllo 𝄞|]` is 8, `WC_BUTTONW` and `IDC_ARROW` still pass, and `getFileAttributesW [osstr|C:\no\such\file|]` gives `ERROR_PATH_NOT_FOUND`.

Revisions:
- 2026-11-10: created.
- 2026-11-10: optional parameters take `s`, not `Maybe s`, so a bare `Nothing` type-checks; recorded the kernel32 stub change and the check on Windows.
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Plain `OsString` parameters: cannot pass `IDC_ARROW`-style values or `PWSTR` constants.
- `OsString` plus a raw twin function per name (`loadCursorW'`): two names per function.
- A sum type (`OsString` or a raw pointer): every `OsPath` needs wrapping at the call site.
- A `WString` newtype over `WindowsString` with `IsString`: rejected; `OsString` already holds the right bytes.
- `String` or `Text` parameters: lossy (`Text`) or re-encoded on every call, and no `OsPath` interop.
- `Maybe s` for optional parameters: `Nothing` leaves `s` ambiguous.
<!-- SECTION:ALTERNATIVES:END -->

