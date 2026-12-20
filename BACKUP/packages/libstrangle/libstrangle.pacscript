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
pkgrel=3
arch=("amd64" "i386")
compatible=("debian:trixie")
custom_fields=("Multi-Arch: same")

autodepends=true
makedepends=("libx11-dev" "libgl-dev")
license=("GPL-3.0-or-later")

source=("https://gitlab.com/torkel104/libstrangle/-/archive/${pkgver}/${gives}-${pkgver}.tar.gz"
  "fix-compilation-gcc13.patch"
  "bump-vulkan-version.patch"
  "glibc-dlsym.patch"
  "check-dlsym.c"
)
sha256sums=("8413f260ce1ab15cd38752f67650dee2f822f858d384d6c0784a9428c23cd105"
  "722370d1076c6fe6c83056e9a2020ea6b4367a80af14d2ecdd6b5e6281a8da1d"
  "2ad79c3ff0f6e2b7e34393082fe9118dc2be23e28def3257c123ddbe4c4295e2"
  "4be4031695afcc217570b7723d2e9ae3439a03a00023f1adfb90c1a74694fdc9"
  "9e829ee7349b5a2cea08458ad18741da214cbee2929428b745f398f4c283a148"
)

prepare() {
  cd "libstrangle-${pkgver}"

  patch -p2 < "${srcdir}/fix-compilation-gcc13.patch"
  patch -p2 < "${srcdir}/bump-vulkan-version.patch"
  patch -p1 < "${srcdir}/glibc-dlsym.patch"
}

build() {
  cd "libstrangle-${pkgver}"
  make -j"${NCPU}" prefix=/usr native
}

check() {
  cd "libstrangle-${pkgver}"
  # Exercise the dlsym hook without needing a display or a GPU.
  cc -o build/check-dlsym "${srcdir}/check-dlsym.c" -ldl
  LD_PRELOAD="$PWD/build/libstrangle_native.so" build/check-dlsym || return 1
  LD_PRELOAD="$PWD/build/libstrangle_native_nodlsym.so" build/check-dlsym
}

package() {
  cd "libstrangle-${pkgver}"
  make prefix=/usr libdir="${libdir}" DESTDIR="${pkgdir}" install-common install-native
  install -Dm644 README.md "${pkgdir}/usr/share/doc/${gives}/README.md"
}
