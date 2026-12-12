# NVIDIA CUDA repository for Debian 12 and 13

This recipe configures the signed NVIDIA CUDA repository for amd64. It chooses
the NVIDIA archive and its public key based on the installed Debian release.

| Debian release | NVIDIA archive |
| --- | --- |
| Debian 12 Bookworm | `debian12/x86_64` |
| Debian 13 Trixie | `debian13/x86_64` |

Both keys come from NVIDIA's `cuda-keyring_1.1-1_all.deb` for the corresponding
release. The package installs the key for the active suite.

For installations using the earlier `nvidia-cuda-repo` name, update Debstall
first and then run `debstall -I nvidia-repo`. This replaces the repository
package and moves previously selected packages to the `nvidia-repo` group.

After upgrading Debian, `debstall -Lu` lists a newer compatible recipe and
`debstall -Up` applies it before updating other recipes. This path requires
a recipe revision newer than the one already installed.

```sh
debstall -I nvidia-repo
debstall --repo-packages nvidia-repo cuda-toolkit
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
