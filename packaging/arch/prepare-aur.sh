#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Nathan A Chadwick
# SPDX-License-Identifier: MIT
#
# Prepare AUR-ready package directories for a published GitHub release:
#   <outdir>/mkd-freeport/{PKGBUILD,.SRCINFO}      (source build)
#   <outdir>/mkd-freeport-bin/{PKGBUILD,.SRCINFO}  (prebuilt static musl)
#
# Checksums are pinned from the release: the source tarball is downloaded and
# hashed; the binary tarballs are taken from the release SHA256SUMS file.
# Requires makepkg (Arch Linux) to generate .SRCINFO.
#
# Usage: packaging/arch/prepare-aur.sh <version> [outdir]   (default: dist/aur)
set -euo pipefail

version="${1:?usage: prepare-aur.sh <version> [outdir]}"
version="${version#v}"
outdir="${2:-dist/aur}"
url=https://github.com/monkeyking-hq/mkd-freeport
here="$(cd "$(dirname "$0")" && pwd)"

for tool in curl sha256sum makepkg; do
    command -v "$tool" >/dev/null || { echo "missing required tool: $tool" >&2; exit 1; }
done

sums="$(curl -fsSL "${url}/releases/download/v${version}/SHA256SUMS")"
sum_for() { awk -v f="$1" '$2 == f { print $1 }' <<<"$sums"; }
src_sha="$(curl -fsSL "${url}/archive/refs/tags/v${version}.tar.gz" | sha256sum | cut -d' ' -f1)"
x86_sha="$(sum_for "mkd-freeport-v${version}-x86_64-unknown-linux-musl.tar.gz")"
arm_sha="$(sum_for "mkd-freeport-v${version}-aarch64-unknown-linux-musl.tar.gz")"
[[ -n "$x86_sha" && -n "$arm_sha" ]] || { echo "binary checksums missing from SHA256SUMS" >&2; exit 1; }

mkdir -p "$outdir/mkd-freeport" "$outdir/mkd-freeport-bin"

sed -e "s/^pkgver=.*/pkgver=${version}/" \
    -e "s/^pkgrel=.*/pkgrel=1/" \
    -e "s/^sha256sums=.*/sha256sums=('${src_sha}')/" \
    "$here/PKGBUILD" > "$outdir/mkd-freeport/PKGBUILD"

sed -e "s/^pkgver=.*/pkgver=${version}/" \
    -e "s/^pkgrel=.*/pkgrel=1/" \
    -e "s/^sha256sums_x86_64=.*/sha256sums_x86_64=('${x86_sha}')/" \
    -e "s/^sha256sums_aarch64=.*/sha256sums_aarch64=('${arm_sha}')/" \
    "$here/PKGBUILD.bin" > "$outdir/mkd-freeport-bin/PKGBUILD"

for pkg in mkd-freeport mkd-freeport-bin; do
    (cd "$outdir/$pkg" && makepkg --printsrcinfo > .SRCINFO)
    echo "prepared $outdir/$pkg"
done
