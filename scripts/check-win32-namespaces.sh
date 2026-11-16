#!/bin/sh
# Generate a module for every namespace in metadata/, compile each with
# -Werror, and check its struct layouts against the Windows headers. This
# covers all of Win32, where check-win32-surface.sh covers the functions
# Hackage's Win32 package binds.
#
# Usage: scripts/check-win32-namespaces.sh
#
# With ONLY set to a list of namespaces separated by spaces, only those
# are checked: ONLY=Windows.Win32.UI.Shell scripts/check-win32-namespaces.sh
#
# All of Win32 in one module would be about 1.2 million lines, far too much
# to compile, so each namespace gets its own module with the types it
# depends on: about 2.8 million lines in all. Compiling them takes about
# 40 minutes the first time and a lot of memory, which is why this is not
# part of `cabal test all`. Modules of $LARGE lines or more are compiled one
# at a time, with GHC's heap limited to $LARGE_HEAP (the largest,
# Windows.Win32.Web.MsHtml, needs about 4 GB), and the others $JOBS at a
# time, each limited to $HEAP. Lower JOBS on a machine with little memory.
#
# Items the generator cannot express are reported but do not fail the
# check: variadic functions, which the Haskell FFI cannot call, and the few
# that use WinRT types, which are out of scope. Any other skipped item does.
#
# The layouts are checked twice:
#   - msvc: against the headers of the Windows SDK, which win32metadata is
#     generated from, with clang laying structs out as MSVC does. The
#     headers come from scripts/fetch-msvc-headers.sh; without them, or
#     without clang, this check is skipped. Some SDK headers need another
#     header or a macro first; scripts/msvc-layout provides those. A
#     mismatch fails the check unless scripts/known-layout-mismatches.txt
#     lists it, and so does an entry there that no longer mismatches.
#   - mingw: against mingw-w64's headers with x86_64-w64-mingw32-gcc,
#     skipped when it is not installed. They lack many types (counted as
#     unchecked) and differ from the SDK's in places (mingw's
#     mpeg2structs.h packs fewer structs, for example), so this check finds
#     fewer errors and more false ones, and does not fail the check.
# Each lists its mismatches, as NAMESPACE ASSERTION, in
# layout-mismatches-msvc or layout-mismatches-mingw. When a header itself fails to
# compile, the compiler can report wrong layouts for the structs it
# declares, so the summary names the namespaces where that happened.
# A compiler that runs longer than $LAYOUT_TIMEOUT seconds on one
# namespace (each takes a few seconds) is stopped, and that namespace's
# assertions count as unchecked; this fails the check against the SDK.
#
# Everything is kept in dist-newstyle/win32-namespaces; GHC recompiles only
# the modules whose source changed. Each namespace's compiler output is in
# logs/NAMESPACE.log there, and the layout checks' in logs/NAMESPACE.msvc.log
# and logs/NAMESPACE.mingw.log.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
self="$root/scripts/check-win32-namespaces.sh"
work="$root/dist-newstyle/win32-namespaces"
JOBS=${JOBS:-4}
HEAP=${HEAP:-3g}
LARGE=${LARGE:-40000}
LARGE_HEAP=${LARGE_HEAP:-6g}
LAYOUT_TIMEOUT=${LAYOUT_TIMEOUT:-120}
export LAYOUT_TIMEOUT

# The path of a namespace's module.
source_of() {
  printf '%s/src/%s.hs' "$work" "$(printf '%s' "$1" | tr . /)"
}

# Workers that xargs runs, one namespace each.
case ${1-} in
  --generate)
    src=$(source_of "$2")
    mkdir -p "$(dirname "$src")"
    "$BINDGEN" --in "$root/metadata" -m "$2" -o "$src" \
      --c-layout-checks "$work/layout/$2.c" "$2" 2>"$work/warnings/$2"
    exit
    ;;
  --compile)
    if ghc -O0 -Wall -Wcompat -Werror -XGHC2024 \
      -hide-all-packages -package base -package windows-core \
      -no-link -outputdir "$work/build" "$(source_of "$2")" \
      +RTS -M"$3" -RTS >"$work/logs/$2.log" 2>&1; then
      printf 'ok %s\n' "$2"
    else
      printf 'failed %s\n' "$2"
    fi
    exit
    ;;
  --compile-all)
    xargs -P 1 -I '{}' "$self" --compile '{}' "$LARGE_HEAP" <"$work/large"
    xargs -P "$JOBS" -I '{}' "$self" --compile '{}' "$HEAP" <"$work/small"
    exit
    ;;
  --layout)
    # $2 is the check (msvc or mingw), $3 the namespace. Prints the numbers
    # of passed, unchecked and mismatched assertions, of errors in the
    # headers, and the namespace.
    c="$work/layout/$3.c"
    log="$work/logs/$3.$2.log"
    status=0
    case $2 in
      msvc)
        # As C++: some SDK headers (dwrite.h, gdiplus.h) are C++ only, and
        # clang 23 does not finish Media.MediaPlayer as C. C++20 makes
        # dxva9typ.h's shifts of negative numbers constant expressions.
        # Visual Studio projects define WIN32 as 1; minwindef.h defines it
        # empty, which tapi.h's #if WIN32 rejects.
        m="$root/msvc/splat"
        timeout -k 10 "$LAYOUT_TIMEOUT" "$CLANG" --target=x86_64-pc-windows-msvc -x c++ -std=c++20 \
          -fms-extensions -fms-compatibility -fsyntax-only -ferror-limit=0 -w \
          -DWIN32=1 -I "$root/scripts/msvc-layout" -include prelude.h \
          -isystem "$m/crt/include" -isystem "$m/sdk/include/ucrt" \
          -isystem "$m/sdk/include/um" -isystem "$m/sdk/include/shared" \
          -isystem "$m/sdk/include/winrt" "$c"
        ;;
      mingw)
        timeout -k 10 "$LAYOUT_TIMEOUT" "$GCC" -std=c11 -fsyntax-only "$c"
        ;;
    esac >"$log" 2>&1 || status=$?
    # timeout exits with 124 when it stopped the compiler, 137 when it had
    # to kill it. The log then lacks errors for the assertions the compiler
    # did not reach, which would count as passed.
    if [ "$status" -eq 124 ] || [ "$status" -eq 137 ]; then
      printf 'stopped after %s seconds\n' "$LAYOUT_TIMEOUT" >>"$log"
      printf '0 %d 0\n' "$(grep -c '^_Static_assert(' "$c")" >"$work/logs/$3.$2"
      : >"$work/logs/$3.$2.timeout"
    else
      awk -v c="$c" -f "$root/scripts/classify-layout-errors.awk" \
        "$c" "$log" >"$work/logs/$3.$2"
    fi
    headers=$(grep ': error: ' "$log" | grep -c -v -F "$c:" || true)
    printf '%s %s %s\n' "$(head -n 1 "$work/logs/$3.$2")" "$headers" "$3"
    exit
    ;;
esac

# Runs the layout check $1 (msvc or mingw) on every namespace and prints a
# summary; $2 names the headers.
check_layouts() {
  printf 'checking layouts against %s\n' "$2"
  xargs -P "$JOBS" -n 1 "$self" --layout "$1" <"$work/namespaces" \
    >"$work/layouts-$1"
  for ns in $(cat "$work/namespaces"); do
    tail -n +2 "$work/logs/$ns.$1" | sed "s/^/$ns /"
  done | LC_ALL=C sort -u >"$work/layout-mismatches-$1"
  awk -v name="$2" '{ p += $1; u += $2; m += $3 } END {
      printf "layouts against %s: %d assertions passed, %d unchecked, %d mismatched\n",
        name, p, u, m
    }' "$work/layouts-$1"
  printf 'mismatches listed in %s\n' "$work/layout-mismatches-$1"
  for ns in $(cat "$work/namespaces"); do
    if [ -e "$work/logs/$ns.$1.timeout" ]; then
      printf '%s\n' "$ns"
    fi
  done >"$work/timed-out-$1"
  if [ -s "$work/timed-out-$1" ]; then
    printf 'stopped after %s seconds, so no layouts were checked, in:\n' \
      "$LAYOUT_TIMEOUT"
    while read -r ns; do
      printf '  %s (see %s)\n' "$ns" "$work/logs/$ns.$1.log"
    done <"$work/timed-out-$1"
  fi
  awk '$4 > 0 { print $5 }' "$work/layouts-$1" >"$work/header-errors-$1"
  if [ -s "$work/header-errors-$1" ]; then
    printf 'errors in the headers, so some layouts may be wrong, in:\n'
    while read -r ns; do
      printf '  %s (see %s)\n' "$ns" "$work/logs/$ns.$1.log"
    done <"$work/header-errors-$1"
  fi
}

# Compares the mismatches against the Windows SDK with the known ones, in
# the namespaces checked, and sets layouts_failed when they differ or a
# check was stopped.
compare_known_layouts() {
  grep -v -e '^#' -e '^$' "$root/scripts/known-layout-mismatches.txt" |
    awk 'FILENAME == ARGV[1] { checked[$1] = 1; next }
      FILENAME == ARGV[2] { delete checked[$1]; next }
      $1 in checked' \
      "$work/namespaces" "$work/timed-out-msvc" - |
    LC_ALL=C sort -u >"$work/known-layout-mismatches"
  if [ -s "$work/timed-out-msvc" ]; then
    layouts_failed=1
    printf '%d namespaces not checked against the Windows SDK in %s seconds\n' \
      "$(wc -l <"$work/timed-out-msvc")" "$LAYOUT_TIMEOUT" >&2
  fi
  LC_ALL=C comm -13 "$work/known-layout-mismatches" \
    "$work/layout-mismatches-msvc" >"$work/new-layout-mismatches"
  LC_ALL=C comm -23 "$work/known-layout-mismatches" \
    "$work/layout-mismatches-msvc" >"$work/fixed-layout-mismatches"
  if [ -s "$work/new-layout-mismatches" ]; then
    layouts_failed=1
    printf '%d layout mismatches against the Windows SDK that %s does not list:\n' \
      "$(wc -l <"$work/new-layout-mismatches")" scripts/known-layout-mismatches.txt >&2
    sed 's/^/  /' "$work/new-layout-mismatches" >&2
  fi
  if [ -s "$work/fixed-layout-mismatches" ]; then
    layouts_failed=1
    printf '%d entries of %s no longer mismatch; remove them:\n' \
      "$(wc -l <"$work/fixed-layout-mismatches")" scripts/known-layout-mismatches.txt >&2
    sed 's/^/  /' "$work/fixed-layout-mismatches" >&2
  fi
}

cd "$root"
cabal build -v0 windows-bindgen winmd windows-core
BINDGEN=$(cabal list-bin -v0 windows-bindgen)
export BINDGEN

rm -rf "$work/src" "$work/layout" "$work/warnings" "$work/logs"
mkdir -p "$work/src" "$work/layout" "$work/warnings" "$work/logs" "$work/build"

# winmd-dump with only a file prints each namespace and its number of types.
if [ -n "${ONLY-}" ]; then
  printf '%s\n' $ONLY >"$work/namespaces"
else
  for f in metadata/*.winmd; do
    cabal run -v0 winmd-dump -- "$f"
  done | awk 'NF == 2 { print $1 }' | sort -u >"$work/namespaces"
fi
total=$(wc -l <"$work/namespaces")

printf 'generating %d namespaces\n' "$total"
xargs -P "$JOBS" -n 1 "$self" --generate <"$work/namespaces"

cat "$work"/warnings/* | sort -u >"$work/skipped"
grep -v -e 'variadic functions are not supported' -e 'is a WinRT type' \
  "$work/skipped" >"$work/unexpected" || true

# Largest first, so the long compiles start early.
while read -r ns; do
  printf '%s %s\n' "$(wc -l <"$(source_of "$ns")")" "$ns"
done <"$work/namespaces" | sort -rn >"$work/sizes"
awk -v n="$LARGE" '$1 >= n { print $2 }' "$work/sizes" >"$work/large"
awk -v n="$LARGE" '$1 < n { print $2 }' "$work/sizes" >"$work/small"

printf 'compiling %d namespaces (%d lines)\n' "$total" \
  "$(awk '{ s += $1 } END { print s }' "$work/sizes")"
# cabal exec gives ghc, and the workers it runs, the project's packages.
cabal exec -v0 -- "$self" --compile-all >"$work/compiled"

layouts_failed=0
if [ ! -d "$root/msvc/splat" ]; then
  printf 'msvc/splat not found (see scripts/fetch-msvc-headers.sh); ' >&2
  printf 'layout checks against the Windows SDK skipped\n' >&2
elif ! CLANG=$(command -v clang); then
  printf 'clang not found; layout checks against the Windows SDK skipped\n' >&2
else
  export CLANG
  check_layouts msvc 'the Windows SDK'
  compare_known_layouts
fi

if GCC=$(command -v x86_64-w64-mingw32-gcc); then
  export GCC
  check_layouts mingw mingw-w64
else
  printf 'x86_64-w64-mingw32-gcc not found; layout checks against mingw-w64 skipped\n' >&2
fi

skipped=$(wc -l <"$work/skipped")
unexpected=$(wc -l <"$work/unexpected")
failed=$(grep -c '^failed' "$work/compiled" || true)
printf '%d namespaces: %d failed to compile\n' "$total" "$failed"
grep '^failed' "$work/compiled" | while read -r _ ns; do
  printf '  %s (see %s)\n' "$ns" "$work/logs/$ns.log"
done
printf '%d items skipped (variadic functions and WinRT types; see %s)\n' \
  "$((skipped - unexpected))" "$work/skipped"
if [ "$unexpected" -gt 0 ]; then
  printf '%d items skipped unexpectedly:\n' "$unexpected" >&2
  cat "$work/unexpected" >&2
fi
[ "$failed" -eq 0 ] && [ "$unexpected" -eq 0 ] && [ "$layouts_failed" -eq 0 ]
