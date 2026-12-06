# shellcheck shell=bash

pkgname="mesa-full"
pkgver="26.1.6"
pkgrel="1"
pkgdesc="Mesa built from Debian's source package for amd64 or i386"
arch=("amd64" "i386")
compatible=("debian:trixie")

debian_source="mesa_${pkgver}-1~bpo13+1.dsc"
debian_backports=true
