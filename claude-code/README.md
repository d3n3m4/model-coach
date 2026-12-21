# Model Coach for Claude Code

A permanent rule (+ 2 optional `sh`/`jq` micro-hooks, ~50 lines each, readable at a glance, zero network calls) to calibrate **`/model`** × **`/effort`** in **Claude Code** (`Haiku 5.5`, `Sonnet 5.5`, `Opus 5.5`, `Fable 5.2`, `opusplan`), protect your `5h / 7d` quota or API spend, and build your intuition until the coach stays silent. Replies automatically in your language.

## Two install options

### Option A — Plain text only (zero scripts executed)
Copy only [`rules/model-coach.md`](rules/model-coach.md) into `~/.claude/rules/model-coach.md`.
- **No hooks, no `settings.json` edits**: you still get the full Claude 5 escalation ladder, zero-tool pre-flight answers (*"fable or opus?"*), KV cache guidance, and subagent delegation rules.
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
- **[`hooks/prompt-hook.sh`](hooks/prompt-hook.sh)** (`UserPromptSubmit`): injects one compact `[model-coach] …` line per prompt, distinguishing **session start** vs **manual switch** (`Opus 5.5 (medium) → Fable 5.2 (high)`).

## Quick usage

- **Pre-flight check (0 tools)**: ask *"opus or fable for this?"* or *"is sonnet enough?"* **before** running `/model` — gets a 2–3 line answer explaining both axes (model breadth vs effort depth).
- **Manual switch feedback**: after switching `/model` or `/effort`, send `.` (or your prompt) to get a 1-line `✅` confirmation or `💡` tip (including catching the costly `Fable (low)` default).
- **Well-scoped multi-step work**: use `/model opusplan` (Opus in Plan Mode via `Shift+Tab`, auto-drops to Sonnet for execution).
- **Heavy threads & escalation**: try `/effort xhigh` or `max` on `Opus` first (warm KV cache), and run `/compact` before escalating to `Fable`.
- **Override a `🛑` brake**: reply `go` or `force`.
