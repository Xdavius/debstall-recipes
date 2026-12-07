# Maintainer: core_contingency <ccontingency(at)gmail(dot)com>
# Maintainer: Quentin Bouvet <qbouvet[at]outlook(dot)com>
# Contributor: ScarecrowDM <diego(dot)busnelli@hotmail(dot)com>
# Contributor: Alex Xu (Hello71) <alex_y_xu@yahoo.ca>
# Contributor: pyamsoft <pyam(dot)soft(at)gmail(dot)com>
pkgname="libstrangle"
gives="libstrangle"
pkgdesc="Simple FPS Limiter"
repology=("project: libstrangle")
pkgver=0.1.1
pkgrel=2
arch=('amd64')

provides=(libstrangle:i386)
makedepends=('git' 'libx11-dev' 'mesa-common-dev' 'crossbuild-essential-i386' 'libglib2.0-dev:i386' 'g++-multilib')
depends=("glibc-2.0-dev:i386" "libglvnd-dev:i386" "glibc-2.0-dev" "libglvnd-dev")
breaks=('libstrangle')

license=('GPL3')

source=("https://gitlab.com/torkel104/libstrangle/-/archive/${pkgver}/${gives}-${pkgver}.tar.gz"
  "fix-compilation-gcc13.patch"
  "bump-vulkan-version.patch"
  "find-dlsym.patch"
)
sha256sums=("8413f260ce1ab15cd38752f67650dee2f822f858d384d6c0784a9428c23cd105"
  "722370d1076c6fe6c83056e9a2020ea6b4367a80af14d2ecdd6b5e6281a8da1d"
  "2ad79c3ff0f6e2b7e34393082fe9118dc2be23e28def3257c123ddbe4c4295e2"
  "07c31bd0906ef5ad611ca74fdfa790fbe0adec97ef2e5e99bfd993f18f00b221"
)

prepare() {
  cd "libstrangle-${pkgver}"

    sed -i -e '/ldconfig/d' makefile
    patch -p2 < "${srcdir}/fix-compilation-gcc13.patch"
    patch -p2 < "${srcdir}/bump-vulkan-version.patch"
    patch -p2 < "${srcdir}/find-dlsym.patch"
}

build() {
  cd "libstrangle-${pkgver}"
    
    make prefix=/usr
}

package() {
  cd "libstrangle-${pkgver}"
    
    make prefix=/usr DESTDIR="${pkgdir}" install-common install-32 install-64 install-ld

    # Install the README.md locally
    install -d "${pkgdir}/usr/share/doc/${gives}"
    install -m644 -t "${pkgdir}/usr/share/doc/${gives}" README.*
}

post_install() {
  ldconfig
}

post_upgrade() {
  post_install
}
