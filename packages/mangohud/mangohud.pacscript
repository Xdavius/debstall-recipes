pkgname="mangohud"
repology=("project: mangohud")
pkgver="0.8.4"
pkgrel=1
pkgdesc="Vulkan/OpenGL overlay for monitoring FPS, temperatures and GPU load"
url="https://github.com/flightlessmango/MangoHud"
arch=("amd64" "i386")
compatible=("debian:trixie")
license=("MIT")
maintainer=("xdavius <xdavius@github.com>")
custom_fields=("Multi-Arch: same")
external_connection=true

source=("@${pkgname}~${pkgver}::https://github.com/flightlessmango/MangoHud/archive/refs/tags/v${pkgver}.tar.gz")
sha256sums=("0f79671dbc825f33d7014088cb7750c166934ade26bbd6007a171aa2d960cd2f")
makedepends=(
  "meson" "ninja-build" "python3-mako" "pkgconf" "glslang-tools"
  "dpkg-dev" "libdbus-1-dev" "libdrm-dev" "libgl-dev" "libvulkan-dev"
  "libwayland-dev" "libx11-dev" "libxkbcommon-dev" "libxnvctrl-dev"
  "libspdlog-dev"
)
# These libraries are loaded dynamically and may not appear in shlibs:Depends.
depends=("libdbus-1-3" "libdrm2" "libxnvctrl0")

build() {
  cd "${pkgname}~${pkgver}"
  local triplet
  triplet="$(dpkg-architecture -qDEB_HOST_MULTIARCH)" || return 1
  meson setup build --prefix=/usr --libdir="lib/${triplet}" \
    -Ddynamic_string_tokens=true -Duse_system_spdlog=enabled \
    -Dwith_nvml=enabled -Dwith_xnvctrl=enabled \
    -Dwith_x11=enabled -Dwith_wayland=enabled \
    -Dmangoapp=false -Dmangohudctl=false -Dmangoplot=disabled
  meson compile -C build -j "${NCPU}"
}

package() {
  cd "${pkgname}~${pkgver}"
  DESTDIR="${pkgdir}" meson install -C build --no-rebuild

  # Let Debian resolve the ABI-specific runtime dependencies in each chroot.
  local triplet shlibs dependency
  local -a libraries=() runtime=()
  triplet="$(dpkg-architecture -qDEB_HOST_MULTIARCH)" || return 1
  for library in "${pkgdir}/usr/lib/${triplet}/mangohud/"*.so; do
    libraries+=("-e${library}")
  done
  mkdir -p debian
  printf 'Source: mangohud\n\nPackage: mangohud\nArchitecture: any\n' > debian/control
  shlibs="$(dpkg-shlibdeps -O "${libraries[@]}")" || return 1
  [[ $shlibs == shlibs:Depends=* ]] || return 1
  IFS=',' read -ra runtime <<< "${shlibs#shlibs:Depends=}"
  for dependency in "${runtime[@]}"; do
    dependency="$(sed -E 's/[()]//g; s/[[:space:]]//g' <<< "$dependency")"
    [[ -z $dependency ]] || depends+=("$dependency")
  done
  declare -p depends >> "${safeenv}"
}
