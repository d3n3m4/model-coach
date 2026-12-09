# Model Coach (`model-coach`)

Règles pédagogiques (anti-bruit) pour choisir le bon couple **modèle × effort** dans tes CLI IA et protéger ton quota / cache KV — sans rien deviner ni réinventer les capacités réelles de chaque outil.

> Techniquement, ce ne sont pas des *skills* invoquées à la demande mais des **règles permanentes** silencieuses tant que ton réglage colle à la tâche, qui n'interviennent qu'en cas de question pré-vol, de changement manuel, de charnière de phase ou d'oubli coûteux.

## Outils pris en charge

| Outil | Dossier | Gamme couverte | Mécanisme |
|---|---|---|---|
| **Claude Code** (`≥ 2.1`) | [`claude-code/`](claude-code/) | `Haiku 5.5` / `Sonnet 5.5` / `Opus 5.5` / `Fable 5.2` + `opusplan` × `/effort` (`low` → `max`) | Règle texte seul **ou** + 2 micro-hooks `sh`/`jq` (détection effort, contexte et quotas `5 h / 7 j`, zéro réseau) |
| **Antigravity CLI** (`agy`) | [`antigravity/`](antigravity/) | `Hydrogen` / `Neon (Low → XHigh)` / `Carbon (Medium / High)` | Plugin 100 % texte (**zéro script**, lecture native de `<USER_SETTINGS_CHANGE>`) |

## Ce que ça apporte dans les deux cas

- **Coupe-circuit pré-vol à 0 outil** : une question *« fable ou opus ? »*, *« carbon ou neon ? »*, *« quel effort ? »* reçoit une réponse en 2–3 lignes et suspend l'exécution jusqu'au feu vert.
- **Frein d'urgence `🛑`** : stoppe avant une écriture sur un modèle trop faible ou avant d'enchaîner des outils routiniers par oubli sur le sommet de gamme (`Fable` / `Carbon`).
- **Réflexes cache KV propres à chaque plateforme** :
  - Sur **Claude Code**, changer `/effort` sur le même modèle garde le cache chaud (pousser `Opus` en `xhigh`/`max` avant de payer le rebuild de cache `2×` vers `Fable`).
  - Sur **Antigravity**, tout changement de modèle **ou d'effort** invalide le cache → éviter le micro-yo-yo sur fil long.
- **Délégation aux sous-agents légers** (`haiku` / `flash`) pour les fouilles quand le parent tourne sur un modèle coûteux, et **charnières proactives** en fin de plan/diagnostic pour penser à redescendre.

## Installation rapide

- **Claude Code** : voir [`claude-code/README.md`](claude-code/README.md) (Option A texte seul sans script, ou Option B complète).
- **Antigravity (`agy`)** : voir [`antigravity/README.md`](antigravity/README.md) (copie de 2 fichiers texte).

## Licence

MIT — voir [`LICENSE`](LICENSE).
