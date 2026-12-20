pkgname="goverlay-bin"
gives="goverlay"
pkgver="2.0"
pkgdesc="Graphical UI to help manage Linux overlays"
url="https://github.com/benjamimgois/goverlay"
arch=("amd64")
maintainer=("xdavius <xdavius@github.com>")
repology=("project: goverlay")

source=("https://github.com/benjamimgois/goverlay/releases/download/${pkgver}/goverlay-${pkgver}-x86_64.AppImage")
sha256sums=("3d4f57be0a28f07a71a4117ba80c83c51d5bccc48bdda42d1e80c48cc62e19d6")

depends=("fontconfig" "curl" "ca-certificates" "git")
recommends=("mangohud" "vkbasalt")
optdepends=(
  "mesa-utils: OpenGL preview"
  "vulkan-tools: Vulkan preview"
  "libnotify-bin: Desktop notifications"
)

prepare() {
  chmod +x "${srcdir}/goverlay-${pkgver}-x86_64.AppImage"
  "${srcdir}/goverlay-${pkgver}-x86_64.AppImage" --appimage-extract > /dev/null
}

package() {
  install -d "${pkgdir}/opt/goverlay" "${pkgdir}/usr/bin"
  cp -a "${srcdir}/squashfs-root/." "${pkgdir}/opt/goverlay/"

  cat > "${pkgdir}/usr/bin/goverlay" <<'LAUNCHER'
#!/bin/sh
exec /opt/goverlay/AppRun "$@"
LAUNCHER
  chmod 755 "${pkgdir}/usr/bin/goverlay"

  install -Dm644 "${srcdir}/squashfs-root/bin/data/io.github.benjamimgois.goverlay.desktop" \
    "${pkgdir}/usr/share/applications/io.github.benjamimgois.goverlay.desktop"
  install -Dm644 "${srcdir}/squashfs-root/io.github.benjamimgois.goverlay.png" \
    "${pkgdir}/usr/share/icons/hicolor/128x128/apps/io.github.benjamimgois.goverlay.png"
  install -Dm644 "${srcdir}/squashfs-root/share/metainfo/io.github.benjamimgois.goverlay.metainfo.xml" \
    "${pkgdir}/usr/share/metainfo/io.github.benjamimgois.goverlay.metainfo.xml"
}
