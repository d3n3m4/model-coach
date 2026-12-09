# Model Coach (`model-coach`)

Low-noise coaching rules to pick the right **model × effort** pair in your AI coding CLIs — protecting your quota, prompt cache (KV cache), and latency without guessing or inventing capabilities.

> Technically, these are not on-demand *skills* — they are **permanent rules** that stay completely silent whenever your setting matches the task, stepping in only on pre-flight calibration questions, manual switches, phase transitions, or expensive oversights. Both rules automatically **reply in the user's language**.

## Supported CLIs

| Tool | Directory | Lineup covered | Mechanism |
|---|---|---|---|
| **Claude Code** (`≥ 2.1`) | [`claude-code/`](claude-code/) | `Haiku 5.5` / `Sonnet 5.5` / `Opus 5.5` / `Fable 5.2` + `opusplan` × `/effort` (`low` → `max`) | Plain-text rule **or** + 2 tiny `sh`/`jq` hooks (live effort, context & `5h / 7d` quota detection, zero network calls) |
| **Antigravity CLI** (`agy`) | [`antigravity/`](antigravity/) | `Hydrogen` / `Neon (Low → XHigh)` / `Carbon (Medium / High)` | 100% plain-text plugin (**zero scripts**, reads native `<USER_SETTINGS_CHANGE>`) |

## What you get in both

- **Zero-tool pre-flight circuit breaker**: asking *"fable or opus?"*, *"carbon or neon?"*, or *"what effort?"* returns a 2–3 line recommendation and stops immediately without running any tools.
- **Emergency brake (`🛑`)**: halts before writing code on an underpowered model, or before chaining routine tool turns by mistake on the top-tier model (`Fable` / `Carbon`).
- **Platform-accurate KV cache awareness**:
  - In **Claude Code**, changing `/effort` on the same model keeps the prompt cache warm (escalate `Opus` to `xhigh`/`max` before paying Fable's `2×` cold cache write).
  - In **Antigravity**, changing either model **or** effort invalidates the cache — avoid micro-toggling effort on long threads.
- **Lightweight subagent delegation** (`haiku` / `flash`) for codebase searches while the parent runs on an expensive model, plus **proactive handoffs** after plans/diagnostics so you remember to step back down.

## Quick install

- **Claude Code**: see [`claude-code/README.md`](claude-code/README.md) (Option A plain-text only with zero scripts, or Option B full setup).
- **Antigravity (`agy`)**: see [`antigravity/README.md`](antigravity/README.md) (copy 2 plain-text files).

## License

MIT — see [`LICENSE`](LICENSE).
