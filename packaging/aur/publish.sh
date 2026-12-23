#!/bin/bash
set -euo pipefail

version=${1:?usage: publish.sh VERSION GIT_REMOTE}
remote=${2:?usage: publish.sh VERSION GIT_REMOTE}
here=$(cd "$(dirname "$0")" && pwd)
url="https://github.com/OneNoted/grayscale/releases/download/v$version/grayscale-$version-linux-x86_64.tar.gz.sha256"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$here/PKGBUILD" "$work/"
cd "$work"

digest=$(curl -fsSL "$url" | cut -d' ' -f1)
[[ $digest =~ ^[0-9a-f]{64}$ ]] || { echo "publish: no digest for $version" >&2; exit 1; }
[ "$(sed -n 's/^pkgver=//p' PKGBUILD)" = "$version" ] || sed -i 's/^pkgrel=.*/pkgrel=1/' PKGBUILD
sed -i "s/^pkgver=.*/pkgver=$version/; s/^sha256sums=.*/sha256sums=('$digest')/" PKGBUILD

makepkg --nodeps --noconfirm
makepkg --printsrcinfo > .SRCINFO

git clone -q "$remote" aur
cp PKGBUILD .SRCINFO aur/
cd aur
git add PKGBUILD .SRCINFO
if git diff --cached --quiet; then
  echo "The AUR already has this version"
  exit 0
fi
git -c user.name="Jonatan Jonasson" -c user.email="notes@madeingotland.com" commit -qm "Update to $(sed -n 's/^\tpkgver = //p' .SRCINFO)-$(sed -n 's/^\tpkgrel = //p' .SRCINFO)"
git push -q origin HEAD:master
echo "Published $(git log -1 --format=%s)"
