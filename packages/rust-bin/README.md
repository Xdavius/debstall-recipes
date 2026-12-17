# Rust natif : une recette, six paquets

`rust-bin` reconditionne les composants binaires officiels Rust 1.93.1 pour
Debian 13. Il ne recompile pas Rust et n’installe aucune bibliothèque standard pour
une cible étrangère. Les archives sont vérifiées avec les SHA-256 du manifeste officiel.

```sh
debstall -I rust-bin
debstall -IP rust-bin
```

La recette produit ensemble `rustc`, `cargo`, `rustfmt`, `rust-clippy`,
`rust-src` et `libstd-rust-dev`. Les composants dépendant du compilateur
exigent la même version exacte du paquet. `rustc` embarque Rustdoc, ses
bibliothèques privées et LLVM ; `libstd-rust-dev` contient uniquement la
bibliothèque standard native du chroot. Les bibliothèques système requises
sont déterminées par Debstall avec `autodepends=true`. La recette indique
le répertoire de recherche des bibliothèques privées dans `private_libdirs`.

Les recettes `libstd-rust-dev-amd64`, `libstd-rust-dev-i386` et
`libstd-rust-dev-arm64` sont remplacées par cette recette. Aucun changement
artificiel de `CARCH`, aucune archive ARM et aucun checksum `SKIP`.

`multiarch=false` évite de proposer une seconde toolchain à installer sur
le même hôte : les exécutables `/usr/bin/rustc`, `/usr/bin/cargo`, etc. ne
sont pas coinstallables entre architectures. Cela ne change pas la capacité
à construire nativement dans un chroot i386, notamment pour d'autres recettes.
`rust-src` est indépendant de l'architecture ; la libstd utilise les chemins
Rust de sa cible native et `custom_fields=("Multi-Arch: same")` pour la libstd seule.

Depuis le clone client, exporter les paquets pour une architecture :

```sh
./debstall --clean-build --suite trixie --arch amd64 --output ./rust-amd64 ../recipes/packages/rust-bin/rust-bin.pacscript
./debstall --clean-build --suite trixie --arch i386 --output ./rust-i386 ../recipes/packages/rust-bin/rust-bin.pacscript
```

Les dépendances internes à la recette sont vérifiées par APT ensemble sur
les six `.deb` produits. La présence préalable de Rust dans le chroot n'est
pas nécessaire. Les fonctions de paquetage copient les payloads officiels,
sans les fichiers de suivi de l'installeur Rust qui se chevaucheraient entre
les paquets. Les notices communes appartiennent à `rustc`, chaque paquet
conservant ses propres fichiers de licence.
