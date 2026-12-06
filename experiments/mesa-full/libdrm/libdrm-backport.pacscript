# shellcheck shell=bash

pkgname="libdrm-backport"
pkgver="2.4.134"
pkgrel="3"
pkgdesc="libdrm backport for Mesa on Debian 13"
arch=("amd64" "i386")
compatible=("debian:trixie")

debian_source="libdrm_${pkgver}-${pkgrel}.dsc"
debian_source_patches=("trixie-version.patch")
