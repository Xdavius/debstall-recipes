pkgbase="rust-bin"
pkgver="1.100.1"
pkgrel="1"
pkgdesc="Native Rust toolchain from verified upstream binary components"
arch=("amd64" "i386")
compatible=("debian:trixie")
# Compiler executables for different architectures cannot share /usr/bin.
multiarch=false
autodepends=true
private_libdirs=("_rust-stage/usr/lib")
repology=("project: rust")
url="https://www.rust-lang.org/"
license=("MIT" "Apache-2.0")
maintainer=("xdavius <xdavius@github.com>" "aKqir24 <aKqir24@github.com>")
makedepends=("zlib1g-dev")
pkgname=("rustc" "cargo" "rustfmt" "rust-clippy" "rust-src" "libstd-rust-dev")

source=("https://static.rust-lang.org/dist/rust-src-${pkgver}.tar.xz")
sha256sums=("7fa2b6310c255785f6567c5745b38a7c75070703f777d0c8c53a867019b31128")

source_amd64=(
  "https://static.rust-lang.org/dist/rustc-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/rust-std-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/cargo-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/rustfmt-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/clippy-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
)
sha256sums_amd64=("e8e8f0a79da23a7526aea34f2da59e96ea8f51e4ef5e5a3831f71f41e63a495e"
  "27c6ff8ce7d6a968dc98c74e0c214a92a1e7b61d7c2b027189040bc649a4bdc1"
  "f0a81f7ea2e3238e85fadb3b9f5bc03111ed368697a04dd350567f6ed836d638"
  "26c96dbf9253c9be9c340233d91ca9e385095335fd8a97a2698373e188620461"
  "b52b5e99cefde12a46f861c39f335a4fc441e5c56bddf1f4884536ebf29a6fd7")

source_i386=(
  "https://static.rust-lang.org/dist/rustc-${pkgver}-i686-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/rust-std-${pkgver}-i686-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/cargo-${pkgver}-i686-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/rustfmt-${pkgver}-i686-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/clippy-${pkgver}-i686-unknown-linux-gnu.tar.xz"
)
sha256sums_i386=("8754f7253381f0077af902f4c2d5ae5ae9488746ded20905cbd75b059d3c1ff2"
  "886ccdf09509dfed05f40ec33eba7864a1a4a7c97d4a33ae57e5212d64c13b31"
  "b6d6c314dd1ac22f0fc717bc1eadb31958ee4887041200cfe7b714484e6860ae"
  "b015fe1f7a46d801170d8197dcaa569b00c424b02d891c1ff739cb9b001e789c"
  "8ac0f2ed49bf9500bf2107f94b2d3cbd2aec24e641017d50391f70a676c52b46")

_rust_target() {
  case "$CARCH" in
    amd64) printf '%s\n' x86_64-unknown-linux-gnu ;;
    i386) printf '%s\n' i686-unknown-linux-gnu ;;
    *) printf 'Unsupported native Rust architecture: %s\n' "$CARCH" >&2; return 1 ;;
  esac
}

_rust_copy_component() {
  local archive="$1" component="$2" destination="$3" suffix entry
  suffix="-$(_rust_target)" || return 1
  [[ $archive != rust-src ]] || suffix=''
  local payload="${srcdir}/${archive}-${pkgver}${suffix}/${component}"
  [[ -f $payload/manifest.in ]] || return 1
  mkdir -p "$destination"
  for entry in "$payload/"*; do
    [[ ${entry##*/} != manifest.in ]] || continue
    cp -a --no-preserve=ownership -- "$entry" "$destination/" || return 1
  done
}

prepare() {
  local target
  target="$(_rust_target)" || return 1
  # Staging only resolves the private compiler/LLVM libraries for shlibdeps.
  # Package payloads are copied separately; installer bookkeeping is never shipped.
  _rust_copy_component rustc rustc "${srcdir}/_rust-stage/usr" || return 1
  _rust_copy_component rust-std "rust-std-${target}" "${srcdir}/_rust-stage/usr"
}

_rust_package() {
  local archive="$1" component="$2" target
  target="$(_rust_target)" || return 1
  [[ $component != rust-std ]] || component="rust-std-${target}"
  _rust_copy_component "$archive" "$component" "${pkgdir}/usr" || return 1
  # Common Rust notices belong to rustc, never to several different packages.
  if [[ $pacname != rustc ]]; then
    rm -rf -- "${pkgdir}/usr/share/doc/rust"
  fi
  mkdir -p "${pkgdir}/usr/share/doc/${pacname}"
  install -m644 "${srcdir}/rustc-${pkgver}-${target}/LICENSE-MIT" \
    "${pkgdir}/usr/share/doc/${pacname}/copyright" || return 1
  install -m644 "${srcdir}/rustc-${pkgver}-${target}/LICENSE-APACHE" \
    "${pkgdir}/usr/share/doc/${pacname}/LICENSE-APACHE"
}

package_rustc() {
  pkgdesc="Rust compiler, Rustdoc and private compiler/LLVM libraries"
  depends=("libstd-rust-dev=${pkgver}-pacstall${pkgrel}" "gcc" "libc6-dev")
  _rust_package rustc rustc
}

package_cargo() {
  pkgdesc="Rust package manager"
  depends=("rustc=${pkgver}-pacstall${pkgrel}")
  _rust_package cargo cargo
}

package_rustfmt() {
  pkgdesc="Rust source code formatter"
  depends=("rustc=${pkgver}-pacstall${pkgrel}" "cargo=${pkgver}-pacstall${pkgrel}")
  _rust_package rustfmt rustfmt-preview
}

package_rust-clippy() {
  pkgdesc="Rust lints"
  depends=("rustc=${pkgver}-pacstall${pkgrel}" "cargo=${pkgver}-pacstall${pkgrel}")
  _rust_package clippy clippy-preview
}

package_rust-src() {
  pkgdesc="Rust standard library sources"
  arch=("all")
  autodepends=false
  _rust_package rust-src rust-src
}

package_libstd-rust-dev() {
  pkgdesc="Rust standard library for the native architecture"
  coinstallable=true
  _rust_package rust-std rust-std
}
