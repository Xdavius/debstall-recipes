# Essai `mesa-full`

Cette recette locale suit une version précise du paquet source Mesa de Sid.
Le même fichier sert pour les builds Debian amd64 et i386. Le paquet source
fournit les règles qui produisent les différents `.deb`.

Depuis le clone du client Debstall, avec le dépôt de recettes voisin dans
`../recipes`, tester les dépendances sans compiler Mesa.

```sh
for arch in amd64 i386; do
  ./debstall --clean-build --debian-source --check --suite trixie --arch "$arch" \
    ../recipes/experiments/mesa-full/mesa-full.pacscript
done
```

`--suite` choisit la suite qui fournit les dépendances binaires.
`debian_source_suite` choisit l’index source. APT doit pouvoir résoudre les
dépendances du paquet exact sur la suite cible. Un build s’effectue en omettant
`--check` et exporte les `.deb` dans le dossier passé à `--output`.
L’intégration à l’installation et au groupe `mesa` est à faire après validation
de l’essai.
