# CLAUDE.md

windows-hs generates Haskell bindings to the Windows API from Microsoft's
win32metadata, modelled on Rust's windows-rs. Read `README.md` for the
architecture and status.

@AGENTS.md

## Tasks, decisions and documents

They live in `backlog/`, managed with the `backlog` CLI (Backlog.md); never
edit the files there by hand.

- Tasks and drafts are the roadmap. A task is one outcome a user or the
  maintainer can observe, not a step of an implementation.
- Design decisions are records in `backlog/decisions`. Before changing how
  something works, read the record that covers it
  (`backlog decision list --plain`, `backlog search`). Record a new design
  decision with `backlog decision create` once the maintainer has made it,
  and cite records by id (`decision-9`).
- Findings and measurements worth keeping are documents in `backlog/docs`
  (`backlog doc create`).

## Settled decisions

Do not reopen these without the maintainer. Their records are decision-1 to
decision-4.

- Generator first: the main deliverable is the generator plus a small
  runtime. Users generate only the APIs they need. Pre-generated Hackage
  packages come later.
- Dynamic loading: generated code resolves every function with
  `LoadLibraryExW` + `GetProcAddress`, caches the pointer, and calls it
  through `foreign import ccall "dynamic"`. Never generate static
  `foreign import ccall` bindings to Win32 functions and never require import
  libraries. Only the runtime's own bootstrap (`LoadLibraryExW`,
  `GetProcAddress`, `GetLastError`, `FreeLibrary`) is statically imported from
  kernel32.
- Independent of the `Win32` package: do not depend on or reuse types from
  Hackage's `Win32` package.
- Native metadata reader: `winmd` parses `.winmd` files directly. Do not use
  win32json or any .NET tooling.

Scope: x86_64 Windows only (stdcall and ccall are the same there). Win32 and
COM only; WinRT is out of scope.

## Layout

Cabal packages, one directory each, listed in `cabal.project`:

- `winmd/`: ECMA-335 reader library. No Windows-specific code. Must build and
  test on Linux.
  - `WinMD.Internal.Parser`: bounds-checked little-endian parser.
  - `WinMD.Internal.PE`: finds the metadata in the PE image.
  - `WinMD.Internal.Database`: table schema, coded indexes, loading and
    validation, linking files that refer to each other
    (`linkDatabases`), raw column and heap access.
  - `WinMD.Tables`: typed rows (`Row 'TTypeDef`, aliased `TypeDef`) and
    accessors; `WinMD.Tables.Flags` has flag constants.
  - `WinMD.Signature`, `WinMD.Attribute`: blob decoders.
  - `winmd-dump` (app/Dump.hs): prints namespaces, types, or one type in a
    C#-like form. Use it to look at metadata before writing code against it.
- `windows-bindgen/`: generator library and `windows-bindgen` executable.
  - `Windows.Bindgen.Model`: classifies type definitions (`Kind`), picks the
    x64 definition of architecture-specific types, expands requested names
    into a `Selection` with every type it depends on.
  - `Windows.Bindgen.Layout`: x64 sizes, alignments and field offsets, the
    way MSVC lays out structs (packing from ClassLayout, which nested
    types without their own inherit; explicit offsets from FieldLayout).
    `declaredAlign` lists the `DECLSPEC_ALIGN` types the metadata does not
    record; packing never lowers a field below that alignment.
  - `Windows.Bindgen.Names`: metadata names to Haskell identifiers.
  - `Windows.Bindgen.Emit`: writes the module. A type that cannot be emitted
    is dropped together with everything that refers to it, and reported as
    a warning, so the output always compiles.
  - `Windows.Bindgen`: `bindgen` (select, then emit), `parseNames`, and
    `cLayoutChecks`, C `_Static_assert`s for the layouts of the emitted
    structs.
- `windows-core/`: runtime library that generated code imports (as
  `Windows.Core`): `resolveProc` (LoadLibraryExW/GetProcAddress with a module
  cache), struct-by-value marshalling for the x64 ABI, `FixedArray`, `GUID`,
  errors (`HRESULT`, the `WindowsError` exception, `lastError`, `check`),
  union members (`Member`, `getMember`, `setMember`, `zeroed`), and strings
  (`WideString`, with `OsString` and `Maybe OsString` instances, for
  parameters; `withWideBuffer`, `peekWideBuffer` and `takeWideString` for
  strings Windows writes; depends on `os-string`), and COM
  (`Windows.Core.Com`: the `Interface` and `Inherits` classes, `upcast`,
  `orNull`, `isNull`, `vtableEntry`, and `IUnknown` with `cast`, `addRef`, `release`, `withCom`
  and `query`). Its few static kernel32
  imports are stubs that throw on other systems, so the library builds,
  links and loads on Linux
  (tests, GHCi, Template Haskell such as `[osstr|...|]`); only calling
  Windows needs Windows. Its test suite covers the parts that call no
  Windows functions (`HRESULT`, `Member`, `WideString`).
- `samples/hello/`: a module generated from `bindgen-names.txt` and a small
  program using it. The library (bindings and `Hello`) builds everywhere; the
  executable only on Windows.
- `coverage/win32/names.txt`: the win32metadata name of every function
  Hackage's Win32 package imports, the first coverage milestone. Written by
  `scripts/win32-surface-names.sh`; do not edit by hand.
- `backlog/`: tasks, decision records and documents (see above).

Update this section when a package is added or its role changes.

## Generated code

- One module per run, containing the requested items and their dependency
  closure. Generated code uses only qualified imports for functions
  (`P.`, `B.`, `F.`, `M.`, `R.`, `S.`, `U.`, `Core.`) so Win32 names cannot
  clash with them.
- Functions: `proc'name` holds the resolved pointer (a NOINLINE CAF),
  `call'name` is the `dynamic` import, `name` is the exported wrapper. Calls
  are `safe`.
- Wrappers follow windows-rs 0.58 (`functionShape` in `Emit`): an
  `HRESULT` is checked; a `BOOL` or a handle from a function marked
  `SetLastError` throws `lastError` on failure; a trailing out-only
  parameter of at most 16 bytes is returned.
  `CanReturnMultipleSuccessValues` functions and everything else keep their
  C result. `--sys` (`cfgSys`) keeps every C signature, like windows-sys.
  Check rules against 0.58 (`crates/libs/bindgen/src/metadata.rs`,
  `rust/functions.rs`). windows-bindgen 0.59 to 0.66 still read
  win32metadata and keep these rules in reorganised code
  (`types/cpp_method.rs`). From 0.100.0 (September 2026) windows-rs
  generates from its own header-derived metadata, which drops most of the
  attributes these rules read.
- String parameters (`[In] [Const] PWSTR`, NUL-terminated: not
  `NativeArrayInfo`, `MemorySize`, `NotNullTerminated` or
  `NullNullTerminated`) take any `Core.WideString s => s`: an `OsString`
  or `OsPath`, `Maybe OsString` (`Nothing` is NULL) where optional, or the
  module's `PWSTR`, which keeps string constants and `MAKEINTRESOURCE`
  values (`IDC_ARROW`) usable; the metadata does not mark which parameters
  accept those. Generated modules define `instance Core.WideString PWSTR`.
  `PSTR` (ANSI, code-page dependent) stays raw. Not under `--sys`.
- Strings Windows writes are returned as `Core.OsString` (not under
  `--sys`):
  - An `[Out] PWSTR` buffer sized by an `[In]` integer parameter
    (`NativeArrayInfo(CountParamIndex)`, used by no other array) is not an
    argument: the wrapper allocates a zeroed buffer of that many UTF-16
    units and returns its contents up to the first NUL, after the C result
    (`getCurrentDirectoryW :: Word32 -> IO (Word32, Core.OsString)`). What a
    function does when the buffer is too small differs and is not in the
    metadata, so retrying is left to the caller. Buffers sized through a
    pointer (`GetComputerNameW`) stay raw, as in windows-rs 0.58.
  - A returned out parameter (see above) of type `PWSTR*` marked
    `FreeWith(f)`, where `f` takes one pointer, is read and freed with `f`,
    also when the call fails (`SHGetKnownFolderPath`). `select` adds every
    function that a selected function's or interface method's `FreeWith`
    names (`IBackgroundCopyJob::GetDisplayName` brings `CoTaskMemFree`). Almost nothing in the
    metadata is marked `FreeWith`, so other strings Windows allocates stay
    `Ptr PWSTR`.
- Structs passed or returned by value follow the x64 rule: 1, 2, 4 or 8 bytes
  as an integer, otherwise by pointer (`Windows.Core.Marshal`).
- Constants are pattern synonyms of every kind windows-sys has: numbers,
  enum and typedef values, pointers given as integers (`HKEY_LOCAL_MACHINE`,
  `IDC_ARROW`, matched through `F.ptrToIntPtr`), GUIDs (`Guid` attribute),
  struct initializers (`Constant` attribute, e.g. `PROPERTYKEY`), COM class
  identifiers (`KClass`: a struct with no fields and a `Guid` attribute,
  e.g. `FileOpenDialog`), and strings. A string constant is `PWSTR`, or `PSTR` when marked
  `NativeEncoding("ansi")`; it points to a `NOINLINE` value allocated on
  first use by `Core.wideLiteral`/`Core.ansiLiteral`, and matching it
  compares pointers, as C does.
- `HRESULT` and `IUnknown` come from windows-core (`coreType` in `Model`),
  as in windows-rs: error codes from any generated module and from
  `WindowsError` are then the same type, and `Core.cast`, `Core.release` and
  `Core.withCom` work on the interfaces of every module, whose `Inherits`
  chains all end at the one `IUnknown`. Generated modules re-export both.
- COM interfaces are newtypes over the interface pointer with a
  `Core.Interface` instance (IID from the `Guid` attribute, zero without
  one) and `Core.Inherits A I` for the interface itself and each ancestor
  (win32metadata gives at most one base, in InterfaceImpl). Interfaces not
  derived from `IUnknown` (`ID3D12ShaderReflectionType`) cannot be
  released. References are released explicitly (`Core.release`,
  `Core.withCom`), never by finalizers, because Release must run in the
  object's apartment.
- Methods (`interfaceMethods` in `Emit`) are named `iFace_Method`
  (`valueName` of the interface, so `id3D12DescriptorHeap_GetDesc`); a
  repeated name is numbered from its second occurrence. The vtable slot is
  the number of methods of every ancestor plus the method's index; the
  wrapper reads it with `Core.vtableEntry` and calls it through a
  `dynamic` import (no `proc'`). `this` is any `Core.Inherits I this`.
  Methods get the function wrapper rules above (never `SetLastError`). A
  struct result is returned through a hidden pointer after `this` whatever
  its size (MSVC member functions), with `Core.returnStruct`.
- Interface parameters: `[In]` ones take any `Core.Inherits T i => i`, or
  `P.Maybe T` when optional. A function returning `HRESULT` whose last
  `GUID*` that is not `[Out]` and last `[ComOutPtr] void**` (not optional)
  are an IID and its interface (windows-rs's Query shape) is generic in
  `Core.Interface t` and returns `t` through `Core.query`
  (`coCreateInstance @IFileOpenDialog`). `t` is the first type variable, so
  that one type application chooses it for methods too
  (`iShellItem_BindToHandler @IStream`). Neither rule applies under
  `--sys`.
- Reading `GetLastError` after a generated call is reliable: calls are
  `safe`, and GHC's runtime saves and restores the last error around them
  and across thread switches (`rts/Schedule.c`).
- Unions and explicit-layout structs are newtypes over their bytes. Each
  member gets a `Core.Member` instance (its offset) and an `R.HasField`
  instance, so it reads like a field (`info.anonymous.wProcessorArchitecture`);
  values are built with `Core.setMember @"name" x Core.zeroed`. Member types
  are part of the dependency closure.
- Struct records use `DuplicateRecordFields` and `NoFieldSelectors`; users
  read fields with `OverloadedRecordDot`.
- `samples/hello/src/Windows/Win32.hs` is a golden file. After changing the
  generator, regenerate it with the command in `bindgen-names.txt` and review
  the diff; the test suite fails when it is stale.

## Metadata

`./scripts/fetch-metadata.sh` downloads the pinned NuGet package and extracts
`metadata/Windows.Win32.winmd` and `metadata/Microsoft.Direct3D.D3D12.winmd`.
The second defines the `Windows.Win32.Graphics.Direct3D12` namespace, which
types in the first (DirectML, Media Foundation) use through TypeRefs scoped
to its assembly; `linkDatabases` makes those resolve, and `windows-bindgen`
links every file given with `--in`. `metadata/` is git-ignored. The NuGet package
gives the Windows SDK licence (`sdk_license.txt`, acceptance required) as its
licence. The win32metadata repository calls the `.winmd` files MIT, but the
package we download does not, so never commit them. To move to a new metadata
release, change `version` and `sha256` in the script together.

`./scripts/fetch-msvc-headers.sh` downloads, with xwin, the headers of the
Windows SDK that win32metadata is generated from (10.0.28000) and of the
MSVC C runtime into `msvc/splat`, for the layout checks. They come under
the Visual Studio and Windows SDK licences; `msvc/` is git-ignored and
never committed. Move the SDK version with the metadata release.

Tests that need the metadata take the path of `Windows.Win32.winmd` from the
`WINMD_PATH` environment variable, defaulting to
`metadata/Windows.Win32.winmd` relative to the repository root, and read
`Microsoft.Direct3D.D3D12.winmd` from the same directory.

## Building and testing

- Toolchain: GHC 9.12 and cabal 3.18 from ghcup.
- `cabal build all`, `cabal test all`.
- Development happens on Linux. The reader and generator are portable Haskell
  and are tested on Linux. Generated bindings and `windows-core` compile on
  Linux, but running them needs Windows.
- `scripts/wine-hello.sh GHC_DIR [--no-gui]` builds `samples/hello` with a
  Windows GHC binary distribution under wine and runs it.
- `cabal test all` checks that every name in `coverage/win32/names.txt`
  generates without skips. `scripts/check-win32-surface.sh` also compiles
  the result with `-Werror` (about a minute, over 1 GB) and checks its
  layouts with mingw; run it after changing the generator.
- `scripts/check-win32-namespaces.sh` generates a module for each of the
  325 namespaces (2.8M lines; all of Win32 in one module would not
  compile), compiles each with `-O0 -Werror`, and checks layouts twice.
  From scratch it takes about 40 minutes with `JOBS=3` (later runs
  recompile only changed modules), and it needs about 4 GB for
  the largest module (`Web.MsHtml`); `ONLY="NS ..."` checks some
  namespaces. It fails on a compile error or a skipped item other than a
  variadic function or a WinRT type, on layout mismatches against the
  SDK that are not known, and when a layout check of one namespace runs
  longer than `LAYOUT_TIMEOUT` seconds (120; each takes a few). A stopped
  check counts its assertions as unchecked, never as passed.
  - Against the Windows SDK headers in `msvc/splat`, with clang targeting
    `x86_64-pc-windows-msvc`, which lays structs out as MSVC does. This is
    the check to trust. The files are compiled as C++ (some SDK headers
    are C++ only). Some SDK headers need another header or a macro first,
    or conflict with each other; `scripts/msvc-layout` has `prelude.h`,
    included first, and wrappers of the same name that fix those up
    around `#include_next`. When a check names a header the SDK cannot
    include, add a wrapper there. `scripts/known-layout-mismatches.txt`
    lists the mismatches that are not generator bugs (errors in
    win32metadata, name clashes), with the reason for each; a mismatch
    not listed there fails the check, and so does an entry that no longer
    mismatches. Add an entry only once the header shows the generator is
    right.
  - Against mingw-w64's headers with `x86_64-w64-mingw32-gcc`. They lack
    many types and differ from the SDK's in places (`MPEG2_FILTER`
    packing, `DXVAHDSW_CALLBACKS`), so a mismatch only here is usually
    mingw's. These are listed but never fail the check.

  `scripts/classify-layout-errors.awk` sorts the compiler's errors into
  mismatches and unchecked assertions. When a header itself fails to
  compile, the compiler can report wrong sizes for its structs, so the
  summary names those namespaces. Run it after generator changes that
  affect many types, such as COM or nested types.
- To check generated struct layouts by hand, emit a C file of
  `sizeof`/`offsetof` checks against `windows.h`, compile it with
  `x86_64-w64-mingw32-gcc`, and run it under wine.

## Conventions

- Dependencies for `winmd`: boot packages only (`base`, `bytestring`, `text`,
  `containers`, `array`). Ask before adding anything else.
- `loadDatabase` checks every heap and table reference in every row, so column
  and heap accessors read without bounds checks. Its errors name the table,
  row and column. Blob decoders (signatures, constants, attributes) come in an
  `Either` form and a throwing form (`WinMDError`) whose message names the row.
- win32metadata quirks to keep in mind: a type name can have several
  definitions, one per architecture (`findTypeDefs`, `SupportedArchitecture`);
  nested types have an empty namespace and are referenced by TypeRefs scoped
  to the enclosing TypeRef (`resolveTypeRef`).
- Tests in `winmd/test` run against the real metadata files. Assert
  concrete values checked against the Windows headers or docs, and keep the
  test that decodes every signature, constant and attribute in each file.
- Follow windows-rs (`windows-bindgen`) for questions about how metadata
  should be interpreted. Cite the ECMA-335 partition and section (e.g.
  II.22.37) in comments where the format is subtle.
- Commit messages use Conventional Commits.
