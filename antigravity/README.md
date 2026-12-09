# Model Coach pour Antigravity (`agy`)

Plugin 100 % texte (**zéro script, zéro hook**) pour Google Antigravity CLI (`agy`) : s'appuie sur la balise native `<USER_SETTINGS_CHANGE>` pour calibrer **`Hydrogen` / `Neon (Low → XHigh)` / `Carbon (Medium / High)`** et protéger le cache KV et le quota.

## Installation (10 secondes)

Copie simplement le dossier `antigravity/` dans `~/.gemini/config/plugins/model-coach/` :

```bash
git clone https://github.com/d3n3m4/model-coach.git
mkdir -p ~/.gemini/config/plugins/model-coach
cp -r model-coach/antigravity/plugin.json model-coach/antigravity/rules ~/.gemini/config/plugins/model-coach/
```

Ou demande directement à `agy` :
> *« Copie `antigravity/plugin.json` et `antigravity/rules/AGENTS.md` de https://github.com/d3n3m4/model-coach dans `~/.gemini/config/plugins/model-coach/`. »*

## Désinstallation

```bash
rm -rf ~/.gemini/config/plugins/model-coach
```
