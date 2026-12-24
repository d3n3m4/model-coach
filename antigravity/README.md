# Model Coach for Antigravity (`agy`)

100% plain-text plugin (**zero scripts, zero hooks**) for Google Antigravity CLI (`agy`): reads the native `<USER_SETTINGS_CHANGE>` tag to calibrate **`Helium (Medium → XHigh)` / `Neon (Low → XHigh)` / `Carbon (Medium / High)`** (plus legacy `Hydrogen` guardrails), protect your KV cache and quota, and teach you the *model × effort* reflex until the coach stays silent. Replies automatically in your language.

## Install (10 seconds)

Copy `plugin.json` and `rules/` into `~/.gemini/config/plugins/model-coach/`:

```bash
git clone https://github.com/d3n3m4/model-coach.git
mkdir -p ~/.gemini/config/plugins/model-coach
cp -r model-coach/antigravity/plugin.json model-coach/antigravity/rules ~/.gemini/config/plugins/model-coach/
```

Or ask `agy` directly:
> *"Copy `antigravity/plugin.json` and `antigravity/rules/AGENTS.md` from https://github.com/d3n3m4/model-coach into `~/.gemini/config/plugins/model-coach/`."*

## Quick usage

- **Pre-flight check (0 tools)**: ask *"neon or carbon?"* or *"is medium enough?"* **before** changing the selector (in `agy`, changing model or effort invalidates the KV cache).
- **Manual switch feedback**: switch model/effort then send `.` (or your prompt) — gets a 1-line `✅` confirmation or `💡` tip explaining why.
- **One-shot `Carbon` Sandwich**: before risky scale-ups, unproven toolchain capabilities, or coupled multi-tool trade-offs, the coach pre-loads any missing coupled files/configs on `Neon` and gives you a native one-shot **`/model gemini-4-carbon-high <prompt>`** (`gemini-4-carbon-medium` on `Standard`) command — 1 zero-tool `Carbon` turn to catch blind spots, then automatic return to `Neon` to code fast.
- **Override a `🛑` brake**: reply `go` or `force`.

## Quota profiles (optional)

`Standard` (1 Pro account) is active by default. To override it without touching the plugin files, add 1 line to your personal `~/.gemini/GEMINI.md` (or state it inline in a session):

- `model-coach profile: Abundant` — multi-account / Ultra: upgrades pre-flight `Carbon` Sandwich audits to `Carbon (High)` (including open-ended UX/feature trade-offs across coupled tools, with `🛑` catching open trade-offs even on `Neon (High)`), defaults stateful/logic coding to `Neon (XHigh)`, allows `Carbon` startup scoping (`Gemini Helium (High)` scout + direct parent read of critical files), disables intra-`Neon` nudges, and keeps `🛑` on scoped execution tool loops in `Carbon` for speed and 5h window protection.
- `model-coach profile: Eco` — tight quota: caps default work at `Neon (High)` (or `Helium High/XHigh` for scoped execution when weekly quota is tight) and triggers `/compact` earlier (~80–100k tokens).

## Uninstall

```bash
rm -rf ~/.gemini/config/plugins/model-coach
```
