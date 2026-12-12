# NVIDIA CUDA repository for Debian 13

This recipe configures the signed NVIDIA CUDA repository for Debian 13 amd64.
The package includes the archive key extracted from NVIDIA's Debian 13
`cuda-keyring_1.1-1_all.deb` and an APT source scoped to that key.

```sh
debstall -I nvidia-cuda-repo
debstall --repo-packages nvidia-cuda-repo cuda-toolkit
debstall -L --groups
```

Choose `nvidia-open` for the driver with open kernel modules,
`cuda-drivers` for the driver with proprietary kernel modules, or
`cuda-toolkit` for the development toolkit. Choose a single driver flavor.
You can keep the repository by itself and come back to the menu later.
Consult the NVIDIA Debian driver guide for kernel headers and the required
Debian repository components. The recipe is an alternative to the vendor
`cuda-keyring` package for the same source.

[NVIDIA Debian driver guide](https://docs.nvidia.com/datacenter/tesla/driver-installation-guide/latest/debian.html)
