---
name: arena
description: "Spawn N parallel candidates at the same task, pick a base, graft the strongest parts of the losers into it. Use for /arena, 'arena this', 'throw it in the arena', or when one attempt at a non-trivial artifact would lock in the wrong shape."
disable-model-invocation: true
---

# Arena

Open `update_steps` with one entry per phase (Frame, Fan out, Cross-judge, Pick, Graft, Verify) before launching anything.

## Phase A: Frame

Every candidate gets the same prompt, so the prompt is the contract.

1. State the artifact each candidate is producing.
2. Derive the rubric, 3-6 concrete gradeable criteria for what success looks like on *this* task. It is the picker's tool in Phase D. Candidates only see the task.
3. Pick the runners from the `arena runners` line in `~/.gemini/config/plugins/pstack/rules/pstack-models.md`, by default `Gemini Neon (High)`, `Gemini Carbon (High)`, and `pro`. `inherit` runs on the parent chat model. If `invoke_subagent` rejects a model value, substitute the nearest valid model from its `Model` enum or drop the seat, keep at least two runners, and say so. Spawn more for multiple design directions, and repeat one model when the work is generation-bound, not judgment-sensitive.
4. Give each candidate its own isolated output location (`Workspace: "share"` or `"branch"` on `invoke_subagent` for repository edits, or distinct scratch directories under the conversation's `scratch/arena-<slug>/candidate-<n>/`), per the **separate-before-serializing-shared-state** principle skill.

## Phase B: Fan out

Spawn all N subagents in one turn with `invoke_subagent` (`TypeName: "poteto-agent"` or `"self"`), each with a distinct `Role` (e.g. `Arena Candidate 1`), the task, the path to shared grounding, its own output path/workspace, and instructions to produce the artifact and a short rationale naming the alternatives it considered and what it rejected. Subagents run in the background and notify you automatically; do not poll.

If a candidate produces no output, proceed with N-1 and note the dropout.

## Phase C: Cross-judge

After all Phase B candidates complete, spawn one read-only judge (`TypeName: "research"`) from the `arena cross-judge pool` line in `~/.gemini/config/plugins/pstack/rules/pstack-models.md`, by default `Gemini Carbon (High)`, `pro`, `Gemini Neon (High)`. Prefer the first model whose family/tier differs from the parent chat's model; when all available Antigravity models share one vendor, note that cross-vendor judging is unavailable and run the distinct model tier as an independent second-opinion judge. If `invoke_subagent` rejects a model, try the next entry or skip the judge and say so. While you read in Phase D, the judge scores each candidate, by path label, on each rubric criterion and recommends a base.

## Phase D: Pick a base

Read every candidate end to end before picking. Score each against the rubric criterion by criterion, not on holistic feel, and compare with the cross-judge when Phase C ran one. Agreement on the base confirms the pick. Disagreement means one of you is biased or the rubric was ambiguous. Read both rationales before deciding.

Pick the base a future maintainer can extend most easily without breaking invariants. When two feel tied, prefer the cleaner boundary or smaller API, per the Laziness Protocol.

## Phase E: Graft

Walk each losing candidate once more for what is worth porting into the base, usually one or two things per candidate, not most of it. Fold each graft in by hand, per the **redesign-from-first-principles** principle skill, so the result stays coherent under one mental model. Don't paste mechanically.

If the candidates converge on one shape, that is strong agreement. Note it and ship the consensus shape. No graft is needed. If they wildly diverge, Phase A was under-specified. Reframe and re-run rather than averaging the divergence.

## Phase F: Verify

Verify the synthesized artifact like any other output, per the **prove-it-works** principle skill. If verification finds a problem the arena missed, either Phase A was wrong (re-frame and re-run) or a candidate caught it and you missed the graft (go back to Phase E). Don't paper over it.

## Outputs

One synthesized artifact, with a short synthesis note alongside naming the base and why, the cross-judge's verdict or that Phase C skipped the judge, each graft with its source candidate, what was rejected and why, any convergence or dropouts, and the verification result.
