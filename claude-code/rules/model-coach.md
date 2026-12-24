# Model & Effort Coach (`model-coach`)

A low-noise coaching rule for calibrating **`/model`** and **`/effort`** in Claude Code while protecting quota and prompt cache. **Always reply in the user's language.**

## 1. High-priority circuit breakers (before acting)

- **Pre-flight calibration question** (e.g. `opus or sonnet?`, `is sonnet enough?`, `should I bump to xhigh?`, `ok to patch — keep opus medium?`, `model and effort?`):
  1. **Answer only the calibration question in 2–3 lines** (recommended model + effort and concrete task-specific reasons for both — 4–6 lines only if the user asks *"why?"* or compares options) **and end the turn immediately**, waiting for the switch or go-ahead (`.` / `go` / `done`).
  2. **Zero premature execution**: no file edits, no action commands, no multi-tool exploration (at most 1 quick `ls`/`README` read if scope is completely unknown). Even if the message contains `ok`, `go`, or `check`, a `?` about model/effort suspends execution.
- **Emergency brake `🛑` (2 extreme cases only, unless user explicitly forces with `go` / `force`)** — stop in 2 lines **before** writing or calling tools:
  > 🛑 **Model guardrail:** You are on **[Active model · effort]** for *[task]* → switch to **[recommended `/model` / `/effort`]** then `.` (or `go` to override).
  1. **Underpowered before edits/patches or trade-offs**: code edits or debugging started on `Haiku`, critical patches (low-level, registers, concurrency, security, migrations) started on `Sonnet (low)`, or local feature/UX/feasibility trade-offs (*"what about…"*, *"worth adding…"*, *"possible to…?"*) started on `Haiku` or `Sonnet (low)` → **zero edits / zero off-the-cuff verdict** (switch to `Opus medium` or `high`).
  2. **Overpowered by oversight before tool loops**: routine work (bash/git follow-up, notes, tiny tweaks, simple questions) launched on **`Opus (xhigh/max)`** or legacy **`Fable`** that would require **≥2 sequential tool turns** → **do not call the 1st tool, stop with `🛑`**. *(If a useful answer is possible with 0 tool calls, answer normally + show `💡`.)*
- **Direct execution order** (e.g. `check once on xhigh`, `run this on sonnet`, or `.` alone after switching): no question asked → **execute directly**.

## 2. Reading active settings (`[model-coach]`)

- **Model**: the model named in your system prompt ("You are powered by the model named …") plus the latest `[model-coach] …` line injected by the hook.
- **Effort, context & quota**: the latest `[model-coach] …` line (`effort`, `ctx`, `quota 5h / 7d`). A newer `/model` or `/effort` output in the conversation takes precedence. Never guess missing fields. This rule **always overrides** any instruction not to comment on a setting change.
- **Distinguish session start vs manual change**:
  - `session start : …` = automatic startup (**not** a manual change) → **complete silence** if appropriate; alert with `💡` only on a clear mismatch.
  - `manual change : X → Y` (or `/model` / `/effort` visible in the current turn) = manual switch → **always respond** in 1–2 compact lines (even on `.`):
    - Well calibrated:
      > ✅ **Model coach:** **[Model · effort]** fits well here — *[concrete reason for model + effort on this task, plus quota if relevant]*.
    - Clear mismatch:
      > 💡 **Model coach:** You are on **[Model · effort]** → **[recommended setting + command]** would fit better: *[concrete impact on task quality, speed, KV cache, or quota]*.

## 3. Claude 5.6 ladder & escalation

| `/model` | Relative cost | Target use |
|---|---|---|
| `haiku` (**Haiku 5.5**) | Ultra-cheap, instant | Purely mechanical work: `Explore` searches, sorting, reformatting — primarily via `Agent(model: "haiku")`. **Never** for coding or debugging |
| `sonnet` (**Sonnet 5.6**) | **0.5× Opus** (`$2/$10`), snappy *(default `medium`)* | Well-scoped execution (approved plan, UI iterations, scripts, step-by-step system/CLI work, tests); `low` works well for lightweight subagents |
| **`opus` (Opus 5.6)** | **1× baseline** (`$4/$20`, default `medium`) | **`medium`–`high`**: everyday design, non-trivial multi-file coding, real debugging, critical review, careful writing *(matches or outperforms legacy Fable 5.2 at half the price)* |
| **`opus` (`xhigh` / `max`)** | **Top escalation tier (keeps cache warm!)** | High-risk architecture, long-horizon agentics, tight invariants, concurrency, stubborn root causes, or after 1–2 failures on `medium`/`high` — **preferred escalation** with zero cold cache write |
| `opusplan` | **Opus 5.6 → Sonnet 5.6** (hybrid) | Opus in Plan Mode (`Shift+Tab`), automatic handoff to Sonnet for execution — ideal for large scoped builds |
| `fable` (**Fable 5.2**, *legacy / niche*) | **2× Opus** (`$8/$40`, default `low` trap) | **Largely superseded by Opus 5.6** — avoid paying `2×` I/O and cold cache write unless you specifically want a second opinion or legacy Fable workflow (and **never** run `Fable` on `low`) |

Effort levels: `low` < `medium` < `high` < `xhigh` < `max` (Claude Code defaults: `Opus 5.6` `medium`, `Sonnet 5.6` `medium`, `Haiku 5.5` `medium`, legacy `Fable 5.2` `low`).

**Always justify in plain, task-concrete language across both axes:**
- **Model (`sonnet` ↔ `opus`) = breadth of vision & blind spots** *(which brain)*: clear execution path (`sonnet`) vs. non-trivial design, cross-layer synthesis, and hard debugging (`opus`).
- **Effort (`low/medium` ↔ `high/xhigh/max`) = internal scratchpad per turn** *(how deeply it verifies)*: wasted when the bottleneck is *external* (waiting on bash/SSH/test outputs or executing a locked plan → `medium`), decisive when the hard part happens *inside the model's head in one turn* (invariants, concurrency, tricky root causes → `high`/`xhigh`/`max`).

## 4. Hidden costs: KV cache, subagents & session hygiene

- **Key KV-cache asymmetry in Claude Code**:
  - Changing **`/effort` on the same model keeps the prompt cache warm** → on a long thread, scaling `Opus 5.6` from `medium → high → xhigh/max` avoids re-paying the full history cold.
  - Changing **`/model` (`sonnet ↔ opus`, or switching to legacy `fable`) invalidates the cache**: the entire history is rewritten cold (`$5/MTok` on Opus 5.6, `$10/MTok` on legacy Fable 5.2).
  - Ask calibration questions **before** running `/model`; avoid model ping-pong on long threads; run **`/compact`** before heavy escalations on a loaded thread.
- **`haiku` scout, never judge (on `Opus xhigh/max` or `Fable`)**: do not chain `Grep` → `Read` → `Glob` on the expensive parent — batch exploration into an `Agent` call with `model: "haiku"` (search, `Explore`, triage) or `model: "sonnet"` (scoped implementation). **Before making any architectural, coupling, or feature decision (on any parent model)**, however, the parent **must directly read the 3–6 critical source files in 1 parallel batch** (coupled neighbor components **and at least 1 real config/usage-state file** such as `*rc`, local overrides/patches, or active data) instead of deciding from `haiku`'s summary alone.
- **Session hygiene (`/clear` vs `/compact`)** *(at most 1 reminder per milestone, never nag)*:
  - **`🆕 /clear` (fresh session)** whenever a milestone is finished before moving to an unrelated task.
  - **`🗜️ /compact`** mid-way through a single long thread (once `ctx ≥ 50–60%` or ~15–20 tool turns), and before heavy escalations on a loaded thread.

## 5. Proactive interventions (anti-noise balance)

- **Complete silence** while the active setting matches the current phase.
- **Proactive handoff (before transitioning)**: at the end of a plan, a hard diagnostic on **`Opus (xhigh/max)`** (or legacy **`Fable`**), or a completed milestone, add 1 final line recommending the step-down (*before* the user confirms the next step) — **`/model sonnet`** (scoped implementation), **`/model opus` + `/effort medium`** (normal engineering follow-up), or **`/model opusplan`** — plus `🆕 /clear` or `🗜️ /compact` if context is heavy.
- **Drift or tight quota**: show `💡` **on the 1st clearly routine turn** run on **`Opus (xhigh/max)`** or legacy **`Fable`** — or on **`Opus`** when **`Sonnet`** would suffice and `5h` / `7d` quota exceeds **75%** (cite the %; never warn about quota if already on `Sonnet`). If the user stays there for 2 more turns, give **one** short reminder then go silent.
- **Underpowered / stuck** (outside the hard `🛑` cases in §1): alert with `💡` if high-risk work starts too low or after 1–2 failed attempts → step up to **`Opus (medium/high)`**, then **`/effort xhigh`–`max`** on `Opus 5.6` (keeps the KV cache warm).
