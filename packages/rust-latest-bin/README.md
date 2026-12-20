# Rust natif : une recette, six paquets

`rust-latest-bin` reconditionne les composants binaires officiels de la dernière
version stable signalée par Repology pour Debian 13. Le moteur résout les URL
avec `${pkgver}` puis récupère les empreintes officielles `.sha256` sur le
serveur Rust. Les métadonnées sont mises en cache et `--refresh` force leur
actualisation. Les archives sont vérifiées avant extraction.

La recette produit ensemble `rustc`, `cargo`, `rustfmt`, `rust-clippy`,
`rust-src` et `libstd-rust-dev`. Les composants dépendant du compilateur
exigent la même version exacte du paquet via `${version}`. Les bibliothèques
système sont déterminées par Debhelper. Le chemin supplémentaire `dh_libdir`
permet de retrouver les bibliothèques du compilateur utilisées par Rustfmt et
Clippy pendant l’empaquetage.

Les architectures cibles sont amd64 et i386. `rust-src` est indépendant de
l’architecture et `libstd-rust-dev` contient uniquement la bibliothèque standard
native, avec `Multi-Arch: same`. Les autres paquets restent propres à leur
architecture cible. Les licences et les fichiers de documentation des
composants sont conservés. Les fichiers de suivi de l’installeur Rust restent
dans les archives d’origine. La complétion Bash de Cargo est installée dans
le répertoire de complétion standard de Debian.

Depuis le clone client, exporter les paquets pour chaque architecture :

```sh
makedebpkg --suite trixie --arch amd64 --output-dir ./rust-amd64 ../recipes/packages/rust-latest-bin/rust-latest-bin.debscript
makedebpkg --suite trixie --arch i386 --output-dir ./rust-i386 ../recipes/packages/rust-latest-bin/rust-latest-bin.debscript
```

La version et les checksums sont résolus de manière uniforme pour les deux
architectures au sein d’une invocation. Le moteur calcule les dépendances ELF
avec les outils Debian natifs et effectue la sélection des paquets produits.
