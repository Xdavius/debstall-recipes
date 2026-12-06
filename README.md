# Debstall Recipes

Recettes personnelles pour Debian. Certaines nécessitent des bibliothèques
multiarch ou des en-têtes de noyau. Vérifiez la compatibilité avec votre système
avant de les installer. Pour libstrangle et les recettes 32 bits, l’architecture
i386 doit déjà être activée sur un hôte amd64.

## Ajouter le dépôt

Avec [Debstall](https://github.com/Xdavius/debstall) ou Pacstall :

```sh
pacstall -A https://raw.githubusercontent.com/Xdavius/debstall-recipes/main
```

Pour remplacer une ancienne source, ajoutez la nouvelle URL puis retirez
l’ancienne entrée avec `pacstall -Rr`.

## Entretenir les recettes

Chaque recette vit dans `packages/<nom>/<nom>.pacscript` avec ses fichiers
auxiliaires et son `.SRCINFO`. Depuis la racine du dépôt, après une modification :

```sh
./scripts/srcinfo.sh write packages/<nom>/<nom>.pacscript
./scripts/srcinfo.sh build all
```

Ajoutez à la révision les changements de `.SRCINFO`, `packagelist` et `srclist`.
Les anciens fichiers conservés dans `archive/` sont hors de l’index Pacstall.
Voir le [modèle de dépôt Pacstall](https://github.com/pacstall/pacstall-programs).
