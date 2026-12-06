# Mesa 26.3.1 sur Debian 13

`mesa-full.pacscript` utilise le paquet source Debian `26.3.1-1` et lui applique
un patch de backport pour LLVM 19 et SPIR-V sur Trixie. La version des binaires
produits par les règles Debian est `26.3.1-1~bpo13+1`. Une seule recette Mesa
sert pour amd64 et i386.

La recette utilise `pacbuilddeps` pour compiler les en-têtes
`venus-protocol-dev` directement dans le chroot Mesa. libdrm 2.4.134 fournit
aussi des bibliothèques nécessaires à l’exécution. Sa recette produit des
`.deb` séparés pour chaque architecture.

Depuis le clone du client Debstall, avec le dépôt de recettes voisin dans
`../recipes`, préparer les dépendances puis simuler leur résolution pour Mesa.

```sh
set -e
recipes=../recipes/experiments/mesa-full
out=$(mktemp -d)
for arch in amd64 i386; do
  deps="$out/$arch/deps"
  ./debstall --clean-build --debian-source --suite trixie --arch "$arch" \
    --output "$deps" "$recipes/libdrm/libdrm-backport.pacscript"
  ./debstall --clean-build --debian-source --check --suite trixie --arch "$arch" \
    --with-debs "$deps" "$recipes/mesa-full.pacscript"
done
```

`--suite stable` convient tant que Debian stable correspond à Trixie.
`--with-debs` installe ces paquets libdrm dans le chroot. Le contrôle
`--check` construit les prérequis déclarés dans `pacbuilddeps`, puis simule
la résolution des dépendances de compilation de Mesa.

Omettre `--check` et définir une sortie dédiée avec `--output` pour compiler
Mesa. Conserver les `.deb` de libdrm séparément pour les dépendances
d’exécution. L’essai est hors de l’index des recettes et du flux d’installation
des groupes Debstall.
