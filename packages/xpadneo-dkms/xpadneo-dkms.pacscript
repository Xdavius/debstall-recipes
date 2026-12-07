# Mantainer: marmis <tiagodepalves@gmail.com>
# Contributor: vitor_hideyoshi <vitor.h.n.batista@gmail.com>
# Contributor: katt <magunasu.b97@gmail.com>
# Contributor: Yangtse Su <i@yangtse.me>
pkgname="xpadneo-dkms"
_gives=xpadneo
_dkmsname=hid-${_gives}
repology=("project: xpadneo")
pkgver=0.9.6
_pkgver=v${pkgver}
pkgrel=2
pkgdesc="Advanced Linux Driver for Xbox One S/X Wireless Gamepad"
arch=('any')
url='https://github.com/atar-axis/xpadneo'
license=('GPL3')
depends=('dkms' 'bluetooth' 'linux-headers-amd64')
source=("https://github.com/atar-axis/xpadneo/archive/refs/tags/${_pkgver}.tar.gz"
  "drop-etc-files.patch"
  "rename-marker.patch"
  "prerm-xpadneo"
)
sha256sums=("6fcb3376b31781a6341bf01912430bf7c3543d930dbee23915be77e7879330e3"
  "b01dea611a4ab853a63b90ae204676111675731ec68226cd3eb578f9d7cf6785"
  "4948a87c2a67d09cdc0a35b0adc48914674a7c455a613fb359bdaef231d8cb34"
  "e52f35c4c9a4a42d221b2551080f9740bc02a10f726164d0903105728a52ffdd"
)

prepare() {
    cd "${_gives}-${pkgver}/${_dkmsname}"

    # Upstream uses dkms.post_install to create modprobe and udev files in
    # /etc. In Arch, it makes more sense to create these files in /usr/lib
    # and let pacman take care of them.
    patch -p1 -i "${srcdir}/drop-etc-files.patch"

    # Set the current version in DKMS config file.
    patch -p1 -i "${srcdir}/rename-marker.patch"
    sed "s/@PACKAGE_VERSION@/${_pkgver}/" dkms.conf.in > dkms.conf
}

check() {
    # Warning if missing linux-headers for current `uname -r` kernel
    if [ ! -f "/usr/lib/modules/$(uname -r)/build/Makefile" ]
    then
        _BOLDRED='\033[1;31m'
        _RED='\033[0;31m'
        _RESET='\033[0m'
        echo -e "${_BOLDRED}WARNING:${_RED} You may be missing headers for your current kernel, DKMS packages requires them."
        echo -e "Please refer to https://wiki.archlinux.org/title/Dynamic_Kernel_Module_Support for details.${_RESET}"
    fi
}

package() {
    cd "${_gives}-${pkgver}/${_dkmsname}"

    # Module source
    install -Dm0644 -t "${pkgdir}/usr/src/${_dkmsname}-${_pkgver}/src" src/*

    # DKMS files
    install -Dm0644 -t "${pkgdir}/usr/src/${_dkmsname}-${_pkgver}" Makefile dkms.conf dkms.post_install dkms.post_remove
    install -Dm0755 -t "${pkgdir}/usr/src/${_dkmsname}-${_pkgver}" dkms.post_install dkms.post_remove

    # modprobe aliases
    install -Dm0644 -t "${pkgdir}/usr/lib/modprobe.d" etc-modprobe.d/*

    # udev rules
    install -Dm0644 -t "${pkgdir}/usr/lib/udev/rules.d" etc-udev-rules.d/*

# FIX : BECAUSE PACSTALL DOESN'T HAVE PRE_REMOVE() FUNCTION
# CREATE PRERM DEBIAN SCRIPT

install -Dm0755 "${srcdir}/prerm-xpadneo" "${pkgdir}/DEBIAN/prerm"

}

post_install() {

set -e

DKMS_NAME=hid-xpadneo
DKMS_VERSION=v0.9.6

dkms add -m ${DKMS_NAME} -v ${DKMS_VERSION}
dkms build -m ${DKMS_NAME} -v ${DKMS_VERSION} && dkms install -m ${DKMS_NAME} -v ${DKMS_VERSION} --force || true

}
