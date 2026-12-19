# Debstall Recipes

Recettes personnelles pour Debian. Certaines nécessitent des bibliothèques
multiarch ou des en-têtes de noyau. Vérifiez la compatibilité avec votre système
avant de les installer. Pour libstrangle, l’architecture i386 doit déjà être activée sur un hôte amd64.
MangoHud utilise une [recette debscript unique](packages/mangohud/README.md),
compilée nativement dans les chroots amd64/i386 par le moteur Rust autonome.

## Ajouter le dépôt

Une installation neuve de [Debstall](https://github.com/Xdavius/debstall)
utilise déjà ce dépôt. Si vous avez conservé une liste de dépôts existante,
vous pouvez y ajouter la branche `main` avec cette commande :

```sh
debstall -A https://raw.githubusercontent.com/Xdavius/debstall-recipes/main
```

Pour remplacer une ancienne source, ajoutez la nouvelle URL puis retirez
l’ancienne entrée avec `debstall -Rr`.

## Entretenir les recettes

Debstall compile les recettes dans un chroot propre par défaut. Ne déclarez
`clean_build=false` que si une recette doit utiliser l’environnement de l’hôte.
Les fichiers annexes (patches, scripts, descripteurs `.dsc`) à copier dans le
chroot sont listés dans `.debstall-files`, un chemin relatif par ligne.

Une recette convertie vit dans `packages/<nom>/<nom>.debscript`, avec ses fichiers
auxiliaires déclarés dans la recette. Ne pas conserver une copie `.pacscript`
ni son ancien `.SRCINFO` pour le même nom. Le modèle `sample.debscript` et le
guide `client/apps/makedebpkg/docs/DEBSCRIPT.md` du projet décrivent ce format.

Les recettes non encore converties restent en `.pacscript`, avec leur `.SRCINFO`.
Pour ces recettes historiques, depuis la racine du dépôt :

```sh
./scripts/srcinfo.sh write packages/<nom>/<nom>.pacscript
./scripts/srcinfo.sh build all
```

Ajoutez à la révision les changements de `.SRCINFO`, `packagelist` et `srclist`.
Ces deux listes historiques ne couvrent que les pacscripts restants ;
`candidates.index` et `recipe-files.index` couvrent les deux formats.
Les anciens fichiers conservés dans `archive/` sont hors de l’index Pacstall.
Voir le [modèle de dépôt Pacstall](https://github.com/pacstall/pacstall-programs).

## Veille et mises à jour Repology

Toutes les recettes actives, y compris les dépendances imbriquées de Mesa,
indiquent leur projet avec `repology=("project: nom-repology")`.
La CI `.github/workflows/repology.yml` tourne chaque jour à 05:23 UTC et peut
être déclenchée depuis **Actions → Repology updates → Run workflow**.
Elle utilise une seule branche `automation/repology-updates` et crée ou
actualise **une PR globale** pour l’ensemble du dépôt.

La comparaison utilise les versions marquées `newest` par Repology. Les
préversions et versions non fiables sont ignorées ; une recette en avance
n’est jamais rétrogradée. Le scanner ne source pas les pacscripts.
Les projets partagés ne sont interrogés qu’une fois et les appels sont
espacés conformément à la [limite de l’API Repology](https://repology.org/api).
Une panne de l’API fait échouer le scan avant toute écriture de recette.

Pour les recettes vérifiables, la CI actualise `pkgver`, remet `pkgrel` à 1
s’il existe et recalcule les sommes de contrôle des nouvelles sources HTTPS,
pour toutes les architectures déclarées. Elle régénère les `.SRCINFO` et
les index. Les archives partagées sont téléchargées une seule fois.
Cela vérifie la disponibilité des sources, **pas la réussite d’une compilation**.
La PR reste à examiner avant fusion.

Les recettes Git, les patches/fichiers locaux à revalider, les sources Debian
avec `.dsc`, les versions ambiguës, les URL figées et les sources indisponibles
sont signalés dans la même PR et dans `.github/repology-report.md`.
Les sources Debian demandent une mise à jour coordonnée du descripteur,
des patches et des dépendances ; changer uniquement `pkgver` ne suffit pas.
ULWGL reste référencé sous son nom historique : son absence de Repology
est signalée, sans le confondre avec son successeur.

Vérifier sans modifier les recettes :

```sh
python3 scripts/repology-update.py
python3 -m unittest discover -s tests -p 'test_repology*.py' -v
```

Appliquer localement les mises à jour vérifiables :

```sh
python3 scripts/repology-update.py --apply --body /tmp/repology-pr.md
```

Sur GitHub, activer **Settings → Actions → General → Workflow permissions →
Allow GitHub Actions to create and approve pull requests**. Le workflow demande
les droits `contents: write` et `pull-requests: write` et utilise le
`GITHUB_TOKEN` fourni par GitHub ; aucun secret personnel n’est nécessaire.
Voir la [documentation de create-pull-request](https://github.com/peter-evans/create-pull-request#workflow-permissions).
La CI ne fusionne aucune PR automatiquement.

## Package discovery index

Run `bash scripts/candidate-index.sh` to publish `candidates.index` and
`recipe-files.index`. Rebuilding `srclist` also refreshes these files.
The generator reads `.SRCINFO` for the remaining pacscripts and obtains debscript
metadata from `makedebpkg --candidate-row`, without executing recipe code.
Set `MAKEDEBPKG` to the engine executable when needed. Otherwise it searches
the release/debug binaries in the sibling `client` checkout, then PATH.
The version field uses the common `makedebpkg` suffix.
The generator fails if a debscript cannot be read; it never falls back to a
removed pacscript. File manifests exclude deleted paths and retain local inputs.

The discovery records use `|` separators. Their fields are recipe name,
kind, source, source suite, target suite, architectures, version, description,
recipe filename, clean-build flag, Backports flag and binary outputs. Debscript
records append optional binary names, a flag for implicit native outputs, and
named optional groups as semicolon-separated `group=package,package` entries.
Architectures use commas and binary outputs use semicolons. An output can
append `~architectures` to override the recipe architectures. File records
contain the recipe name and a relative tracked path. Discovery reads these
records without executing pacscript code.
