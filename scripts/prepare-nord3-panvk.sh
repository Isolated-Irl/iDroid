#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Pinned upstream candidate; collect provenance and source notices for experimental builds.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$1"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
PANVK_SHA=f550a0066d7c3cd1afbb9be0f84d643f6dc2ccf73f8f369216217593f2a0a187
PANVK_SOURCE=0183fc489f17156a6b266360b0c296cfd9109da1
MESA_SOURCE=5a07217f034b3e50d8c7c7794f97a2df1742613b
curl --fail --location --retry 3 -o "$OUT/libvulkan_panfrost.so" \
  https://github.com/zenithblue-oss/panvk-kbase-android/releases/download/panvk-kbase-v0.1.0-rc3-lowmem/libvulkan_panfrost-android-aarch64.so
echo "$PANVK_SHA  $OUT/libvulkan_panfrost.so" | shasum -a 256 -c -
fetch_source() {
    local url="$1" commit="$2" dir="$3"
    git init -q "$dir"
    git -C "$dir" fetch --depth=1 "$url" "$commit"
    git -C "$dir" checkout -q --detach FETCH_HEAD
    test "$(git -C "$dir" rev-parse HEAD)" = "$commit"
}
fetch_source https://github.com/zenithblue-oss/panvk-kbase-android.git "$PANVK_SOURCE" "$OUT/panvk-src"
fetch_source https://gitlab.freedesktop.org/mesa/mesa.git "$MESA_SOURCE" "$OUT/mesa-src"
{
    printf 'PanVK RC3-lowmem experimental Android driver\nBinary SHA256: %s\n' "$PANVK_SHA"
    printf 'Source: https://github.com/zenithblue-oss/panvk-kbase-android/tree/%s\n' "$PANVK_SOURCE"
    printf 'Mesa source: https://gitlab.freedesktop.org/mesa/mesa/-/tree/%s\n' "$MESA_SOURCE"
    cat "$OUT/panvk-src/NOTICE.md"
    for dir in "$OUT/panvk-src/LICENSES" "$OUT/mesa-src/licenses"; do
        test -d "$dir"
        find "$dir" -type f | sort | while IFS= read -r f; do
            printf '\n--- %s ---\n' "${f#$OUT/}"
            cat "$f"
        done
    done
    cat "$OUT/mesa-src/docs/license.rst"
    printf '\n--- Copyright notices ---\n'
    (git -C "$OUT/mesa-src" grep -I -h -i -E '^[[:space:]/*#;-]*copyright' -- src include || test "$?" = 1) | sort -u
    (git -C "$OUT/panvk-src" grep -I -h -i 'copyright' -- patches || test "$?" = 1) | sort -u
    printf '\n--- Additional source terms ---\n'
    (cd "$OUT/mesa-src" && git ls-files src include | python3 "$ROOT/scripts/source-terms.py")
    (cd "$OUT/panvk-src" && git ls-files patches | python3 "$ROOT/scripts/source-terms.py")
} > "$OUT/NOTICES.txt"
test -s "$OUT/NOTICES.txt"
