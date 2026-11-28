# Configuration macOS et Neovim

Neovim/LazyVim, AeroSpace (univers travail et perso), Hammerspoon (gestes et ecran secondaire), Karabiner, Neovide, Lazygit et shell Zsh. Le Brewfile reprend les formules explicitement installees sur le Mac et les applications disponibles via Homebrew.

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
- Verifier les connexions de Codex et T3 Code. Le cask T3 Code peut ne pas correspondre a la version Beta utilisee sur l'ancien Mac : verifier le nom et le bundle de l'application, utilises par AeroSpace.
- Installer manuellement les applications absentes du Brewfile, notamment FocusPomo, Grok Bot, Gambonanza, Pages Creator Studio et Zscaler, ainsi que tout logiciel d'entreprise necessaire. Certaines demandent une licence ou une procedure d'entreprise.
- Le profil dbt (`~/.dbt/profiles.yml`), les cles API et SSH, les projets, les comptes, le trousseau et les donnees d'applications ne sont pas copies par cet installateur. Utiliser Assistant migration ou une methode privee autorisee par l'entreprise, puis se reconnecter si necessaire.
- Retrouver le coffre Obsidian via iCloud : il n'est pas copie dans ce depot. Ne pas ajouter de notes ou de donnees professionnelles au depot sans verifier leur confidentialite.
- La configuration actuelle suppose un Mac Apple Silicon avec Homebrew dans `/opt/homebrew`. Sur Intel ou avec un autre prefixe, adapter les chemins dans AeroSpace, Hammerspoon et Neovide.

## Secrets

Ne jamais ajouter de jeton, mot de passe, cle SSH, historique shell ou fichier `.zshrc` contenant des secrets au depot. Le modele Zsh charge facultativement `~/.config/shell/secrets.zsh`, qui reste hors du depot ; creer ce fichier en local et limiter ses droits (`chmod 600`). Renseigner les identifiants avec la procedure de l'entreprise. Une sauvegarde n'est pas un coffre-fort.

## Maintenance

Les fichiers lies sont ceux du depot : une modification locale peut apparaitre dans `git status`. Sur un Mac ou les fichiers actifs sont encore separes du depot, `./sync-config.sh` compare les configurations principales ; `./sync-config.sh --write` les copie dans le depot si leurs versions suivies n'ont pas deja de modifications. Les Spoons, le shell et les autres fichiers ne sont pas copies par cette commande. Verifier `git diff` avant chaque commit et push : les configurations peuvent contenir des donnees personnelles. Ne pas versionner les caches, licences, tokens ou fichiers propres aux machines.

Pour la reproduction la plus complete possible, l'Assistant migration Apple reste recommande en complement : ce depot ne restaure pas tous les reglages macOS, donnees, sessions et autorisations. Il faut aussi verifier les raccourcis, profils Chrome, ecrans et gestes sur le nouveau Mac.
