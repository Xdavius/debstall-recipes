-----BEGIN PGP SIGNED MESSAGE-----
Hash: SHA512

Format: 3.0 (quilt)
Source: mesa
Binary: libgbm1, libgbm-dev, libegl-mesa0, libegl1-mesa-dev, libgles2-mesa-dev, libglx-mesa0, libgl1-mesa-dri, libgl1-mesa-dev, mesa-common-dev, mesa-libgallium, mesa-teflon-delegate, mesa-va-drivers, mesa-vdpau-drivers, mesa-vulkan-drivers, mesa-opencl-icd, mesa-drm-shim
Architecture: any
Version: 26.3.1-1
Maintainer: Debian X Strike Force <debian-x@lists.debian.org>
Uploaders: Andreas Boll <aboll@debian.org>
Homepage: https://mesa3d.org/
Standards-Version: 4.1.4
Vcs-Browser: https://salsa.debian.org/xorg-team/lib/mesa
Vcs-Git: https://salsa.debian.org/xorg-team/lib/mesa.git
Testsuite: autopkgtest
Testsuite-Triggers: build-essential, pkgconf
Build-Depends: debhelper-compat (= 13), bindgen (>= 0.71~) [amd64 arm64 armhf i386 loong64 ppc64el riscv64 x32], bison, cbindgen (>= 0.25) [amd64 arm64 armhf i386 loong64 ppc64el riscv64 x32], directx-headers-dev (>= 1.619.1) [linux-amd64 linux-arm64], flatbuffers-compiler [linux-arm64], flex, glslang-tools [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libclang-22-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libclang-cpp22-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libclc-22 [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libclc-22-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libdisplay-info-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libdrm-dev (>= 2.4.134-3~), libelf-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libexpat1-dev, libflatbuffers-dev [linux-arm64], libglvnd-core-dev (>= 1.3.2), libllvmspirvlib-22-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libpng-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], librust-paste-dev [amd64 arm64 armhf i386 riscv64], librust-rustc-hash-2-dev [amd64 arm64 armhf i386 riscv64], librust-syn-dev (>= 2.0.48) [amd64 arm64 armhf i386 riscv64], libsensors-dev [!hurd-any], libva-dev (>= 1.6.0) [linux-any], libvulkan-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libwayland-dev (>= 1.15.0) [linux-any], libwayland-egl-backend-dev (>= 1.15.0) [linux-any], libx11-dev (>= 1.8), libx11-xcb-dev, libxcb-dri2-0-dev (>= 1.8), libxcb-dri3-dev, libxcb-glx0-dev (>= 1.8.1), libxcb-present-dev, libxcb-randr0-dev, libxcb-shm0-dev, libxcb-sync-dev, libxext-dev, libxrandr-dev, libxshmfence-dev (>= 1.1), libxtensor-dev [linux-arm64], libxxf86vm-dev, libzstd-dev, linux-libc-dev (>= 2.6.31) [linux-any], llvm-22-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], llvm-spirv-22 [amd64 arm64 armhf i386 loong64 ppc64el riscv64 x32], meson (>= 1.7.0), pkgconf, python3, python3-mako, python3-pycparser [arm64 armhf], python3-setuptools, python3-yaml, rustc (>= 1.78) [amd64 arm64 armhf i386 loong64 ppc64el riscv64 x32], rustfmt [amd64 arm64 armhf i386 loong64 ppc64el riscv64 x32], spirv-tools-dev (>= 2025.1~rc1) [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], valgrind [amd64 arm64 armhf i386 powerpc ppc64 ppc64el riscv64 s390x], venus-protocol-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], wayland-protocols (>= 1.41), x11proto-dev, zlib1g-dev
Package-List:
 libegl-mesa0 deb libs optional arch=any
 libegl1-mesa-dev deb libdevel optional arch=any
 libgbm-dev deb libdevel optional arch=linux-any
 libgbm1 deb libs optional arch=linux-any
 libgl1-mesa-dev deb oldlibs optional arch=any
 libgl1-mesa-dri deb libs optional arch=any
 libgles2-mesa-dev deb oldlibs optional arch=any
 libglx-mesa0 deb libs optional arch=any
 mesa-common-dev deb libdevel optional arch=any
 mesa-drm-shim deb libs optional arch=amd64,arm64,armhf,i386,powerpc,ppc64,ppc64el,riscv64,s390x,sparc64
 mesa-libgallium deb libs optional arch=linux-any
 mesa-opencl-icd deb libs optional arch=amd64,arm64,armhf,i386,loong64,ppc64el,riscv64,x32
 mesa-teflon-delegate deb libs optional arch=arm64
 mesa-va-drivers deb oldlibs optional arch=linux-any
 mesa-vdpau-drivers deb oldlibs optional arch=linux-any
 mesa-vulkan-drivers deb libs optional arch=amd64,arm64,armhf,i386,loong64,powerpc,ppc64,ppc64el,riscv64,s390x,sparc64,x32
Checksums-Sha1:
 0333660ee2f4effe66c02a3d84694a463e188051 91661844 mesa_26.3.1.orig.tar.xz
 4902b8c4a66697e2fb215556d5d76940390a70c8 228 mesa_26.3.1.orig.tar.xz.asc
 a3edbab672d7b203b17e1501f716022912c5e27c 104728 mesa_26.3.1-1.debian.tar.xz
Checksums-Sha256:
 4e4e438eac7b840a9383988cbb7c08dad8041da544b9319fc26d319fa7348961 91661844 mesa_26.3.1.orig.tar.xz
 8b0275c53478fb5a42904fea4503cde8477ea591048916ca7b5288af86a81962 228 mesa_26.3.1.orig.tar.xz.asc
 4d10160048dce6b911e918a4c2de9907375d3eb5487f981a1b610b9391c8e9cf 104728 mesa_26.3.1-1.debian.tar.xz
Files:
 e1cb05459ed2474baf250702d70d84ad 91661844 mesa_26.3.1.orig.tar.xz
 c00f47ec1919797b2fa8c8b2e2c556c9 228 mesa_26.3.1.orig.tar.xz.asc
 8c63a8cc7101510bc9d20308536ab418 104728 mesa_26.3.1-1.debian.tar.xz

-----BEGIN PGP SIGNATURE-----

iQIzBAEBCgAdFiEEdS3ifE3rFwGbS2Yjy3AxZaiJhNwFAmsETtUACgkQy3AxZaiJ
hNwwew//VLA1DXvaF/vYWnRD3d1hVPLA4meKAaRQt0UDcC97xh94HLylmEbtJrFY
+ypRpyzN3ZESZ4UK2LL0Ejs/KPkQe+bM/Wzsg/6/PCk9LjkyWWd+7aEZFOXiPcQq
OieH5FbMlJc4PN4PCj9glapjfi2rvOA/NCdONzPhTypOfbeCOvcl1WMRL6XMZzdm
zEw+ahRpvedoNEwrYqhwUzWmv7tHU4ye86jYD9NqeIq5eRfi7Ff9Q9kw+bM1ZNhP
rwOa575gro9ra+Qp+iQGxQDl9cEgul6Kypy9UylHVc7m95Nv11yZq81h/uBUEkqW
ilIShFBo4KV5Vp6V29tQ6Zs4vHsAdF6nCQWiBYI4y37H3vJMYimG7EEvhSmHyC2i
68ysip4IG2Oo3h7YC5sgSmvoNH3BWlZC0Pa7e8yP5MykQ3r8YpqN7GViX0qshbCV
KnGCrzM+lrX8RD5YM12hj3Ek8wWEFHf8PkRVTvudV1ggZwGrLDH3CVnVG7mWAwr6
I4nncLE8sP4vb2w8hc1LoXTsXcUAzGHN/poaHwi675pHhXp0bs5VWaef1EEocB9u
qpGYE9EXfe7n7x6II8kX9GjS4Qrpz45IFRkH2XJDFLWkdEi7Vm/fD+nroNZJnQxf
/YS6HmghAaH587ZrTNieR260X7FLmCHm9ofP+xqaLuW73u25j9o=
=VVCl
-----END PGP SIGNATURE-----
