# Arch Linux (AUR) Packaging (`mkd-freeport`)

- `PKGBUILD` builds from the GitHub release source tarball against the system
  toolchain (`cargo build --frozen --release`, `cargo test --frozen --release`)
  and installs the binary, man page, Bash/Zsh/Fish completions, and license.
- `PKGBUILD.bin` installs the prebuilt static musl binaries from the release
  (`mkd-freeport-bin`, provides/conflicts `mkd-freeport`).

The checked-in recipes use `sha256sums=('SKIP')` so CI can verify them against
the current tree. Generate pinned, AUR-ready copies for a published release:

```bash
packaging/arch/prepare-aur.sh 0.4.0 dist/aur
```

## Publishing to the AUR

One-time: create an AUR account, add an SSH public key, then for each package:

```bash
git clone ssh://aur@aur.archlinux.org/mkd-freeport.git aur-mkd-freeport
cp dist/aur/mkd-freeport/PKGBUILD dist/aur/mkd-freeport/.SRCINFO aur-mkd-freeport/
cd aur-mkd-freeport
namcap PKGBUILD
makepkg -si
git add PKGBUILD .SRCINFO
git commit -m "Update to 0.4.0"
git push
```

Repeat with `mkd-freeport-bin` for the prebuilt package. Once published, Omarchy
users can install with `omarchy pkg aur add mkd-freeport`.
