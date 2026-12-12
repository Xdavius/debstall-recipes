pkgname=brave-repo
pkgver=1.0
pkgrel=1
pkgdesc='Official Brave Browser stable APT repository'
maintainer=('Xdavius <66792063+Xdavius@users.noreply.github.com>')
arch=('amd64' 'arm64')
compatible=('debian:bookworm' 'debian:trixie')
clean_build=false
url='https://brave.com/linux/'

apt_repo_url='https://brave-browser-apt-release.s3.brave.com/'
apt_repo_suite='stable'
apt_repo_components=('main')
apt_repo_key='brave-browser-archive-keyring.gpg'
apt_repo_packages=('brave-browser: Brave Browser stable')

source=("$apt_repo_key")
sha256sums=('c85e85aa3d1783ffaa649ee8dbbc22af7f87192d304602d37e3018226b394788')
