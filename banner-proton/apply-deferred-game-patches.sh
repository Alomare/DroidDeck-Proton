#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root/wine"
apply() {
  local p=$1
  echo "deferred game patch: $(basename "$p")"
  patch -Np1 --forward < "$p"
}
apply "$root/patches/wine-hotfixes/pending/ntdll-arm64ec-extended-eflags-and-non-image-views.patch"
apply "$root/patches/wine-hotfixes/pending/TEST-valve-winedmo-newer-ffmpeg.patch"
if [ -f "$root/FEX/CMakeLists.txt" ]; then
  cd "$root/FEX"
  for p in "$root"/patches/fex/*.patch; do
    echo "FEX patch: $(basename "$p")"
    patch -Np1 --forward < "$p"
  done
  # FEX's rpmalloc is a submodule of its own, out of reach of the series above.
  for p in "$root"/patches/fex/rpmalloc/*.patch; do
    echo "FEX rpmalloc patch: $(basename "$p")"
    patch -d External/rpmalloc -Np1 --forward < "$p"
  done
fi
