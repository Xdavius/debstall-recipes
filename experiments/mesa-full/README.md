# Mesa 26.3.1 sur Debian 13

`mesa-full.pacscript` utilise le paquet source Debian `26.3.1-1` et lui applique
un patch de backport pour LLVM 19 et SPIR-V sur Trixie. La version des binaires
produits par les règles Debian est `26.3.1-1~bpo13+1`. Une seule recette Mesa
sert pour amd64 et i386.

Debian 13 a besoin de deux dépendances recompilées localement pour cette version.
Les recettes ci-dessous construisent libdrm 2.4.134 et les en-têtes
`venus-protocol-dev` depuis leurs paquets sources Debian. Chaque chroot Mesa
reçoit les binaires de sa propre architecture.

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
  ./debstall --clean-build --debian-source --suite trixie --arch "$arch" \
    --output "$deps" "$recipes/venus-protocol/venus-protocol-backport.pacscript"
  ./debstall --clean-build --debian-source --check --suite trixie --arch "$arch" \
    --with-debs "$deps" "$recipes/mesa-full.pacscript"
done
```

`--suite stable` convient tant que Debian stable correspond à Trixie.
`--with-debs` installe les dépendances locales dans le chroot de Mesa. Le
contrôle avec `--check` s’arrête après la simulation APT des dépendances de
compilation de Mesa.

Omettre `--check` et définir une sortie dédiée avec `--output` pour compiler
Mesa. Conserver les `.deb` de libdrm séparément pour les dépendances
d’exécution. L’essai est hors de l’index des recettes et du flux d’installation
des groupes Debstall.
