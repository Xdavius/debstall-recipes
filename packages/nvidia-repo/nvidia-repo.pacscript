pkgname=nvidia-repo
pkgver=1.1
pkgrel=5
pkgdesc='NVIDIA DRIVERS and CUDA APT repository'
maintainer=('Xdavius <66792063+Xdavius@users.noreply.github.com>')
arch=('amd64')
clean_build=false
compatible=('debian:bookworm' 'debian:trixie')
url='https://developer.nvidia.com/cuda-downloads'
conflicts=('cuda-keyring' 'nvidia-cuda-repo')
replaces=('nvidia-cuda-repo')
optdepends=('linux-headers-amd64: Debian amd64 kernel headers for NVIDIA DKMS')

case "${CDISTRO:-}" in
    debian:bookworm)
        apt_repo_url='https://developer.download.nvidia.com/compute/cuda/repos/debian12/x86_64/'
        apt_repo_key='cuda-archive-keyring-debian12.gpg'
        ;;
    debian:trixie)
        apt_repo_url='https://developer.download.nvidia.com/compute/cuda/repos/debian13/x86_64/'
        apt_repo_key='cuda-archive-keyring.gpg'
        ;;
esac

apt_repo_packages=(
    'nvidia-open: Driver with open kernel modules'
    'cuda-drivers: Driver with proprietary kernel modules'
    'cuda-toolkit: CUDA development toolkit'
)

source=('cuda-archive-keyring-debian12.gpg' 'cuda-archive-keyring.gpg')
sha256sums=(
    '25100d6f2eccaee7d6719a70e3c0c6145064aa9edc2c32148f693ac4c524a376'
    '77f0992eb9dfa444422b86e9857599df03172b2b0f9cf58047bc49ff66034bbe'
)
