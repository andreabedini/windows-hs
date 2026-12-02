---
id: doc-3
title: Layout triage against Windows SDK 10.0.28000 (2026-11-16)
type: other
created_date: '2026-12-02T05:13:49Z'
updated_date: '2026-12-02T05:13:50Z'
---
Findings from checking generated struct layouts against the Windows SDK
headers on 2026-11-16 (`scripts/check-win32-namespaces.sh`, clang
`--target=x86_64-pc-windows-msvc`, headers from
`scripts/fetch-msvc-headers.sh`). decision-15 records what was decided from
them; `scripts/known-layout-mismatches.txt` is the current list.

## Which SDK

win32metadata 71.0.45-preview is generated from Windows SDK 10.0.28000 (VS
2026 manifest 18, CRT 14.52), not 10.0.26100: its
`generation/WinSDK/RecompiledIdlHeaders/shared/sdkddkver.h` is identical,
byte for byte, to that SDK's, and ends at `NTDDI_WIN11_BR`.

The 543 mismatches the mingw-w64 check reported were mostly differences in
mingw's headers. Against the SDK, 117 assertions failed at first.

## Generator bugs found and fixed

Commit bb84f5f, "fix(bindgen): keep declared alignment under packing, pack
nested types":

- MSVC never packs a field below its declared (`DECLSPEC_ALIGN`) alignment,
  and the requirement propagates outward. `MINIDUMP_THREAD_CALLBACK` is
  pack 4 but aligned 16, 1280 bytes. (`Layout.requiredAlign`.)
- Nested types without their own ClassLayout packing take the enclosing
  type's. `MINIDUMP_CALLBACK_OUTPUT` is 52 bytes, and its union holds a
  `HANDLE`. (`Layout.packingOf`.)
- `declaredAlign` gained `ARM64_NT_CONTEXT` (16), `DNS_QUERY_CANCEL` and
  `DNS_QUERY_RAW_CANCEL` (8).

## Changes to the check

Commit c6d5dad:

- No size assertion for structs that end in a one-element array (directly,
  through a trailing struct, or in a union member): win32metadata gives
  `[]`, `[0]` and `ANYSIZE_ARRAY` all as `[1]`.
- No checks for types documented as C++ classes (documentation links with
  `/nl-`, such as GDI+ `Bitmap`).
- The prelude defines `CERT_CHAIN_PARA_HAS_EXTRA_FIELDS`; the metadata
  includes those fields.
- The `aviriff.h` wrapper includes `strmif.h` first (`TIMECODE`).

## The 43 mismatched assertions that remain

None is a generator bug.

- Errors in win32metadata (35):
  - `POINTER_32` fields given as 8-byte pointers in
    `SCSI_PASS_THROUGH_DIRECT32`, `SCSI_PASS_THROUGH_DIRECT32_EX`,
    `ATA_PASS_THROUGH_DIRECT32`, `MPIO_PASS_THROUGH_PATH_DIRECT32`,
    `IP_OPTION_INFORMATION32`, `ICMP_ECHO_REPLY32`.
  - `CLS_SCAN_CONTEXT`: per-field `__declspec(align(8))` lost.
  - `NETLOGON_LOGON_IDENTITY_INFO.LogonId` is `OLD_LARGE_INTEGER`
    (4-aligned) in C but `long` in the metadata.
  - `TCP_REQUEST_QUERY_INFORMATION_EX_XP.Context` is sized as if
    `sizeof(ULONG_PTR)` were 4.
  - `TIMECAPS` lacks the `pack(1)` that `mmsystem.h` applies around
    `timeapi.h`.
  - The smart-card `PIN_INFO`'s documentation link points to `strmif.h`
    (DirectShow's `PIN_INFO`).
- Artifacts of the check (7): `POLICY_ELEMENT` and `NDR_SCONTEXT` name
  clashes (C's `NDR_SCONTEXT` is a pointer typedef); `MilMatrix3x2D` has two
  C definitions (`dwmapi.h` pack 1, `mileffects.h` unpacked);
  `userSTGMEDIUM` and `userFLAG_STGMEDIUM` differ because the checks
  compile as C++, where `objidl.h`'s unnamed nested struct declaration is
  not a member.
- SDK newer than the metadata (1): `PROCESSOR_RELATIONSHIP` gained
  `RelativePerformance` and `RelativeEfficiency` in 10.0.28000.

## Things that looked like problems and were not

- clang's typo correction evaluates an assertion about an undeclared type
  against a similarly named one (`PEB_LDR_DATA` becomes `PBIDI_DATA`).
  `scripts/classify-layout-errors.awk` counts those as unchecked, which is
  right.
- clang hung for about 25 minutes on the `Media.MediaPlayer` layout file.
  That happens only when it is compiled as C (`-x c`): measured with clang
  23.1.5, it finishes in 0.74 s as C++ (`-x c++ -std=c++20`), which is what
  the check uses, and is still running after 120 s as C.
- clang once reported `sizeof(WSD_HELLO)` as 1 instead of 48. It does not
  reproduce: `ONLY=Windows.Win32.Devices.WebServicesOnDevices` passes all
  439 SDK assertions, as C++ and as C. It was most likely an artifact of
  header errors fixed earlier that day.
- As a guard, each layout check runs under `timeout`, `LAYOUT_TIMEOUT`
  seconds (default 120; commit 1f4b0bc). A stopped check counts its
  assertions as unchecked, its known mismatches are not reported as fixed,
  and a stopped check against the SDK fails the run. Tested with
  `LAYOUT_TIMEOUT=0.01` (fails, exit 1) and the default (passes).
