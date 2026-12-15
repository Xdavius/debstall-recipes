pkgname=debian-fastforward-repo
pkgver=1.0
pkgrel=1
pkgdesc='Fast Forward APT repositories for Debian 13 with priority 100'
maintainer=('Xdavius <66792063+Xdavius@users.noreply.github.com>')
arch=('all')
compatible=('debian:trixie')
clean_build=false
url='https://fastforward.debian.net/'

apt_repo_url='https://deb.fastforward.debian.net/debian-fastforward/'
apt_repo_suite='trixie-fastforward trixie-fastforward-security trixie-fastforward-updates trixie-fastforward-backports'
apt_repo_components=('main' 'contrib' 'non-free' 'non-free-firmware')
apt_repo_key='fastforward-archive-keyring.gpg'
apt_repo_packages=()

backup=(
    'etc/apt/sources.list.d/debian-fastforward-repo.sources'
    'etc/apt/preferences.d/debian-fastforward-repo.pref'
)
source=("$apt_repo_key" 'debian-fastforward-repo.pref')
sha256sums=(
    'e43b2bb5ecc6f2593c73cb6058bca6fae4fb473162303ed2a8c26faf1d1c6773'
    'e67e16079977767293631d5c37d23b3ff53decc8ca2cae24efca6995152a2ac3'
)

package() {
    install -Dm644 "$srcdir/debian-fastforward-repo.pref" \
        "$pkgdir/etc/apt/preferences.d/debian-fastforward-repo.pref"
}
