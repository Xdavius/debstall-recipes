# NVIDIA CUDA repository (legacy recipe name)

This entry remains available for installations already using
`nvidia-cuda-repo`. For new installations, use [nvidia-repo](../nvidia-repo/).

To migrate an existing installation, update Debstall and run:

```sh
debstall -I nvidia-repo
debstall -L --groups
```

Debstall replaces the old repository package and moves the previously selected
driver and CUDA packages to the new group.
