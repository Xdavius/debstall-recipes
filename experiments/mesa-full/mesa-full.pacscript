# shellcheck shell=bash

pkgname="mesa-full"
pkgver="26.2.8"
pkgrel="2"
pkgdesc="Mesa built from Debian's source package for amd64 or i386"
arch=("amd64" "i386")

# APT fetches the exact .dsc and source archives from the signed Debian index.
debian_source="mesa=${pkgver}-${pkgrel}"
debian_source_suite="sid"
