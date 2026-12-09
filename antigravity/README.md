# Model Coach for Antigravity (`agy`)

100% plain-text plugin (**zero scripts, zero hooks**) for Google Antigravity CLI (`agy`): uses the native `<USER_SETTINGS_CHANGE>` tag to calibrate **`Hydrogen` / `Neon (Low → XHigh)` / `Carbon (Medium / High)`** and protect your KV cache and quota. Replies automatically in your language.

## Install (10 seconds)

Copy `plugin.json` and `rules/` into `~/.gemini/config/plugins/model-coach/`:

```bash
git clone https://github.com/d3n3m4/model-coach.git
mkdir -p ~/.gemini/config/plugins/model-coach
cp -r model-coach/antigravity/plugin.json model-coach/antigravity/rules ~/.gemini/config/plugins/model-coach/
```

Or ask `agy` directly:
> *"Copy `antigravity/plugin.json` and `antigravity/rules/AGENTS.md` from https://github.com/d3n3m4/model-coach into `~/.gemini/config/plugins/model-coach/`."*

## Uninstall

```bash
rm -rf ~/.gemini/config/plugins/model-coach
```
