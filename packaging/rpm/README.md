# Fedora & EPEL RPM Packaging (`mkd-freeport`)

## Direct `.rpm` from GitHub Releases

Prebuilt `x86_64` and `aarch64` `.rpm` packages (using static musl binaries) are attached to every GitHub Release and tested on `fedora:latest` and `almalinux:9`.

## Building SRPM / COPR for Fedora & EPEL 9/10

`mkd-freeport.spec` performs an offline vendored build against the target distro's system `cargo`/`rustc` and glibc. `make-srpm.sh` produces the source tarball, the vendored crates tarball, and the `.src.rpm` in one step (version read from `Cargo.toml` at the chosen ref):

```bash
packaging/rpm/make-srpm.sh --ref v0.4.0 --outdir dist/srpm
rpmbuild --rebuild dist/srpm/mkd-freeport-0.4.0-*.src.rpm
```

## Fedora COPR

`.copr/Makefile` is the COPR `make_srpm` entry point, so COPR can build directly from this repository.

One-time setup (requires a Fedora account and an API token in `~/.config/copr` from https://copr.fedorainfracloud.org/api/):

```bash
copr-cli create mkd-freeport \
  --chroot fedora-42-x86_64 --chroot fedora-42-aarch64 \
  --chroot fedora-43-x86_64 --chroot fedora-43-aarch64 \
  --chroot fedora-rawhide-x86_64 --chroot fedora-rawhide-aarch64 \
  --chroot epel-9-x86_64 --chroot epel-9-aarch64 \
  --chroot epel-10-x86_64 --chroot epel-10-aarch64 \
  --description "Discover and reserve TCP/UDP ports for scripts and AI agents"
copr-cli add-package-scm mkd-freeport --name mkd-freeport \
  --clone-url https://github.com/monkeyking-hq/mkd-freeport.git \
  --commit v0.4.0 --method make_srpm --spec packaging/rpm/mkd-freeport.spec
copr-cli build-package mkd-freeport --name mkd-freeport
```

Alternatively, upload a locally built SRPM: `copr-cli build mkd-freeport dist/srpm/mkd-freeport-*.src.rpm`.

Install:

```bash
sudo dnf copr enable <copr-owner>/mkd-freeport
sudo dnf install mkd-freeport
```
