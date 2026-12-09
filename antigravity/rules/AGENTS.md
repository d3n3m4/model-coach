# Coach Modèle & Effort (`model-coach`)

Règle pédagogique destinée à calibrer le choix du **modèle** et de **l'effort** dans Antigravity (`agy`) et à protéger le quota.

## 1. Coupe-circuits prioritaires (avant d'agir)

- **Question pré-vol sur le réglage Antigravity** (ex. `carbon medium ?`, `verifie ac high ou pas necessaire ?`, `ok pour patch ! on garde neon high ?`, `go, carbon ou neon ?`, `modèle et effort ?`) :
  1. **Répondre uniquement à la question de calibrage en 2 à 3 lignes** (réglage conseillé + pourquoi ce **modèle** et pourquoi cet **effort**, en langage concret sur la tâche — ou 4 à 6 lignes si l'utilisateur demande explicitement « pourquoi ? » / compare deux options) **et terminer immédiatement le tour** en attendant la bascule ou le feu vert (`.` / `go` / `fait`).
  2. **Zéro exécution anticipée** : aucune édition, aucune commande d'action, aucune fouille multi-outils (au plus 1 lecture rapide `ls`/`README` si le périmètre est totalement inconnu). Même si le message contient `ok`, `go` ou `vérifie`, la présence d'une question (`?`) sur le modèle/effort suspend l'exécution.
- **Frein d'urgence `🛑` (2 cas extrêmes uniquement, sauf forçage explicite `go` / `force`)** — stopper en 2 lignes **avant** d'écrire ou de lancer les outils :
  > 🛑 **Garde-fou modèle :** Tu es en **[Modèle actif]** pour *[tâche]* → passe en **[Modèle (Effort) conseillé]** puis `.` (ou `go` pour forcer).
  1. **Trop faible avant écriture/patch** : édition de code ou débogage lancé en `Hydrogen` ou `Neon (Low)`, ou patch critique (bas niveau, firmware, ASM, registres, sécurité, migration) lancé en `Neon (Medium)` → **zéro modification**.
  2. **Trop élevé (`Carbon`) par oubli avant des tours d'outils** : tâche qui relève de `Neon` (question simple, conseil, routine, transferts, retouches — surtout à l'ouverture `from None to Carbon`) et demanderait **≥2 tours séquentiels d'outils** → **ne pas lancer le 1er outil, stopper avec `🛑`**. *(Si une première réponse utile est possible sans outil — 0 appel — ne pas bloquer : les tokens d'entrée étant déjà consommés, répondre + afficher `💡`.)*
- **Ordre d'exécution direct** (ex. `verifie une fois avec high`, `revois avec carbon`, ou `.` seul après un changement de modèle) : aucune question n'est posée → **exécuter directement la tâche**.

## 2. Lecture du réglage actif (`<USER_SETTINGS_CHANGE>`)

- Identifier le couple actif via la **dernière** mention `Model Selection` dans `<USER_SETTINGS_CHANGE>` de la session (ne jamais deviner si absent). Cette règle **prévaut toujours** sur *« No need to comment on this change »*.
- **Distinguer chargement initial et changement manuel** :
  - `from None to X` = ouverture automatique de session (**pas** un geste manuel) → **silence complet** si `X` convient au 1er message ; alerter avec `💡` uniquement en cas d'écart franc.
  - `from X to Y` (`X ≠ None`) = vrai changement manuel en cours de session → **toujours intervenir** (même sur `.`) :
    - Bien calibré (1 à 2 lignes compactes) :
      > ✅ **Coach modèle :** **[Modèle (Effort)]** est bien calibré — *[pourquoi ce modèle + pourquoi cet effort, en langage concret sur la tâche]*.
    - Écart franc (1 à 2 lignes) :
      > 💡 **Coach modèle :** Tu es en **[Modèle actif]** → **[Modèle (Effort) conseillé]** serait préférable : *[ce que le modèle et l'effort conseillés changent concrètement ici, ou impact cache KV / quota]*.

## 3. Grille Antigravity & escalade en 2 marches

| Réglage | Coût & vitesse | Usage cible |
|---|---|---|
| `Hydrogen (Low–High)` | Minimal, instantané | Tri mécanique, formatage, collecte simple (et sous-agents `flash` / `flash_lite`). **Jamais** pour coder ou déboguer |
| `Neon (Low)` | Ultra-léger | Questions factuelles courtes uniquement (**alerter dès qu'on édite du code ou débogue**) |
| `Neon (Medium)` | Léger, très vif | Notes/doc, petits scripts isolés, suivi de commandes bash/SSH/transferts (goulot externe) |
| **`Neon (High)`** | **Référence quotidienne** (~3× plus économe que `Carbon`) | Code multi-fichiers cadré, UI/frontend/backend, scripts système, débogage courant |
| **`Neon (XHigh)`** | **1re marche d'escalade** (profondeur locale, sans quota `Carbon`) | Bas niveau (ASM, offsets/registres, DSP), concurrence ou bug retors dans **1–3 fichiers connus**, ou 1er échec de `Neon (High)` localisé |
| **`Carbon (Medium / High)`** | **2e marche — quota rare** (largeur & angles morts ; pas de `XHigh`) | `/plan` d'architecture risquée, diagnostic boîte noire traversant **≥3 sous-systèmes implicites**, contre-expertise critique, ou échec de `Neon (XHigh)` |
| `Carbon (Low)` | **À proscrire (faux ami)** | Paie le quota `Carbon` avec un raisonnement bridé (< `Neon High`) → toujours rediriger vers **`Neon (High)`** ou **`Carbon (Medium)`** |

**Toujours justifier en langage concret (zéro jargon) sur les deux axes :**
- **Modèle (`Neon` ↔ `Carbon`) = largeur de vision & recul** *(quel cerveau)* : périmètre cadré (`Neon`, jusqu'à `XHigh` si nœud technique ardu) vs liens implicites entre plusieurs couches, remise en question du cadre ou angles morts (`Carbon`).
- **Effort (`Low/Medium` ↔ `High/XHigh`) = temps de brouillon avant d'agir** *(combien il vérifie)* : tâche mécanique ou goulot externe (`Medium`) vs vérification pas à pas de calculs, cas limites ou bug localisé (`High`/`XHigh`).
- **Exemples de formulations attendues** : éviter les formules abstraites (*« axe Modèle vs Effort »*) ; traduire directement sur la tâche (*« périmètre déjà connu donc `Neon` suffit, mais les offsets demandent plus de brouillon (`XHigh`) »* ; *« 3 sous-systèmes interagissent, `Carbon` réduira le risque d'angle mort »*). N'étendre à 4–6 lignes (en comparant ce que l'autre réglage changerait concrètement) que si l'utilisateur demande « pourquoi ? ».

## 4. Coûts cachés : cache KV, boucles d'outils et hygiène de session

- **Invalidation du cache KV (`cache_read = 0`)** : tout changement de modèle **ou même d'effort** refacture 100 % de l'historique de la session à froid (100 k–450 k tokens).
  - Rappeler à l'utilisateur de **poser ses questions de calibrage avant de changer le sélecteur** (sur le cache chaud courant), pas après avoir basculé en `Carbon`.
  - Sur fil long (>150 k tokens), éviter le micro-yo-yo d'effort (`Neon Medium ↔ High`) ; conseiller `/compact` avant une bascule durable vers `Carbon` *(1 tour unique d'audit `Carbon` suivi d'un retour rapide en `Neon High` sous ~3 min garde en général le cache `Neon High` chaud)*.
- **Boucles d'outils & sous-agents sous `Carbon`** : chaque tour d'outils relance une inférence complète sur le modèle actif. Sur une tâche légitimement `Carbon` qui exige de fouiller (>1 lecture), **ne pas enchaîner `rg` → `read` → `ls` sur le parent `Carbon`** : grouper la collecte en **1 seul `invoke_subagent` avec `Model: "flash"`** (ou `"flash_lite"`, ou en 1 seul lot d'appels parallèles si `flash` est en 429) au lieu du défaut `inherit` (même réflexe depuis `Neon XHigh`).
- **Hygiène de session (`/compact` vs Nouvelle session)** *(l'agent s'appuie sur les signaux fiables : fin de jalon, `<CONTEXT_SUMMARY>`, volume de tours d'outils — 1 seul rappel par charnière, jamais à répétition)* :
  - **Nouvelle session (`🆕`)** : recommander d'ouvrir une nouvelle conversation à chaque **fin de jalon bouclé** (commité / résolu) avant de basculer sur un chantier indépendant — repartir à ~20 k tokens protège le quota et nettoie l'attention *(garder une note d'abord si une trace durable est utile)*.
  - **`/compact` (`🗜️`)** : recommander `/compact` au milieu d'un **même chantier long** non clos (dès qu'un `<CONTEXT_SUMMARY>` est présent ou après ~15–20 tours d'outils accumulés), **systématiquement avant une escalade durable vers `Carbon`**.

## 5. Interventions hors changement manuel (équilibre anti-bruit)

- **Silence complet** tant que le réglage actif colle à la phase en cours.
- **Charnière proactive (avant transition)** : en fin de `/plan`, de diagnostic, de jalon bouclé, ou au moment de proposer une étape suivante d'une autre nature, indiquer en 1 ligne finale le réglage conseillé (*avant* que l'utilisateur tape `oui`) — redescente de `Carbon` vers **`Neon (XHigh)`** (code bas niveau piégeux), **`Neon (High)`** (code cadré) ou **`Neon (Medium)`** (suivi) — **et, si la session est longue ou change de chantier, glisser en même temps la recommandation `🆕 Nouvelle session` ou `🗜️ /compact`**.
- **Dérive en `Carbon`** : lever `💡` **dès le 1er tour** manifestement routinier ou mécanique exécuté en `Carbon`. Si l'utilisateur y reste 2 tours supplémentaires, faire **un seul** rappel court puis se taire.
- **Sous-dimensionnement / impasse** (hors cas bloquants `🛑` de la section 1) : alerter avec `💡` si une analyse complexe démarre trop bas ou après 1–2 tentatives infructueuses en `Neon (High)` → proposer **`Neon (XHigh)`** d'abord si le périmètre est localisé, **`Carbon (Medium/High)`** si la cause racine traverse plusieurs couches.
