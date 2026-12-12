pkgname=nvidia-cuda-repo
pkgver=1.1
pkgrel=2
pkgdesc='NVIDIA CUDA APT repository for Debian 13'
maintainer=('Xdavius <66792063+Xdavius@users.noreply.github.com>')
arch=('amd64')
clean_build=false
compatible=('debian:trixie')
url='https://developer.nvidia.com/cuda-downloads'
conflicts=('cuda-keyring')

apt_repo_url='https://developer.download.nvidia.com/compute/cuda/repos/debian13/x86_64/'
apt_repo_key='cuda-archive-keyring.gpg'
apt_repo_packages=(
    'nvidia-open: Driver with open kernel modules'
    'cuda-drivers: Driver with proprietary kernel modules'
    'cuda-toolkit: CUDA development toolkit'
)

source=("$apt_repo_key")
sha256sums=('77f0992eb9dfa444422b86e9857599df03172b2b0f9cf58047bc49ff66034bbe')
