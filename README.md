# Configuration macOS et Neovim

Neovim/LazyVim, AeroSpace (univers travail et perso), Hammerspoon (gestes et ecran secondaire), Karabiner, Neovide, Lazygit et shell Zsh.

## Installation sur un nouveau Mac

1. Installer [Homebrew](https://brew.sh/) et les outils de developpement proposes par macOS.
2. Cloner ce depot :

   ```sh
   git clone https://github.com/i-Batal/config-lazy-vim.git ~/.config/nvim
   cd ~/.config/nvim
   ```

3. Examiner ce qui sera fait, puis installer :

   ```sh
   ./install.sh --dry-run
   ./install.sh
   ```

L'installateur utilise `Brewfile`, installe Oh My Zsh et ses deux plugins, puis cree des liens vers le depot. Il **conserve les fichiers deja presents** et indique ceux qui n'ont pas ete remplaces. Pour les remplacer en gardant une sauvegarde individuelle a cote de chaque fichier, utiliser `./install.sh --backup-existing`. Cela comprend `.zshrc` : sa sauvegarde peut contenir des secrets, ne pas la publier.

Pour ne creer que les liens, sans installer d'applications : `./install.sh --links-only`. Les options peuvent etre combinees avec `--dry-run` et `--backup-existing`.

## Etapes manuelles

- Autoriser AeroSpace, Hammerspoon et Karabiner dans les reglages macOS quand ils le demandent. Activer leur lancement a la connexion si necessaire.
- Se connecter a Chrome, Obsidian, Teams, WhatsApp et aux autres services. Les profils Chrome (`Default`, `Profile 2`, `Profile 3`) et titres de fenetres peuvent differer sur un nouveau Mac : adapter `macos/aerospace/aerospace.toml`.
- Installer Codex et T3 Code separement, puis verifier leurs connexions. Ils ne sont pas installes par le Brewfile.
- Retrouver le coffre Obsidian via iCloud : il n'est pas copie dans ce depot. Ne pas ajouter de notes ou de donnees professionnelles au depot sans verifier leur confidentialite.
- La configuration actuelle suppose un Mac Apple Silicon avec Homebrew dans `/opt/homebrew`. Sur Intel ou avec un autre prefixe, adapter les chemins dans AeroSpace, Hammerspoon et Neovide.

## Secrets

Ne jamais ajouter de jeton, mot de passe, cle SSH, historique shell ou fichier `.zshrc` contenant des secrets au depot. Le modele Zsh charge facultativement `~/.config/shell/secrets.zsh`, qui reste hors du depot ; creer ce fichier en local et limiter ses droits (`chmod 600`). Renseigner les identifiants avec la procedure de l'entreprise. Une sauvegarde n'est pas un coffre-fort.

## Maintenance

Les fichiers lies sont ceux du depot : une modification locale peut apparaitre dans `git status`. Verifier les changements avant chaque commit et push, notamment les configurations d'applications susceptibles d'enregistrer des donnees personnelles. Ne pas versionner les caches, licences, tokens ou fichiers propres aux machines.
