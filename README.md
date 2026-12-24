<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset=".github/assets/banner-light.svg">
    <img alt="model-coach — low-noise model &amp; effort guardrail" src=".github/assets/banner-light.svg" width="440">
  </picture>
</p>

**Not an auto-router. Not a proxy.** `model-coach` is a set of low-noise coaching rules for your AI coding CLIs that **never switches models behind your back** — instead, it catches costly mistakes before tool #1 and explains *why*, so you stay in control and **build real intuition until you don't need the coach anymore**.

> Technically, these are not on-demand *skills* — they are **permanent rules** that automatically **reply in your language** and stay **100% silent** whenever your active model & effort match the task.

## Install (10 seconds)

<details open>
<summary><strong>Antigravity CLI (<code>agy</code>)</strong> — active focus · 2 plain-text files, zero scripts</summary>

```bash
git clone https://github.com/d3n3m4/model-coach.git
mkdir -p ~/.gemini/config/plugins/model-coach
cp -r model-coach/antigravity/plugin.json model-coach/antigravity/rules ~/.gemini/config/plugins/model-coach/
```

Or ask `agy` directly: *"Copy `antigravity/plugin.json` and `antigravity/rules/AGENTS.md` from https://github.com/d3n3m4/model-coach into `~/.gemini/config/plugins/model-coach/`."*

Full options & quota profiles (`Standard` / `Abundant` / `Eco`): [`antigravity/README.md`](antigravity/README.md).

</details>

<details>
<summary><strong>Claude Code (<code>≥ 2.1</code>)</strong> — maintenance mode · Claude 5.6 · plain text or + 2 micro-hooks</summary>

```bash
# Option A — Plain text only (zero scripts)
cp model-coach/claude-code/rules/model-coach.md ~/.claude/rules/model-coach.md

# Option B — Full setup with live /effort, context & 5h/7d quota hooks
cd model-coach/claude-code && ./install.sh
```

Full setup & uninstall instructions: [`claude-code/README.md`](claude-code/README.md).

</details>

## What it looks like

```text
# [Antigravity] Manual switch confirmation — reinforces your instinct in 1 line
You:   [switches manually to Neon (High)] .
Coach: ✅ Model coach: Neon (High) fits well here — scoped multi-file UI refactor with clear specs.

# [Antigravity] Emergency brake — catches an accidental flagship tool loop before burning quota
You:   [still on Carbon after a plan] implement step 2
Coach: 🛑 Model guardrail: You are on Carbon (High) for scoped implementation → switch to Neon (High) then . (or go to override).   [0 tool calls]

# [Antigravity] One-shot Carbon Sandwich — pre-loads coupled files, then 1 surgical Carbon turn
Coach: Ready to audit the cross-service coupling on Carbon without leaving Neon:
       /model gemini-4-carbon-medium Audit the shared state lock and failure modes above.   (carbon-high on Abundant)

# [Claude Code] Pre-flight check — explains both axes + KV cache before you switch
You:   sonnet or opus xhigh for this?
Coach: Opus 5.6 (high) first — localized race condition on a warm Opus thread; scale /effort up to xhigh (keeps KV cache warm) rather than switching models.   [0 tool calls]

# [Claude Code] Quota & drift check — catches an overpowered legacy/max setting on routine work
You:   [switches manually to Fable (low), 5h quota at 78%] .
Coach: 💡 Model coach: You are on Fable (low) [5h 78%] → /model opus + /effort medium fits better: Opus 5.6 beats legacy Fable 5.2 at half the price without throttled reasoning.
```

## How escalation works

```mermaid
flowchart LR
    T["Incoming task<br/>(0-tool pre-flight)"]
    T -->|"Light / scout"| H["Helium (M–H)<br/>Haiku 5.5"]
    T -->|"Scoped build / debug"| N["Neon (H / XH)<br/>Sonnet / Opus 5.6"]
    T -->|"Scale-up / coupled trade-off"| P["Pre-load coupled files<br/>on current thread"]
    P --> C["1-turn Carbon Sandwich<br/>/model gemini-4-carbon-medium"]
    C -->|"auto-restores Neon"| N
```

*Once your active model & effort match the current phase, `model-coach` stays 100% silent.*

## Why a coach instead of automatic routing?

Most people fall into one of two traps: leaving the flagship model running on routine edits (burning quota and waiting 3× longer), or staying underpowered on a tricky bug until it loops. Auto-routers hide those trade-offs in a black box and often pick wrong.

`model-coach` acts as **training wheels that fade away**:

- **Guardrails, never hijack**: it warns you *before* an expensive tool loop or an underpowered patch (`🛑`), and you can always override with `go`.
- **Short explanations that build instinct**: every pre-flight check or manual switch gets a 1–2 line verdict (`✅` / `💡`) explaining the concrete trade-off on *your* current task — never vague labels.
- **Silent by default**: once your pick matches the phase, the coach disappears completely — zero nagging, zero clutter.

## The 3 reflexes it teaches you

1. **Model vs. Effort (two different levers)**
   - **Model** = *breadth of vision & cross-layer blind spots* (execution on a clear path vs. non-trivial design/debugging vs. high-risk multi-layer synthesis).
   - **Effort** = *depth of step-by-step verification inside a single turn* (wasted when the bottleneck is waiting on external bash/test output; decisive when solving invariants or race conditions in one shot).
2. **The hidden KV-cache bill**
   - Switching settings mid-thread can force a cold re-read/re-write of your entire 100k–450k token history — and the rules differ by CLI (in **Claude Code**, changing `/effort` on the same model keeps the cache warm while changing `/model` invalidates it; in **Antigravity**, changing *either* model or effort invalidates it).
3. **Escalate cleanly, step back down immediately**
   - Climb cheap-to-deep instead of jumping straight to the top tier, run surgical 1-turn audits before risky scale-ups, and step back down as soon as the plan is locked.

## Supported CLIs

| Tool | Directory | Status | Lineup covered | Mechanism |
|---|---|---|---|---|
| **Antigravity CLI** (`agy`) | [`antigravity/`](antigravity/) | **Active focus** | `Helium (Medium → XHigh)` / `Neon (Low → XHigh)` / `Carbon (Medium / High)` *(+ one-shot `/model` Sandwich & legacy `Hydrogen` guardrails)* | 100% plain-text plugin (**zero scripts**, reads native `<USER_SETTINGS_CHANGE>`, supports `Standard` / `Abundant` / `Eco` quota profiles) |
| **Claude Code** (`≥ 2.1`) | [`claude-code/`](claude-code/) | *Maintenance mode* | `Haiku 5.5` / `Sonnet 5.6` / `Opus 5.6` + `opusplan` × `/effort` (`low` → `max`) *(+ legacy `Fable 5.2` guard)* | Plain-text rule **or** + 2 tiny `sh`/`jq` hooks (live effort, context & `5h / 7d` quota detection, zero network calls) |

## What you get

- **Zero-tool pre-flight circuit breaker (`?`)**: asking *"carbon or neon?"*, *"sonnet or opus?"*, or *"what effort?"* returns a 2–3 line recommendation and stops immediately without running any tools or burning tokens.
- **Emergency brake (`🛑`) & costly-trap guard**: halts before coding/debugging/trade-offs on an underpowered tier (`Haiku` / `Hydrogen` / `Helium Low` / `Neon Low`, plus `Neon High` on critical low-level patches or `Abundant` cross-tool trade-offs), before chaining routine tool loops on the top tier (`Carbon` / `Opus xhigh`/`max` / legacy `Fable`), and flags false-economy defaults (`Carbon low` in Antigravity, legacy `Fable low` in Claude Code).
- **Structured escalation & one-shot `Carbon` Sandwich**: climbs cheap-to-deep (`Helium → Neon High → Neon XHigh → Carbon` or `Sonnet 5.6 → Opus 5.6 → Opus xhigh/max`), and in Antigravity pre-loads coupled files on `Neon` then hands off a native one-shot **`/model gemini-4-carbon-medium <prompt>`** (`gemini-4-carbon-high` under `Abundant`) for 1 surgical `Carbon` audit turn with automatic return to `Neon`.
- **Platform-accurate KV-cache awareness**:
  - **Antigravity**: avoid wasteful end-of-thread micro-downshifts once the thread is warm (`>100k` tokens), since toggling effort also invalidates the cache.
  - **Claude Code**: scale `/effort` on `Opus 5.6` (`medium → high → xhigh/max`) with a warm cache instead of paying a cold `/model` switch.
- **Scout, never judge (`Gemini Helium (High)` / `haiku` subagents)**: offloads multi-step search/reading to a lightweight subagent when the parent is expensive, **while requiring the parent to directly read the 3–6 critical files** (coupled neighbors + real config/state files) before any architecture, coupling, or feature decision.
- **Proactive milestone handoffs & session hygiene**: one final line after plans, audits, or milestones to calibrate the next phase (up or down), trigger **`🗜️ /compact`** before escalating on a heavy thread (`≥15` user turns or `≥12` tool loops), or recommend **`🆕 /clear`** / a fresh session with a ready-to-paste handoff prompt.
- **Configurable quota profiles (`agy`)**: tune aggressiveness with 1 line in `GEMINI.md` (`Standard` default, `Abundant` for multi-account/Ultra, `Eco` for tight limits) without modifying plugin files.

## License

MIT — see [`LICENSE`](LICENSE).
