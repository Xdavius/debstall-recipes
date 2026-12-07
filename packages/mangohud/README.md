# MangoHud : une recette, deux architectures

La recette `mangohud` remplace `mangohud` et `mangohud-lib32`. Elle produit
`mangohud:amd64` ou `mangohud:i386`, à la même version, avec `coinstallable=true`.
La compilation utilise les sources amont 0.8.4 et conserve NVML et XNVCtrl
pour les mesures des GPU Nvidia.

```sh
debstall -I mangohud
```

Sur amd64 avec i386 activée, Debstall propose i386 dans le menu des
architectures optionnelles. `debstall -IP mangohud` ne compile que
l’architecture native, sans question. Le client utilise les chroots propres par défaut et nécessite les prérequis
décrits dans son README. Aucun `clean_build=true` n’est nécessaire.

Pour exporter explicitement une architecture depuis les clones locaux :

```sh
./debstall --clean-build --suite trixie --arch amd64 --output ./debs-amd64 ../recipes/packages/mangohud/mangohud.pacscript
./debstall --clean-build --suite trixie --arch i386 --output ./debs-i386 ../recipes/packages/mangohud/mangohud.pacscript
```

Chaque chroot installe ses propres dépendances natives. Aucun compilateur
multilib, `-m32`, `PKG_CONFIG_PATH` forcé ou changement artificiel de `CARCH`
n’est nécessaire. Debstall fournit le répertoire `libdir` adapté à chaque architecture. Meson produit des manifestes Vulkan
distincts (`MangoHud.x86_64.json` / `MangoHud.x86.json`).

Le lanceur commun utilise le jeton dynamique `$LIB`, afin de sélectionner
les bibliothèques du jeu lancé. Les fichiers communs sont installés sur les
deux architectures pour permettre également une installation i386 seule.
`autodepends=true` demande à Debstall de calculer les dépendances des fichiers ELF installés.
Les bibliothèques chargées dynamiquement sont déclarées dans `depends`.
Les outils annexes mangoapp, mangohudctl et mangoplot sont désactivés.

L’ancienne recette `mangohud-lib32` avait déjà `gives="mangohud"` : le nom
Debian du paquet 32 bits reste `mangohud`. Mettre à jour avec la recette
unique remplace les anciennes bibliothèques de l’architecture sélectionnée.
