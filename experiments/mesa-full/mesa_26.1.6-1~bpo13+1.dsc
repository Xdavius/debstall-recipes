-----BEGIN PGP SIGNED MESSAGE-----
Hash: SHA512

Format: 3.0 (quilt)
Source: mesa
Binary: libgbm1, libgbm-dev, libegl-mesa0, libegl1-mesa-dev, libgles2-mesa-dev, libglx-mesa0, libgl1-mesa-dri, libgl1-mesa-dev, mesa-common-dev, mesa-libgallium, mesa-teflon-delegate, mesa-va-drivers, mesa-vdpau-drivers, mesa-vulkan-drivers, mesa-opencl-icd, mesa-drm-shim
Architecture: any
Version: 26.1.6-1~bpo13+1
Maintainer: Debian X Strike Force <debian-x@lists.debian.org>
Uploaders: Andreas Boll <aboll@debian.org>
Homepage: https://mesa3d.org/
Standards-Version: 4.1.4
Vcs-Browser: https://salsa.debian.org/xorg-team/lib/mesa
Vcs-Git: https://salsa.debian.org/xorg-team/lib/mesa.git
Testsuite: autopkgtest
Testsuite-Triggers: build-essential, pkgconf
Build-Depends: debhelper-compat (= 13), bindgen (>= 0.71~) [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x x32], bison, cbindgen (>= 0.25) [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x x32], directx-headers-dev (>= 1.619.1) [linux-amd64 linux-arm64], flatbuffers-compiler [linux-arm64], flex, glslang-tools [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libclang-19-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libclang-cpp19-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libclc-19 [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libclc-19-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libdisplay-info-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libdrm-dev (>= 2.4.124-1), libelf-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libexpat1-dev, libflatbuffers-dev [linux-arm64], libglvnd-core-dev (>= 1.3.2), libllvmspirvlib-19-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libpng-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], librust-paste-dev [amd64 arm64 armhf i386 ppc64 riscv64 x32], librust-rustc-hash-2-dev [amd64 arm64 armhf i386 ppc64 riscv64 x32], librust-syn-dev (>= 2.0.48) [amd64 arm64 armhf i386 ppc64 riscv64 x32], libsensors-dev [!hurd-any], libva-dev (>= 1.6.0) [linux-any], libvulkan-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], libwayland-dev (>= 1.15.0) [linux-any], libwayland-egl-backend-dev (>= 1.15.0) [linux-any], libx11-dev (>= 1.8), libx11-xcb-dev, libxcb-dri2-0-dev (>= 1.8), libxcb-dri3-dev, libxcb-glx0-dev (>= 1.8.1), libxcb-present-dev, libxcb-randr0-dev, libxcb-shm0-dev, libxcb-sync-dev, libxext-dev, libxrandr-dev, libxshmfence-dev (>= 1.1), libxtensor-dev [linux-arm64], libxxf86vm-dev, libzstd-dev, linux-libc-dev (>= 2.6.31) [linux-any], llvm-19-dev [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], llvm-spirv-19 [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x x32], meson (>= 1.7.0), pkgconf, python3, python3-mako, python3-pycparser [arm64 armhf], python3-setuptools, python3-yaml, rustc (>= 1.78) [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x x32], rustfmt [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x x32], spirv-tools (>= 2025.1~rc1) [amd64 arm64 armhf i386 loong64 powerpc ppc64 ppc64el riscv64 s390x sparc64 x32], valgrind [amd64 arm64 armhf i386 powerpc ppc64 ppc64el riscv64 s390x], wayland-protocols (>= 1.41), x11proto-dev, zlib1g-dev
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
 mesa-opencl-icd deb libs optional arch=amd64,arm64,armhf,i386,loong64,powerpc,ppc64,ppc64el,riscv64,s390x,x32
 mesa-teflon-delegate deb libs optional arch=arm64
 mesa-va-drivers deb oldlibs optional arch=linux-any
 mesa-vdpau-drivers deb oldlibs optional arch=linux-any
 mesa-vulkan-drivers deb libs optional arch=amd64,arm64,armhf,i386,loong64,powerpc,ppc64,ppc64el,riscv64,s390x,sparc64,x32
Checksums-Sha1:
 4dc71c26699971f9e64b1de24f8610ea4d64934a 77770828 mesa_26.1.6.orig.tar.xz
 8e34cc5b7d4ac65d342966d442b148e14a88199c 488 mesa_26.1.6.orig.tar.xz.asc
 2b41928c10e6b4f2028fe7a8196eaada3c76e452 104852 mesa_26.1.6-1~bpo13+1.debian.tar.xz
Checksums-Sha256:
 5296b88a0f1e012e2cb9ada150a2bbadf728ca81e5a4fb2ab43c83a4d2158606 77770828 mesa_26.1.6.orig.tar.xz
 680b45e090d41ce6f60d0804a909109097721c6037466c9813f8fea255726a9e 488 mesa_26.1.6.orig.tar.xz.asc
 6755cfa7c03f7589826f60f8ac323c10f1799412ae214dbea76a549ecca69ce4 104852 mesa_26.1.6-1~bpo13+1.debian.tar.xz
Files:
 1b93168f43f809525503263939caa9f6 77770828 mesa_26.1.6.orig.tar.xz
 f010d0032bdff19b5533b3143f7fa706 488 mesa_26.1.6.orig.tar.xz.asc
 0ff8d3ae299577d728508052e552a278 104852 mesa_26.1.6-1~bpo13+1.debian.tar.xz

-----BEGIN PGP SIGNATURE-----

iQIzBAEBCgAdFiEEmjwHvQbeL0FugTpdYS7xYT4FD1QFAmqzsf4ACgkQYS7xYT4F
D1ScMw/8CTAOki21bdbue1PdRRqgW3PB3xGod/8K+NGPU2sOYKHp3yOAQv7ZZPAl
Z49gr/K6hbiTXcprXc64ZBr/v93GZimhdOvKRAkRhvghv4ArJha6J+K7eWNsoonE
gFcOX0YPMiMr9fCYDAKByx4Kf/ukTalq4n3WEbhex5lof+lejcHW4WaAa7SdNkte
eQfRt5WFmGUIF/ADxPK2mDPBLwCIAw4lJlkAoM/c28H09eSCzVGFbTfvk3Tk3TC+
MObMVl+FYYO6mOL4gxo0yKy4adOogUP3vnYAvoNOSWZoCJ3TpFRH+z2OcNndw+Ys
+u6cpGudbw35TNrtPQR+4GMBRY5ou90rHdqvFjGlHJM8fdYd0LLssZNbPDgGefAa
/cXupxgyT89080ifjSAuDiqW9aqrck3aIVkphlHcmMVZifizy1agnvWX24CSvp3O
AksAHXC4F7DSIxiYf56wfRDFOPy/UIDDlTuByXthnUOQtpUqBcVCRaOy9OykK2ob
XDR7j1uBvbAl/R5YbHsbQy6FSrkaASoag6skJrjTnHMwCGyoz94o1SjmGWBSQqLq
Qh72fTbFHxRauLXUOWqvBnPO0Qrki1FYM5Oq19ftruUnUzWePhHBYCnwHTgHWMEc
Yb3oaS1TJd2L/zTpJVFC2YbTH0XjTbafaN6KRjfYZueGYB5a/78=
=DPYn
-----END PGP SIGNATURE-----
