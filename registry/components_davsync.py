# Copyright The Phorepoc Authors
# SPDX-License-Identifier: AGPL-3.0-only

r"""components_davsync -- the dav-sync package's components (merged into core's registry when this repository is built:
PHOREPOC_ADAPTATIONS=<board adaptations>:<path to dav-sync>, see the pdk's tools/emitter/paths.py).

phedav is an Open C console program. symbian/phedav.mmp reaches the core (../src) and mbedTLS (../.deps/mbedtls) by
relative paths, so recipes/prebuild.sh stages a writable copy of that tree under $PHOREPOC_BUILD/dav-sync (the mounted
repository is read-only) and the entries below point at the staged mmp. Nothing is in an OS image: phedav ships as a SIS
(recipes/sis.sh), so every key here is installed, not a ROM component.

    phe component build -arch arm phedav          (x32: phedav_x32)
"""
import os

from paths import BUILD  # noqa: E402

_MMP = os.path.join(BUILD, "dav-sync", "symbian", "phedav.mmp")

COMPONENTS = {
    # ARM: Phorepoc mode (phones); a 256 KB stack for the TLS handshake (mbedTLS)
    "phedav": dict(mmp=_MMP, cdriver=True, allow_wsd=True, static_ctors=True, rtti=False, import_typeinfo=False,
                   defs=["__SOFTFP="], stack=0x40000),
    # x32 (PCs, virtual machines). No switch lookup tables: GCC addresses mbedTLS's CSWTCH tables as `table - first case`,
    # which goes below 0 on x32 (R_X86_64_32 out of range at link time)
    "phedav_x32": dict(mmp=_MMP, rom="phedav.exe", cdriver=True, allow_wsd=True, static_ctors=True, rtti=False,
                       import_typeinfo=False, defs=["__SOFTFP="], stack=0x40000, flags=["-fno-tree-switch-conversion"]),
}

# installed, so loaded from RAM: the loader validates each image (see the pdk's tools/make_sis.py)
for _c in COMPONENTS.values():
    _c.setdefault("sis", True)
