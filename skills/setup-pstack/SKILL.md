---
name: setup-pstack
description: Configure which models pstack uses per role and at what reasoning budget. Detects your available Antigravity models and writes an always-applied plugin rule that overrides the skill defaults. Use for /setup-pstack, "configure pstack models", "pstack budget", or changing pstack's model choices.
---

# Setup pstack

Write `~/.gemini/config/plugins/pstack/rules/pstack-models.md` (Windows: `%USERPROFILE%\.gemini\config\plugins\pstack\rules\pstack-models.md`), a plain-markdown plugin rule (no frontmatter) that sets pstack's `invoke_subagent` `Model` value per role.

## Steps

### 1. Detect available models

Inspect the `Model` enum of the `invoke_subagent` tool in this session. That is the authoritative list of valid Antigravity model values (for example: `inherit`, `pro`, `flash`, `flash_lite`, `Gemini Neon (XHigh)`, `Gemini Neon (High)`, `Gemini Neon (Medium)`, `Gemini Neon (Low)`, `Gemini Carbon (High)`, `Gemini Carbon (Medium)`, `Gemini Carbon (Low)`, `Gemini Helium (...)`, `Gemini Hydrogen (...)`). Never write a model value that is not in `invoke_subagent`'s `Model` enum. `inherit` is always valid and runs the role on the parent chat model.

### 2. Load current state

The default Antigravity role-to-model mapping is the table in Step 5 below. If `~/.gemini/config/plugins/pstack/rules/pstack-models.md` already exists, read it and treat its `# budget` line and role values as current choices. Otherwise start from Step 5 defaults. Drop any retired role name not listed in Step 5, and replace any legacy Cursor model slugs (`claude-opus-*`, `claude-fable-*`, `gemini-4-*`, `auto`, `inherit-parent`) with the corresponding Antigravity defaults, telling the user what was migrated.

### 3. Budget, map, and confirm

**(a) Ask for a budget.** Use `ask_question` with these exact three options, naming the current budget when recorded (or noting that `large` matches the Antigravity skill defaults):

- `large — high/xhigh reasoning`
- `medium — medium/high reasoning`
- `small — low/medium & flash reasoning`

**(b) Apply it.** Map each role from the defaults (preserving custom user choices on re-runs unless changing tier):

- `large`: keeps Step 5 defaults (`inherit` for code/judgment, `flash` for `swarm workers`, `Gemini Neon (High), Gemini Carbon (High), pro` for panels).
- `medium`: lowers named models one tier where available (`Gemini Neon (Medium)`, `Gemini Carbon (Medium)`, `pro`, `flash`); `inherit` stays `inherit`.
- `small`: lowers named models two tiers (`Gemini Neon (Low)`, `Gemini Carbon (Low)`, `flash`, `flash_lite`); `inherit` stays `inherit`.

**(c) Show the roles and confirm.** Show every role with its mapped Antigravity `Model` value. Ask via `ask_question` whether to accept as-is or adjust specific roles.

- For panel roles (`arena runners`, `interrogate reviewers`), the comma-separated list length sets how many parallel subagents run.
- `arena cross-judge pool` is ordered by preference; Arena picks the first model whose tier/family differs from the parent model when possible.
- `swarm workers` is the default model for parallel slices and verification.

### 4. Validate

Every model value written must exist in `invoke_subagent`'s `Model` enum (no Cursor slugs, no `-fast` suffixes). If any chosen value is invalid, stop and ask again.

### 5. Write the rule

Overwrite `~/.gemini/config/plugins/pstack/rules/pstack-models.md` as plain markdown (no YAML frontmatter) so Antigravity loads it cleanly as a plugin rule. Shape:

```markdown
# pstack Antigravity model configuration. One line per role. Delete a line or file to fall back to skill defaults.
# `inherit` runs the role on the parent chat model.
# defaults: antigravity-1
# budget: large (high/xhigh)
feature, refactoring: inherit
bug-fix: inherit
perf-issue: inherit
hillclimb: inherit
judgment and prose: inherit
arena runners: Gemini Neon (High), Gemini Carbon (High), pro
arena cross-judge pool: Gemini Carbon (High), pro, Gemini Neon (High)
swarm workers: flash
interrogate reviewers: Gemini Neon (High), Gemini Carbon (High), pro
```

### 6. Confirm

Tell the user the rule was written to `~/.gemini/config/plugins/pstack/rules/pstack-models.md` (this file is gitignored in the plugin repo so personal model choices never conflict with upstream syncs) and applies to new sessions. Re-running `/setup-pstack` updates it.

### 7. Offer a verification skill (optional)

Check whether the active project has a `verify-*` skill or scripted harness. If not, offer once: "want a project-local verification skill, so agents can drive the app the way a user does and prove changes work? I can generate one with `/create-verification-skill`."

### 8. Offer a formal verification skill (optional)

Check whether the active project has a formal verification skill. If not, offer once: "want a formal verification skill, so agents can prove a key property of your code holds in every case in scope? I can generate one with `/create-formal-verification-skill`."
