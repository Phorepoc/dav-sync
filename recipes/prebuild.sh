#!/usr/bin/env bash
# Copyright The Phorepoc Authors
# SPDX-License-Identifier: AGPL-3.0-only
#
# prebuild.sh -- the pdk's package.yml runs it in the toolchain container before the components. The repository is mounted
# read-only there, and symbian/phedav.mmp reaches its sources and mbedTLS by relative paths (../src, ../.deps/mbedtls), so
# this lays out a writable copy of exactly that tree under $PHOREPOC_BUILD/dav-sync (what the registry's mmp path names):
#   $PHOREPOC_BUILD/dav-sync/{include,src,symbian}   copies of the repository's folders
#   $PHOREPOC_BUILD/dav-sync/.deps/mbedtls           the pinned mbedTLS release (recipes/mbedtls.lock, SHA-256 checked)
set -eu
: "${PHOREPOC_BUILD:?}"
HERE=$(cd "$(dirname "$0")/.." && pwd)
. "$HERE/recipes/mbedtls.lock"
OUT=$PHOREPOC_BUILD/dav-sync
mkdir -p "$OUT/.deps" "$OUT/dl"
tarball=$OUT/dl/mbedtls-$MBEDTLS_VERSION.tar.bz2
[ -f "$tarball" ] || curl -sSfL -o "$tarball" "$MBEDTLS_URL"
echo "$MBEDTLS_SHA256 *$tarball" | sha256sum -c - >/dev/null || { echo "$tarball: checksum mismatch"; rm -f "$tarball"; exit 1; }
if ! grep -q "MBEDTLS_VERSION_STRING *\"$MBEDTLS_VERSION\"" "$OUT/.deps/mbedtls/include/mbedtls/build_info.h" 2>/dev/null; then
  rm -rf "$OUT/.deps/mbedtls" "$OUT/.deps/unpack"
  mkdir -p "$OUT/.deps/unpack"
  tar -xjf "$tarball" -C "$OUT/.deps/unpack"
  mv "$OUT/.deps/unpack/mbedtls-$MBEDTLS_VERSION" "$OUT/.deps/mbedtls"
  rmdir "$OUT/.deps/unpack"
fi
for d in include src symbian; do
  rm -rf "$OUT/$d"
  cp -r "$HERE/$d" "$OUT/$d"
done
echo "dav-sync staged in $OUT (mbedTLS $MBEDTLS_VERSION)"
