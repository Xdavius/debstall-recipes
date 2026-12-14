pkgbase=debstall
pkgname=('makedebpkg' 'debstall')
pkgver=7.4.1
pkgrel=1
pkgdesc='Debian package builder and management frontend'
url='https://github.com/Xdavius/debstall'
arch=('all')
multiarch=false
compatible=('debian:trixie')
license=('GPL-3.0-or-later')
maintainer=('Xdavius <Xdavius@users.noreply.github.com>')
makedepends=('make' 'gettext')
source=("client::git+https://github.com/Xdavius/debstall.git#tag=v${pkgver}")
sha256sums=('SKIP')

package_makedebpkg() {
    pkgdesc='Standalone Debian package builder for pacscripts'
    depends=(
        'arch-test' 'aptitude' 'bash' 'bubblewrap' 'build-essential'
        'ca-certificates' 'curl' 'debian-archive-keyring' 'distro-info-data'
        'git' 'iputils-ping' 'jq' 'mmdebstrap' 'sudo' 'uidmap'
        'unzip' 'wget' 'zstd'
    )
    make -C client/apps/makedebpkg install DESTDIR="$pkgdir"
    if [[ -f $pkgdir/etc/makedebpkg.conf ]] &&
        ! grep -qsFx /etc/makedebpkg.conf "$pkgdir/DEBIAN/conffiles"; then
        printf '%s\n' /etc/makedebpkg.conf >> "$pkgdir/DEBIAN/conffiles"
    fi
}

package_debstall() {
    pkgdesc='Command-line frontend for Debstall recipes and APT'
    depends=("makedebpkg>=${pkgver}-pacstall${pkgrel}" 'apt' 'bash' 'gettext' 'python3-apt' 'sudo')
    backup=('usr/share/debstall/repo/debstallrepo' 'usr/share/debstall/repo/update')
    make -C client/apps/debstall install DESTDIR="$pkgdir"
}
