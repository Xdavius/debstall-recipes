# shellcheck shell=bash

pkgname="mesa-full"
pkgver="26.3.1"
pkgrel="1"
pkgdesc="Mesa built from Debian's source package for amd64 or i386"
arch=("amd64" "i386")
compatible=("debian:trixie")

debian_source="mesa_${pkgver}-${pkgrel}.dsc"
debian_backports=true
debian_source_patches=("trixie-toolchain.patch")
pacbuilddeps=("venus-protocol/venus-protocol-backport.pacscript")
