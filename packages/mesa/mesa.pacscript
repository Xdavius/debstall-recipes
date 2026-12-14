# shellcheck shell=bash

pkgname="mesa"
repology=("project: mesa")
pkgver="26.3.1"
pkgrel="2"
pkgdesc="Mesa built from Debian's source package for amd64 or i386"
arch=("amd64" "i386")
compatible=("debian:trixie")

debian_source="mesa_${pkgver}-1.dsc"
debian_version="${pkgver}-1~bpo13+1~debstall${pkgrel}"
debian_source_package="mesa"
debian_backports=true
clean_build_on_disk=true
debian_source_patches=("trixie-toolchain.patch")
pacbuilddeps=(
  "venus-protocol/venus-protocol-backport.pacscript"
  "wayland-protocols/wayland-protocols-backport.pacscript"
)
pacdeps=("libdrm/libdrm-backport.pacscript")
debian_runtime=(
  "libegl-mesa0" "libgbm1" "libgl1-mesa-dri" "libglx-mesa0"
  "mesa-libgallium" "mesa-opencl-icd" "mesa-va-drivers"
  "mesa-vdpau-drivers" "mesa-vulkan-drivers"
)
