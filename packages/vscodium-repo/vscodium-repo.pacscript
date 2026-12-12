pkgname=vscodium-repo
pkgver=1.0
pkgrel=1
pkgdesc='VSCodium APT repository'
maintainer=('Xdavius <66792063+Xdavius@users.noreply.github.com>')
arch=('amd64' 'arm64' 'armhf')
compatible=('debian:bookworm' 'debian:trixie')
clean_build=false
url='https://repo.vscodium.dev/'

apt_repo_url='https://repo.vscodium.dev/deb/'
apt_repo_suite='vscodium'
apt_repo_components=('main')
apt_repo_key='vscodium-archive-keyring.gpg'
apt_repo_packages=(
    'codium: VSCodium stable'
    'codium-insiders: VSCodium Insiders'
)

source=("$apt_repo_key")
sha256sums=('903df70d6b117fe9bd25de5456be3ac5ea45fed3220499e9521cda2cd064e92f')
