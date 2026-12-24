# Model Coach for Claude Code

> **Status (maintenance mode):** Updated for **Claude 5.6** (`Opus 5.6` / `Sonnet 5.6`), while active development and daily testing are currently focused on [`antigravity/`](../antigravity/). Both the plain-text rule and the `statusline.sh` / `prompt-hook.sh` hooks are model-version agnostic and continue to work out of the box; PRs welcome.

A permanent rule (+ 2 optional `sh`/`jq` micro-hooks, ~50 lines each, readable at a glance, zero network calls) to calibrate **`/model`** × **`/effort`** in **Claude Code** (`Haiku 5.5`, `Sonnet 5.6`, `Opus 5.6`, `opusplan`, plus legacy `Fable 5.2` guardrails), protect your `5h / 7d` quota or API spend, and build your intuition until the coach stays silent. Replies automatically in your language.

## Two install options

### Option A — Plain text only (zero scripts executed)
Copy only [`rules/model-coach.md`](rules/model-coach.md) into `~/.claude/rules/model-coach.md`.
- **No hooks, no `settings.json` edits**: you still get the full Claude 5.6 escalation ladder, zero-tool pre-flight answers (*"opus or sonnet?"*), KV cache guidance, and subagent delegation rules.
- *Limitation*: without the hooks, Claude knows its active model from the system prompt, but cannot automatically see your active `/effort` level or `5h / 7d` quota percentages.

### Option B — Full setup with live `/effort`, context & `5h / 7d` quota detection
Requirements: **Claude Code ≥ 2.1** and **`jq`** (`brew install jq` / `sudo apt install jq` / `sudo pacman -S jq`).

You can simply paste the repo link into **Claude Code**:
> *"Audit the `claude-code/` folder in https://github.com/d3n3m4/model-coach and install it into my `~/.claude/` if everything looks clean."*

Or run the installer yourself (automatically backs up `settings.json` to `settings.json.bak-before-model-coach` and chains any existing `statusLine` command):
```bash
git clone https://github.com/d3n3m4/model-coach.git
cd model-coach/claude-code
./install.sh
```
*(Custom profile dir: `CLAUDE_CONFIG_DIR=/path/to/profile ./install.sh` — Clean removal: `./uninstall.sh`)*

## What the 2 hooks do (`hooks/`)

- **[`hooks/statusline.sh`](hooks/statusline.sh)** (`statusLine`): reads the local JSON Claude Code pipes on `stdin` (`model`, `effort`, `context_window`, `rate_limits`), stores per-session state in `$XDG_RUNTIME_DIR/model-coach/` (or `~/.claude/hooks/model-coach/.state` on macOS/SSH with `0700`/`0600` permissions, never in shared `/tmp`), and either chains your existing `statusLine` or prints a minimal built-in bar.
- **[`hooks/prompt-hook.sh`](hooks/prompt-hook.sh)** (`UserPromptSubmit`): injects one compact `[model-coach] …` line per prompt, distinguishing **session start** vs **manual switch** (`Opus 5.6 (medium) → Opus 5.6 (xhigh)`).

## Quick usage

- **Pre-flight check (0 tools)**: ask *"opus or sonnet for this?"* or *"should I bump to xhigh?"* **before** running `/model` — gets a 2–3 line answer explaining both axes (model breadth vs effort depth).
- **Manual switch feedback**: after switching `/model` or `/effort`, send `.` (or your prompt) to get a 1-line `✅` confirmation or `💡` tip (including catching unnecessary switches to legacy `Fable 5.2`).
- **Well-scoped multi-step work**: use `/model opusplan` (Opus 5.6 in Plan Mode via `Shift+Tab`, auto-drops to Sonnet 5.6 for execution).
- **Heavy threads & escalation**: scale `/effort high` → `xhigh` / `max` on `Opus 5.6` first (keeps the KV cache warm, and matches/beats legacy `Fable 5.2` at half the price).
- **Override a `🛑` brake**: reply `go` or `force`.
