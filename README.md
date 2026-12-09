# Coach Modèle & Effort pour Claude Code (`claude-model-coach`)

Règle permanente (+ 2 micro-hooks optionnels `sh`/`jq`, ~50 lignes lisibles à l'œil nu, zéro appel réseau) pour calibrer le bon couple **`/model`** × **`/effort`** dans **Claude Code** (`Haiku 5.5`, `Sonnet 5.5`, `Opus 5.5`, `Fable 5.2`, `opusplan`) et protéger son quota `5 h / 7 j` ou sa facture API.

> Techniquement, ce n'est pas une *skill* invoquée à la demande mais une **règle permanente** (`~/.claude/rules/model-coach.md`) qui s'active silencieusement en arrière-plan, complétée par 2 petits hooks optionnels pour lire l'effort et les quotas en direct.

## Deux modes d'installation (au choix)

### Option A — Texte seul (zéro script exécuté)
Copie uniquement [`rules/model-coach.md`](rules/model-coach.md) dans `~/.claude/rules/model-coach.md`.
- **Aucun hook ni modification de `settings.json`** : tu profites déjà de la grille Claude 5, des coupe-circuits pré-vol (*« fable ou opus ? »* → réponse courte à 0 outil), du réflexe cache KV et de la délégation aux sous-agents.
- *Limite* : sans les hooks, Claude connaît son modèle mais ne voit pas automatiquement ton niveau d'`/effort` ni tes pourcentages de quota `5 h / 7 j`.

### Option B — Complète avec détection `/effort`, contexte et quota `5 h / 7 j`
Prérequis : **Claude Code ≥ 2.1** et **`jq`** (`brew install jq` / `sudo apt install jq` / `sudo pacman -S jq`).

Tu peux simplement coller l'URL de ce dépôt dans **Claude Code** :
> *« Audite https://github.com/d3n3m4/claude-model-coach et installe-le dans mon `~/.claude/` si tout est propre. »*

Ou l'installer toi-même (sauvegarde automatique `settings.json.bak-avant-model-coach`, chaînage automatique de ton éventuelle `statusLine` existante) :
```bash
git clone https://github.com/d3n3m4/claude-model-coach.git
cd claude-model-coach
./install.sh
```
*(Multi-profils : `CLAUDE_CONFIG_DIR=/chemin/profil ./install.sh` — Désinstallation propre : `./uninstall.sh`)*

## Ce que font les 2 hooks (`hooks/`)

- **[`hooks/ligne-etat.sh`](hooks/ligne-etat.sh)** (`statusLine`) : lit sur `stdin` le JSON local fourni par Claude Code (`model`, `effort`, `context_window`, `rate_limits`), enregistre l'état de la session dans `$XDG_RUNTIME_DIR/model-coach/` (ou `~/.claude/hooks/model-coach/.state` sur macOS/SSH, en `0700`/`0600`, jamais dans `/tmp` partagé), puis affiche la barre d'état (ou chaîne ton ancienne `statusLine`).
- **[`hooks/invite.sh`](hooks/invite.sh)** (`UserPromptSubmit`) : injecte 1 ligne `[model-coach] …` au tour courant en distinguant **ouverture de session** vs **changement manuel** (`Opus 5.5 (medium) → Fable 5.2 (high)`).

## Usage rapide

- **Question pré-vol** : *« opus ou fable pour ça ? »*, *« sonnet suffit ? »* → conseil en 2–3 lignes, 0 outil lancé.
- **Gros chantier cadré** : `/model opusplan` (Opus en Plan Mode `Shift+Tab`, redescente auto sur Sonnet à l'exécution).
- **Forcer malgré un garde-fou `🛑`** : répondre `go` ou `force`.

## Licence

MIT — voir [`LICENSE`](LICENSE).
