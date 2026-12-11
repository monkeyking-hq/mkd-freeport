#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Nathan A Chadwick
# SPDX-License-Identifier: MIT
#
# Build a self-contained source RPM for mkd-freeport: a source tarball plus a
# vendored crates tarball, so the binary RPM builds offline in mock/COPR.
#
# Usage: packaging/rpm/make-srpm.sh [--ref <git-ref>] [--outdir <dir>]
#   --ref     git ref to package (default: HEAD)
#   --outdir  directory for the .src.rpm (default: dist/srpm)
#
# The package version is read from Cargo.toml at the selected ref.
set -euo pipefail

ref=HEAD
outdir=dist/srpm
while [[ $# -gt 0 ]]; do
    case "$1" in
        --ref) ref="$2"; shift 2 ;;
        --outdir) outdir="$2"; shift 2 ;;
        -h|--help) sed -n '5,12p' "$0"; exit 0 ;;
        *) echo "unknown argument: $1" >&2; exit 2 ;;
    esac
done

for tool in git cargo rpmbuild tar xz; do
    command -v "$tool" >/dev/null || { echo "missing required tool: $tool" >&2; exit 1; }
done

repo="$(git rev-parse --show-toplevel)"
cd "$repo"
version="$(git show "${ref}:Cargo.toml" | sed -n 's/^version = "\(.*\)"$/\1/p' | head -n1)"
[[ -n "$version" ]] || { echo "could not read version from Cargo.toml at ${ref}" >&2; exit 1; }
name=mkd-freeport

mkdir -p "$outdir"
outdir="$(cd "$outdir" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/SOURCES" "$work/SPECS"

git archive --format=tar --prefix="${name}-${version}/" "$ref" | gzip -9n > "$work/SOURCES/${name}-${version}.tar.gz"

tar -xzf "$work/SOURCES/${name}-${version}.tar.gz" -C "$work"
(
    cd "$work/${name}-${version}"
    cargo vendor --locked --versioned-dirs vendor >/dev/null
    tar --sort=name --owner=0 --group=0 --numeric-owner -cJf "$work/SOURCES/${name}-${version}-vendor.tar.xz" vendor
)

sed "s/^Version:.*/Version:        ${version}/" packaging/rpm/${name}.spec > "$work/SPECS/${name}.spec"

rpmbuild -bs "$work/SPECS/${name}.spec" \
    --define "_topdir $work" \
    --define "_sourcedir $work/SOURCES" \
    --define "_srcrpmdir $outdir"

ls -1 "$outdir"/${name}-${version}-*.src.rpm
