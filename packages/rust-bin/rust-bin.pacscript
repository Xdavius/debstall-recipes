pkgbase="rust-bin"
pkgver="1.93.1"
pkgrel=2
pkgdesc="Native Rust toolchain from verified upstream binary components"
arch=("amd64" "i386")
compatible=("debian:trixie")
# Compiler executables for different architectures cannot share /usr/bin.
multiarch=false
repology=("project: rust")
url="https://www.rust-lang.org/"
license=("MIT" "Apache-2.0")
maintainer=("xdavius <xdavius@github.com>" "aKqir24 <aKqir24@github.com>")
makedepends=("dpkg-dev" "binutils" "zlib1g-dev")
pkgname=("rustc" "cargo" "rustfmt" "rust-clippy" "rust-src" "libstd-rust-dev")

source=("https://static.rust-lang.org/dist/rust-src-${pkgver}.tar.xz")
sha256sums=("7ade6b2ef03a3b7a614d54df6637a97d18144690bd49daab63bd4b22e0e6bac0")

source_amd64=(
  "https://static.rust-lang.org/dist/rustc-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/rust-std-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/cargo-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/rustfmt-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/clippy-${pkgver}-x86_64-unknown-linux-gnu.tar.xz"
)
sha256sums_amd64=(
  "b9db2636f5a101c4cdaf46a26f8a0c8e4b5767ecdb02ae9c7ccc3ead577732bc"
  "82c4e41268f1741e4eb68796aeb6ca5042406ae858dd56144155c4ef8d87d8b6"
  "dbf12e8fd2a245a6bdd9f6c8df267cb2c25b0c56866ee91d8321337df0a00ddb"
  "2ad6fa7ad2b5e42e1ca39299039ea0110b8cb2a45847553e4cbab82181a351e0"
  "60c0ce83ecc1700de724404a928c30d096c178a610c6707d4f06cee25284cc02"
)

source_i386=(
  "https://static.rust-lang.org/dist/rustc-${pkgver}-i686-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/rust-std-${pkgver}-i686-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/cargo-${pkgver}-i686-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/rustfmt-${pkgver}-i686-unknown-linux-gnu.tar.xz"
  "https://static.rust-lang.org/dist/clippy-${pkgver}-i686-unknown-linux-gnu.tar.xz"
)
sha256sums_i386=(
  "32ea9b7bd22a2ce72623165180f515d7ec16551c0e7fcc52014cc14df35ed820"
  "5da891898d3ddbbb6c3306a9b3b2c63b1b36b1b6bf54936a77eac0840206c12e"
  "10cb7df4b0fbdb0b8566f8194f340c1220e178280dde518d8c85e857cf4ad9c8"
  "db97e2120beb3f8cf6cd9038d1c53de7b1cf2799bae3b0672ceec2437a4837e6"
  "457c2a85a7f24f6149b3e0f38dd24e91a95f608da7763e4fdf40f2c6632a7a3e"
)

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
  local archive="$1" component="$2" target library shlibs dependency
  local -a libraries=() runtime=()
  target="$(_rust_target)" || return 1
  case "$pacname" in rust-src|libstd-rust-dev) depends=() ;; esac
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
    "${pkgdir}/usr/share/doc/${pacname}/LICENSE-APACHE" || return 1

  if [[ $pacname == libstd-rust-dev ]]; then
    custom_fields=("Multi-Arch: same")
    declare -p custom_fields >> "$safeenv"
  else
    printf 'unset custom_fields\n' >> "$safeenv"
  fi
  if [[ $pacname != rust-src ]]; then
    while IFS= read -r -d '' library; do
      readelf -h "$library" >/dev/null 2>&1 || continue
      libraries+=("-e${library}")
    done < <(find "${pkgdir}/usr" -type f \( -perm /111 -o -name '*.so*' \) -print0)
    if ((${#libraries[@]})); then
      mkdir -p "${srcdir}/debian"
      printf 'Source: rust-bin\n\nPackage: %s\nArchitecture: any\n' "$pacname" > "${srcdir}/debian/control"
      cd "$srcdir" || return 1
      # Upstream private Rust/LLVM libraries have no Debian shlibs records.
      # Their provider is either this package or the exact-version rustc dependency.
      shlibs="$(dpkg-shlibdeps --ignore-missing-info -O \
        -l"${srcdir}/_rust-stage/usr/lib" "${libraries[@]}")" || return 1
      [[ $shlibs == shlibs:Depends=* ]] || return 1
      IFS=',' read -ra runtime <<< "${shlibs#shlibs:Depends=}"
      for dependency in "${runtime[@]}"; do
        dependency="$(sed -E 's/[()]//g; s/[[:space:]]//g' <<< "$dependency")"
        [[ -z $dependency ]] || depends+=("$dependency")
      done
    fi
  fi
  declare -p depends >> "$safeenv"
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
  _rust_package rust-src rust-src
}

package_libstd-rust-dev() {
  pkgdesc="Rust standard library for the native architecture"
  _rust_package rust-std rust-std
}
