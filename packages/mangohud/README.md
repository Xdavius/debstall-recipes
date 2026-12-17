# MangoHud : une recette debscript, deux architectures

`mangohud.debscript` utilise le moteur Rust et le backend Meson natif de
debhelper. La recette suit la release Git 0.8.4, dont les sources sont vérifiées
par SHA-256, et produit `mangohud:amd64` et `mangohud:i386` à la version
`0.8.4-debscript2`. L’ancienne copie pacscript et son `.SRCINFO` sont supprimés.

Depuis les clones locaux, avec le binaire Rust compilé :

```sh
client/apps/makedebpkg-rs/target/debug/makedebpkg-rs --validate recipes/packages/mangohud/mangohud.debscript
client/apps/makedebpkg-rs/target/debug/makedebpkg-rs --suite trixie --arch amd64 --arch i386 --output-dir /tmp/mangohud-debs recipes/packages/mangohud/mangohud.debscript
```

Chaque architecture utilise son chroot et ses dépendances natives. Debhelper
configure le dossier multiarch de Meson ; aucun compilateur multilib, `-m32`
ou `PKG_CONFIG_PATH` forcé n’est nécessaire. Le backend fournit Meson, Ninja et
pkgconf comme dépendances de construction. Les autres dépendances restent
déclarées dans la recette. `--wrap-mode=default` autorise Meson à télécharger
les sous-projets amont nécessaires ; Internet reste accessible dans le chroot.

`coinstallable = true` produit `Multi-Arch: same`. La sortie native est complète.
Sur un hôte amd64, la sortie i386 conserve les bibliothèques de
`/usr/lib/i386-linux-gnu/` et le manifeste Vulkan `MangoHud.x86.json`, déclaré
dans `[coinstallable_files]`. La recette déclare également le manifeste amd64
pour le cas inverse. Le moteur ne connaît aucun nom de fichier MangoHud.

Les outils et fichiers communs sont fournis par la sortie native ; un paquet
étranger construit ainsi ne fournit pas le lanceur `/usr/bin/mangohud`.
Le lanceur natif utilise le jeton dynamique `$LIB` pour choisir les bibliothèques
du jeu lancé. Les mesures Nvidia conservent NVML et XNVCtrl.
Les dépendances ELF sont calculées par `dh_shlibdeps` après le filtrage.
Les bibliothèques chargées dynamiquement restent déclarées dans `depends`.

Les outils mangoapp, mangohudctl et mangoplot sont activés. La construction de
mangoapp ajoute `libglfw3-dev` et `libxrandr-dev`. Les dépendances ELF des outils
sont calculées automatiquement. Un patch fait utiliser `/usr/bin/python3` à
mangoplot, sans dépendre de l’alias non garanti `python`.
`python3-matplotlib` et `python3-tk` sont recommandés pour le tracé et son interface
graphique ; Matplotlib dépend lui-même de NumPy. Avec une installation sans
les recommandations, installer ces deux paquets pour utiliser mangoplot.
Ces outils restent dans la sortie native ; le filtrage du paquet étranger
conserve ses bibliothèques et son manifeste Vulkan déclaré.

L’intégration de ce moteur Rust aux menus du client Debstall reste un chantier
distinct ; les commandes ci-dessus utilisent directement le moteur autonome.
