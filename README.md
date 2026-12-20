# Debstall Recipes

Recettes personnelles pour Debian. Certaines nécessitent des bibliothèques
multiarch ou des en-têtes de noyau. Vérifiez la compatibilité avec votre système
avant de les installer. Pour libstrangle, l’architecture i386 doit déjà être activée sur un hôte amd64.
MangoHud utilise une [recette debscript unique](packages/mangohud-latest/README.md),
compilée nativement dans les chroots amd64/i386 par le moteur Rust autonome.

## Construire un paquet

Depuis la racine du dépôt, utilisez directement le moteur `makedebpkg`.
Par exemple, pour libstrangle sur Debian 13 :

```sh
makedebpkg --validate packages/libstrangle/libstrangle.debscript
makedebpkg --suite trixie --arch amd64 packages/libstrangle/libstrangle.debscript
```

## Entretenir les recettes

Les noms de recettes indiquent leur mode d’acquisition et de suivi. Les suffixes
suivants sont recommandés.

| Suffixe | Signification |
| --- | --- |
| `-latest` | Compilation de la dernière release stable Git |
| `-git` | Suivi de HEAD ou d’une branche Git |
| `-bin`, `-deb`, `-appimage` | Artefact à version fixe |
| `-latest-bin`, `-latest-deb`, `-latest-appimage` | Dernier artefact de release stable |
| `-dkms`, `-dkms-git` | Module à version fixe ou suivi d’une branche Git |
| `-repo` | Configuration d’un dépôt APT |

Le nom de la recette identifie `pkgname`, le dossier du catalogue et le fichier
Debscript. Le champ `packages` conserve le nom des paquets Debian produits.
Par exemple, la recette `mangohud-latest` produit `mangohud` et la recette
`lutris-latest-deb` produit `lutris`. Le guide Debscript décrit les champs
correspondants.

Debstall compile les recettes dans un chroot propre par défaut. Une recette
Debscript vit dans `packages/<nom>/<nom>.debscript`, avec ses fichiers
auxiliaires déclarés directement dans la recette. Le modèle `sample.debscript`
et le guide `client/apps/makedebpkg/docs/DEBSCRIPT.md` décrivent le format.
Le dossier `BACKUP/` conserve les anciennes recettes, les outils Pacscript,
la CI Repology et les éléments du catalogue du client Bash. Le futur client
Rust disposera de son propre catalogue.

## Veille et mises à jour Repology

Les Debscripts suivis avec `pkgver = "latest"` résolvent leur version lors de
la construction à partir de `repology = ["project: nom-repology"]`. Les
recettes Git avec `release = "latest"` suivent les releases stables. Les
recettes à version fixe doivent être mises à jour explicitement.
