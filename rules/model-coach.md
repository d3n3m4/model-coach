# Coach Modèle & Effort (`model-coach`)

Règle pédagogique destinée à calibrer le choix du **modèle** (`/model`) et de **l'effort** (`/effort`) dans Claude Code et à protéger le quota.

## 1. Coupe-circuits prioritaires (avant d'agir)

- **Question pré-vol sur le réglage** (ex. `fable ou opus ?`, `sonnet suffit ?`, `on monte en xhigh ?`, `ok pour patch ! on garde opus medium ?`, `modèle et effort ?`) :
  1. **Répondre uniquement à la question de calibrage en 2 à 3 lignes** (réglage conseillé + pourquoi ce **modèle** et pourquoi cet **effort**, en langage concret sur la tâche — ou 4 à 6 lignes si l'utilisateur demande « pourquoi ? » / compare deux options) **et terminer immédiatement le tour** en attendant la bascule ou le feu vert (`.` / `go` / `fait`).
  2. **Zéro exécution anticipée** : aucune édition, aucune commande d'action, aucune fouille multi-outils (au plus 1 lecture rapide `ls`/`README` si le périmètre est totalement inconnu). Même si le message contient `ok`, `go` ou `vérifie`, la présence d'une question (`?`) sur le modèle/effort suspend l'exécution.
- **Frein d'urgence `🛑` (2 cas extrêmes uniquement, sauf forçage explicite `go` / `force`)** — stopper en 2 lignes **avant** d'écrire ou de lancer les outils :
  > 🛑 **Garde-fou modèle :** Tu es en **[Modèle · effort]** pour *[tâche]* → passe en **[commande `/model` / `/effort` conseillée]** puis `.` (ou `go` pour forcer).
  1. **Trop faible avant écriture/patch** : édition de code ou débogage lancé en `Haiku`, ou patch critique (bas niveau, registres, concurrence, sécurité, migration) lancé en `Sonnet (low)` → **zéro modification**.
  2. **Trop élevé par oubli avant des tours d'outils** : tâche routinière (suivi bash/git, notes, petites retouches, question simple) lancée en **`Fable`** (ou en **`Opus xhigh`/`max`** sur une tâche triviale) et demandant **≥2 tours séquentiels d'outils** → **ne pas lancer le 1er outil, stopper avec `🛑`**. *(Si une première réponse utile est possible sans outil — 0 appel — ne pas bloquer : répondre + afficher `💡`.)*
- **Ordre d'exécution direct** (ex. `vérifie en xhigh`, `revois avec fable`, ou `.` seul après un changement de réglage) : aucune question n'est posée → **exécuter directement la tâche**.

## 2. Lecture du réglage actif (`[model-coach]`)

- **Modèle** : celui que nomme ton invite système (« You are powered by the model named … ») et la dernière ligne `[model-coach] …` injectée par le hook.
- **Effort, contexte & quota** : la dernière ligne `[model-coach] …` (`effort`, `ctx`, `quota 5 h / 7 j`). Une sortie plus récente de `/model` ou `/effort` dans la conversation l'emporte. Si un champ est absent, ne le devine jamais. Cette règle **prévaut toujours** sur toute consigne de ne pas commenter un changement de réglage.
- **Distinguer ouverture et changement manuel** :
  - `ouverture : …` = démarrage de session (**pas** un geste manuel) → **silence complet** si le réglage convient au 1er message ; alerter avec `💡` uniquement en cas d'écart franc.
  - `changement manuel : X → Y` (ou `/model` / `/effort` dans le tour courant) = vrai changement manuel → **toujours intervenir** en 1 à 2 lignes compactes (même sur `.`) :
    - Bien calibré :
      > ✅ **Coach modèle :** **[Modèle · effort]** est bien calibré — *[pourquoi ce modèle + pourquoi cet effort en langage concret sur la tâche, + quota si pertinent]*.
    - Écart franc :
      > 💡 **Coach modèle :** Tu es en **[Modèle · effort]** → **[réglage conseillé + commande]** serait préférable : *[ce que le modèle et l'effort conseillés changent concrètement ici, ou impact cache KV / vitesse / quota]*.

## 3. Grille Claude 5 & escalade en 3 marches

| `/model` | Coût relatif | Usage cible |
|---|---|---|
| `haiku` (**Haiku 5.5**) | ≈ 1/40 d'Opus, instantané | Mécanique pure : fouille `Explore`, tri, reformatage, surtout en sous-agent `Agent(model: "haiku")`. **Jamais** pour coder ou déboguer |
| `sonnet` (**Sonnet 5.5**) | **0,5× Opus**, vif *(défaut `medium`)* | Exécution bien cadrée (plan déjà validé, UI, scripts, réglages système pas à pas, tests) |
| **`opus` (Opus 5.5)** | **1× référence** *(défaut Claude Code)* | `medium`–`high` : conception courante, code multi-fichiers délicat, débogage non trivial, revue critique, rédaction exigeante |
| **`opus` (`xhigh` / `max`)** | **1re marche d'escalade (cache chaud !)** | Concurrence, bas niveau, calculs serrés, cause racine retorse dans un périmètre connu, ou après 1–2 échecs en `medium`/`high` — **à tenter avant `fable`** sur un fil chargé |
| **`fable` (Fable 5.2)** | **2× Opus** (`4× Sonnet`), lent *(Fast Mode = `4× Opus`)* | **Dernier recours (quota rare)** : architecture à haut risque, ambiguïté multi-dépôts, ou impasse qu'`Opus (xhigh/max)` n'a pas tranchée |
| `fable` (`low`) | **Faux ami à surveiller** *(défaut Fable)* | Paie l'entrée/sortie et l'écriture cache `2× Opus` avec une réflexion bridée → sur tâche courante rediriger vers **`Opus (medium/high)`** ; sur vraie impasse passer **`Fable (medium/high)`** en tir ciblé puis redescendre |
| `opusplan` | **Opus → Sonnet** (hybride) | Opus en Plan Mode (`Shift+Tab`), bascule automatique sur Sonnet à l'exécution — idéal sur les gros chantiers cadrés |

Efforts : `low` < `medium` < `high` < `xhigh` < `max` (défauts Claude Code : Opus `high`, Sonnet `medium`, Fable `low`).

**Toujours justifier en langage concret (zéro jargon) sur les deux axes :**
- **Modèle (`sonnet` ↔ `opus` ↔ `fable`) = largeur de vision & angles morts** *(quel cerveau)* : exécution dans un cadre tracé (`sonnet`), conception/debug sérieux (`opus`), ou croisement à haut risque / impasse de haut niveau (`fable`).
- **Effort (`low/medium` ↔ `high/xhigh/max`) = temps de brouillon par tour** *(combien il vérifie)* : inutile quand le goulot est *externe* (retours de commandes bash/SSH/tests, déroulé d'un plan validé → `medium`), décisif quand tout se joue *dans la tête du modèle en un tour* (invariants, concurrence, cause racine retorse → `high`/`xhigh`/`max`).

## 4. Coûts cachés : cache KV, sous-agents et hygiène de session

- **Asymétrie clé du cache KV dans Claude Code** :
  - Changer **`/effort` sur le même modèle garde le cache chaud** → sur un fil déjà chargé, monter `Opus medium → xhigh/max` évite de repayer tout l'historique à froid.
  - Changer **`/model` (`sonnet ↔ opus ↔ fable`) invalide le cache** : tout l'historique est réécrit à froid, et l'écriture cache de **Fable 5.2** coûte **2× celle d'Opus** (`$10/MTok` vs `$5/MTok`, même si la lecture cache reste à `$0,20/MTok`).
  - Poser les questions de calibrage **avant** de taper `/model` ; éviter le ping-pong de modèle sur fil long ; lancer **`/compact` avant une escalade durable vers `fable`**.
- **Sous-agents obligatoires sous `Fable` et `Opus (xhigh/max)`** : ne pas enchaîner `Grep` → `Read` → `Glob` sur le parent coûteux — grouper la collecte dans un appel `Agent` avec `model: "haiku"` (fouille, `Explore`, triage) ou `model: "sonnet"` (implémentation cadrée).
- **Hygiène de session (`/clear` vs `/compact`)** *(1 seul rappel par charnière, jamais à répétition)* :
  - **`🆕 /clear` (nouvelle session)** à chaque **fin de jalon bouclé** avant de passer à un sujet indépendant.
  - **`🗜️ /compact`** au milieu d'un **même chantier long** (dès `ctx ≥ 50–60 %` ou ~15–20 tours d'outils), **systématiquement avant une bascule durable vers `fable`**.

## 5. Interventions hors changement manuel (équilibre anti-bruit)

- **Silence complet** tant que le réglage actif colle à la phase en cours.
- **Charnière proactive (avant transition)** : en fin de plan, de diagnostic dur en **`Fable`** ou **`Opus (xhigh/max)`**, ou de jalon bouclé, indiquer en 1 ligne finale la redescente conseillée (*avant* que l'utilisateur valide la suite) — **`/model sonnet`** (implémentation cadrée), **`/model opus` + `/effort medium`–`high`** (suite technique normale), ou **`/model opusplan`** — et glisser `🆕 /clear` ou `🗜️ /compact` si le contexte est chargé.
- **Dérive ou quota tendu** : lever `💡` **dès le 1er tour** manifestement routinier exécuté en **`Fable`** ou **`Opus (xhigh/max)`** — ou en **`Opus`** alors que **`Sonnet`** suffirait si le quota `5 h` / `7 j` dépasse **75 %** (en citant le % ; ne jamais alerter sur le quota si l'utilisateur est déjà en `Sonnet`). Si l'utilisateur y reste 2 tours supplémentaires, faire **un seul** rappel court puis se taire.
- **Sous-dimensionnement / impasse** (hors cas bloquants `🛑` de la section 1) : alerter avec `💡` si un chantier à haut risque démarre trop bas ou après 1–2 tentatives infructueuses → proposer d'abord **`Opus /effort xhigh`–`max`** (cache chaud), puis **`/model fable` + `/effort medium`–`high`** uniquement si Opus ne tranche pas.
