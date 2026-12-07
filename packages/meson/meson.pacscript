# Maintainer: Jan Alexander Steffens (heftig) <heftig@archlinux.org>
# Maintainer: Levente Polyak <anthraxx[at]archlinux[dot]org>
# Contributor: Anatol Pomozov <anatol dot pomozov at gmail>
pkgname="meson"
gives="meson"
repology=("project: meson")
pkgver="1.4.0"
pkgrel="3"
pkgdesc="High productivity build system"
url="https://mesonbuild.com/"
arch=("any")
license=("Apache")

makedepends=(
  "python3-build"
  "python3-installer"
  "python3-setuptools"
  "python3-wheel"
  "ninja-build"
  "python3-tqdm"
  "python3-typing-extensions"
)

source=("https://github.com/mesonbuild/meson/releases/download/${pkgver}/meson-${pkgver}.tar.gz"
  "0001-Skip-broken-tests.patch"
  "0002-unittests-Add-a-helper-for-copying-source-trees.patch"
  "0003-tests-Fix-unit-tests-with-high-parallelism.patch"
  "0004-Revert-rust-recursively-pull-proc-macro-dependencies.patch"
  "arch-meson"
  "cross-lib32"
  "native-clang"
)
sha256sums=("8fd6630c25c27f1489a8a0392b311a60481a3c161aa699b330e25935b750138d"
  "acf95b44ff0f42d4552c309e0c4defab69954b23eaef3deafa119c38dee6c15a"
  "d11841ba7a1dac0311d9903fabb36883dc0776104beb03c36108db7df7bbec89"
  "ed6702ba7b926f7ad9fcbe1484265d2a65380adabdbcca6de27a4b6e0833661a"
  "455223aec8e8754e0874b13594984a23259a149869732cf0b6381fb9676a439a"
  "43e76c3f895c185f88fa2a1b23ef87d6c5a2a2b32a2e83b947b5439034c436ed"
  "47e6b7d18f2fbde2edd5674c812b9d4a279feb6d7f947310736c39cde28f8831"
  "a1fa7d0c3113776337a7e875a35d7cf625000d98024ad4537af23f719c50bfa4"
)

prepare() {
  cd "meson-${pkgver}"




  # Pass tests
  patch -Np1 -i "${srcdir}/0001-Skip-broken-tests.patch"

  # https://github.com/mesonbuild/meson/pull/12937
  patch -Np1 -i "${srcdir}/0002-unittests-Add-a-helper-for-copying-source-trees.patch"
  patch -Np1 -i "${srcdir}/0003-tests-Fix-unit-tests-with-high-parallelism.patch"

  # Fix lib32-mesa
  patch -Np1 -i "${srcdir}/0004-Revert-rust-recursively-pull-proc-macro-dependencies.patch"
}

build() {
  cd "meson-${pkgver}"
  python3 -m build --wheel --no-isolation
}

check() (
  export LC_CTYPE=en_US.UTF-8 CPPFLAGS= CFLAGS= CXXFLAGS= LDFLAGS=
  ./run_tests.py --failfast
)

package() {
  cd "meson-${pkgver}"
  python3 -m installer --destdir="${pkgdir}" dist/*.whl

  install -d "${pkgdir}/usr/share/vim/vimfiles"
  cp -rt "${pkgdir}/usr/share/vim/vimfiles" data/syntax-highlighting/vim/*/

  install -Dm644 data/shell-completions/bash/* -t "${pkgdir}/usr/share/bash-completion/completions"
  install -Dm644 data/shell-completions/zsh/*  -t "${pkgdir}/usr/share/zsh/site-functions"


  install -D "${srcdir}/arch-meson" -t "${pkgdir}/usr/bin"

  install -Dm644 "${srcdir}/cross-lib32" "${pkgdir}/usr/share/meson/cross/lib32"
  install -Dm644 "${srcdir}/native-clang" "${pkgdir}/usr/share/meson/native/clang"
}
