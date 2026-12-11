#!/usr/bin/env bash
# Copyright The Phorepoc Authors
# SPDX-License-Identifier: AGPL-3.0-only
#
# sis.sh -- the pdk's package.yml runs it after the components: the phedav SIS for PHOREPOC_ARCH
# ($PHOREPOC_BUILD/sis/dav-sync-<arch>.sis). It carries phedav.exe, Phorepoc's licence (AGPL-3.0-only + the additional
# terms), the NOTICE, and the source offer, which names the one third-party library built in (mbedTLS, used under Apache-2.0).
set -eu
HERE=$(cd "$(dirname "$0")/.." && pwd)
ARCH=${PHOREPOC_ARCH:-arm}
if [ "$ARCH" = arm ]; then KEYS="phedav"; AFL=--arm; else KEYS="phedav_x32"; AFL=; fi
LIC=
for f in "$HERE/LICENSE" "$HERE/ADDITIONAL-TERMS.md" "$HERE/NOTICE" "$HERE/SOURCE-OFFER.txt"; do
  b=$(basename "$f"); case $b in *.txt|*.md) ;; *) b=$b.txt;; esac
  LIC="$LIC --file $f=!:/resource/dav-sync/$b"
done
mkdir -p "$PHOREPOC_BUILD/sis"
python3 "$PHOREPOC_PDK/tools/make_sis.py" $KEYS $AFL --unsigned --version "${PHOREPOC_PACKAGE_VERSION:-1.0.0}" \
  --name "phedav (CardDAV and CalDAV sync)" --vendor Phorepoc $LIC \
  --out "$PHOREPOC_BUILD/sis/dav-sync-$ARCH.sis"
