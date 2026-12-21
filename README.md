# Model Coach (`model-coach`)

**Not an auto-router. Not a proxy.** `model-coach` is a set of low-noise coaching rules for your AI coding CLIs that **never switches models behind your back** — instead, it catches costly mistakes before they happen and explains *why*, so you stay in control and **build real intuition until you don't need the coach anymore**.

> Technically, these are not on-demand *skills* — they are **permanent rules** that automatically **reply in your language** and stay **100% silent** whenever your active model & effort match the task.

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

## What it looks like

```text
# [Claude Code] Pre-flight check — explains both axes + KV cache before you switch
You:   fable or opus for this?
Coach: Opus (high) — fixed scope, localized race condition; bump to xhigh first (keeps KV cache warm) before paying Fable's 2× cold cache write.   [0 tool calls]

# [Claude Code] Costly-trap & quota check — catches Fable's low default on a tight window
You:   [switches manually to Fable (low), 5h quota at 78%] .
Coach: 💡 Model coach: You are on Fable (low) [5h 78%] → /model opus + /effort high fits better: Fable low pays 2× cold cache write with throttled reasoning.

# [Antigravity] Manual switch confirmation — reinforces your instinct in 1 line
You:   [switches manually to Neon (High)] .
Coach: ✅ Model coach: Neon (High) fits well here — scoped multi-file UI refactor with clear specs.

# [Antigravity] Emergency brake — catches an accidental flagship tool loop before burning quota
You:   [still on Carbon after a plan] implement step 2
Coach: 🛑 Model guardrail: You are on Carbon (High) for scoped implementation → switch to Neon (High) then . (or go to override).   [0 tool calls]
```

## Supported CLIs

| Tool | Directory | Lineup covered | Mechanism |
|---|---|---|---|
| **Claude Code** (`≥ 2.1`) | [`claude-code/`](claude-code/) | `Haiku 5.5` / `Sonnet 5.5` / `Opus 5.5` / `Fable 5.2` + `opusplan` × `/effort` (`low` → `max`) | Plain-text rule **or** + 2 tiny `sh`/`jq` hooks (live effort, context & `5h / 7d` quota detection, zero network calls) |
| **Antigravity CLI** (`agy`) | [`antigravity/`](antigravity/) | `Helium (Medium → XHigh)` / `Neon (Low → XHigh)` / `Carbon (Medium / High)` *(+ legacy `Hydrogen` guardrails)* | 100% plain-text plugin (**zero scripts**, reads native `<USER_SETTINGS_CHANGE>`, supports `Standard` / `Abundant` / `Eco` quota profiles) |

## What you get

- **Zero-tool pre-flight circuit breaker (`?`)**: asking *"fable or opus?"*, *"carbon or neon?"*, or *"what effort?"* returns a 2–3 line recommendation and stops immediately without running any tools or burning tokens.
- **Emergency brake (`🛑`) & costly-trap guard**: halts before coding/debugging/trade-offs on an underpowered tier (`Haiku` / `Hydrogen` / `Helium Low` / `Neon Low`), before chaining routine tool loops on the top tier (`Fable` / `Carbon`), and flags false-economy defaults (`Fable low` in Claude Code, `Carbon low` in Antigravity).
- **Structured escalation & `Carbon` Sandwich**: climbs cheap-to-deep (`Sonnet → Opus → Opus xhigh/max → Fable` or `Helium → Neon High → Neon XHigh → Carbon`), and in Antigravity prescribes a surgical **1-turn `Carbon` Sandwich** before risky scale-ups or coupled architecture/UX trade-offs, then steps straight back down to `Neon` to implement.
- **Platform-accurate KV-cache awareness**:
  - **Claude Code**: bump `/effort` on `Opus` (`xhigh`/`max`) with a warm cache before paying Fable's `2×` cold cache write.
  - **Antigravity**: avoid wasteful end-of-thread micro-downshifts once the thread is warm (`>100k` tokens), since toggling effort also invalidates the cache.
- **Scout, never judge (`haiku` / `Gemini Helium (High)` subagents)**: offloads multi-step search/reading to a lightweight subagent when the parent is expensive, **while requiring the parent to directly read the 3–6 critical files** (coupled neighbors + real config/state files) before any architecture, coupling, or feature decision.
- **Proactive milestone handoffs & session hygiene**: one final line after plans, audits, or milestones to calibrate the next phase (up or down), trigger **`🗜️ /compact`** before escalating on a heavy thread, or recommend **`🆕 /clear`** / a fresh session with a ready-to-paste handoff prompt.
- **Configurable quota profiles (`agy`)**: tune aggressiveness with 1 line in `GEMINI.md` (`Standard` default, `Abundant` for multi-account/Ultra, `Eco` for tight limits) without modifying plugin files.

## Quick install

- **Claude Code**: see [`claude-code/README.md`](claude-code/README.md) (Option A plain-text only with zero scripts, or Option B full setup with live hooks).
- **Antigravity (`agy`)**: see [`antigravity/README.md`](antigravity/README.md) (copy 2 plain-text files, 10 seconds).

## License

MIT — see [`LICENSE`](LICENSE).
