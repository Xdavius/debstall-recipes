# Essai `mesa-full`

Cette recette locale utilise le paquet source Mesa `26.1.6-1~bpo13+1` pour
Debian 13. Le même fichier sert pour amd64 et i386. Le paquet source fournit
les règles qui produisent les différents `.deb`.

Depuis le clone du client Debstall, avec le dépôt de recettes voisin dans
`../recipes`, tester les dépendances sans compiler Mesa.

```sh
for arch in amd64 i386; do
  ./debstall --clean-build --debian-source --check --suite trixie --arch "$arch" \
    ../recipes/experiments/mesa-full/mesa-full.pacscript
done
```

`--suite stable` fonctionne tant que Debian stable correspond à Trixie.
`compatible=("debian:trixie")` contrôle le nom de code du chroot.
`debian_backports=true` donne accès aux paquets binaires de
`trixie-backports` dans le chroot.

Le `.dsc` officiel est conservé à côté du pacscript. Debstall vérifie les
archives avec ses sommes SHA256. Un exemplaire local, le miroir Debian ou
Debian Snapshot peuvent fournir les archives tant qu’ils ont les bons fichiers.

Pour adapter un paquet source, ajouter un fichier de patch à côté du pacscript et
le déclarer dans `debian_source_patches=("mon-backport.patch")`. Debstall applique
le patch à l’arbre extrait avant de lire les dépendances dans `debian/control`.
Un paquet ainsi modifié doit avoir une révision distincte dans `debian/changelog`.

Omettre `--check` pour compiler et exporter les `.deb` avec `--output`.
L’intégration à l’installation et au groupe `mesa` reste à faire.
