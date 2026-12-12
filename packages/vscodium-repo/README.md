# VSCodium APT repository

This recipe configures the signed archive at `repo.vscodium.dev` on Debian 12
and 13. It offers `codium` on amd64, arm64 and armhf, and `codium-insiders`
on amd64 and arm64.

```sh
debstall -I vscodium-repo
debstall --repo-packages vscodium-repo codium
```

If you already use a manually configured VSCodium source, disable it before
selecting packages through this recipe. Debstall checks that the chosen
version comes from the declared archive.

[Official VSCodium repositories](https://repo.vscodium.dev/)
