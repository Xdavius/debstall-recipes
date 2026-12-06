# Dépôt de recettes Pacstall

Recettes personnelles pour Debian. Certaines nécessitent des bibliothèques
multiarch ou des en-têtes de noyau. Vérifiez la compatibilité avec votre système
avant de les installer. Pour libstrangle et les recettes 32 bits, l’architecture
i386 doit déjà être activée sur un hôte amd64.

## Ajouter le dépôt

Une fois la branche de migration publiée, passez l’URL complète de la racine
brute de cette branche à `pacstall -A`. GitHub fournit cette URL sous la forme
`https://raw.githubusercontent.com/PROPRIETAIRE/DEPOT/BRANCHE`.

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
