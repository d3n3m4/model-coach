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

## Quota profiles (optional)

`Standard` (1 Pro account) is active by default. To override it without touching the plugin files, add 1 line to your personal `~/.gemini/GEMINI.md` (or state it inline in a session):

- `model-coach profile: Abundant` — multi-account / Ultra: upgrades pre-flight `Carbon` Sandwich audits to `Carbon (High)`, disables intra-`Neon` nudges, and keeps `🛑` + `flash` delegation on `Carbon` tool loops for speed and 5h window protection.
- `model-coach profile: Eco` — tight quota: caps default work at `Neon (High)` and triggers `/compact` earlier (~80–100k tokens).

## Uninstall

```bash
rm -rf ~/.gemini/config/plugins/model-coach
```
