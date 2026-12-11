# Mesa 26.3.1 sur Debian 13

`mesa.pacscript` utilise le paquet source Debian `26.3.1-1` et lui applique
un patch de backport pour LLVM 19, SPIR-V et Wayland sur Trixie. La version des binaires
produits par les règles Debian est `26.3.1-1~bpo13+1~debstall2`. Une seule recette Mesa
sert pour amd64 et i386.

Installer depuis un dépôt configuré contenant cette recette.

```sh
debstall -I mesa
```

Debstall compile pour l’architecture native. Si i386 est activée sur un hôte
amd64, un menu la propose comme architecture supplémentaire, comme pour les
`optdepends` : `0` pour aucune, `1` ou `Y` pour inclure i386. Avec
`debstall -IP mesa`, seule l’architecture native est compilée, sans question
sur les architectures supplémentaires.
Sur Debian 13, le chroot utilise Trixie et ses backports. La recette demande
`/var/tmp` pour les fichiers de compilation de Mesa.
Debstall compile libdrm 2.4.134, les en-têtes Venus et `wayland-protocols`
1.50 dans chaque chroot. Meson exige au moins la version 1.49 des protocoles
Wayland et Trixie Backports fournit la version 1.47. La recette utilise
aussi `cbindgen-web` de Debian 13 pour satisfaire le minimum de 0.28 exigé
par les pilotes Nouveau.
APT installe ensemble les bibliothèques libdrm et les paquets Mesa
sélectionnés. Les en-têtes de développement et les paquets de test restent
dans les chroots. Le groupe installé s’affiche avec `debstall -L`.

Depuis le clone client, vérifier les dépendances de Mesa avant sa compilation.

```sh
./debstall --clean-build --check ../recipes/packages/mesa/mesa.pacscript
```

Ajouter `--arch i386` pour vérifier la variante 32 bits. Le contrôle construit
les dépendances déclarées, puis simule la résolution APT pour Mesa.
`debstall -B -I mesa` construit et exporte les `.deb` dans le répertoire
courant. Relancer `debstall -I mesa` pour reconstruire une version publiée
par la recette.
