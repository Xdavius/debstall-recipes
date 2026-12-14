pkgname=debian-backports-repo
pkgver=1.0
pkgrel=1
pkgdesc='Official Debian 13 Backports APT repository'
maintainer=('Xdavius <66792063+Xdavius@users.noreply.github.com>')
arch=('all')
compatible=('debian:trixie')
clean_build=false
url='https://backports.debian.org/'

apt_repo_url='https://deb.debian.org/debian/'
apt_repo_suite='trixie-backports'
apt_repo_components=('main')
apt_repo_key='archive-key-13.asc'
apt_repo_packages=()

source=("$apt_repo_key")
sha256sums=('6f1d277429dd7ffedcc6f8688a7ad9a458859b1139ffa026d1eeaadcbffb0da7')
