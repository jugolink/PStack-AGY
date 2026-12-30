---
name: swarm
description: "Fan out N parallel subagent workers, drain them, and return one report. Use for pstack swarm fan-out, 'swarm this', or parallel coverage, races, gauntlets, and exploration."
disable-model-invocation: true
---

# Swarm

> **Antigravity note:** This skill fans out parallel subagents using `invoke_subagent` (or `run_workflow` for large scripted sweeps). Do **not** call Antigravity's native `swarm` board tool unless the user explicitly invoked Antigravity's built-in `/swarm` session command.

## Start

Open `update_steps` with one entry per phase before launching anything.

1. Frame
2. Fan out
3. Aggregate
4. Report

## Phase A: Frame

1. State the done predicate and the artifact or report the swarm must return.
2. Choose the shape. Partition into slices, race N workers on identical briefs, or mix both. For a race or mixed shape, declare `first pass`, `rank all`, or `best-of` before spawning.
3. Pick the worker model from the `swarm workers` line in `~/.gemini/config/plugins/pstack/rules/pstack-models.md`. If the rule or that line is missing, use `flash`. For `inherit`, pass `Model: "inherit"` (or omit `Model`). If `invoke_subagent` rejects a model value, fall back to `flash`, then `inherit`, and say so. For a model race, name each arm's model up front.
4. Give each worker its own writable output when it writes (`Workspace: "share"` or `"branch"` on `invoke_subagent`, or distinct scratch paths). When workers verify or measure commits, each brief names the exact SHAs. A measurement brief also names the method (sample count, what one sample is, order). The worker records both in its result.

## Phase B: Fan out

Spawn all N workers in one turn with `invoke_subagent`:
- `TypeName: "self"` (or `"research"` for strictly read-only slices, or `"poteto-agent"` when applying full poteto-mode discipline)
- `Workspace: "share"` (or `"branch"`) when workers edit or build concurrently; `"inherit"` for read-only workers
- `Model`: the Step 3 model
- Distinct `Role` per worker (e.g., `Slice Worker 1`, `Race Worker 2`)

When a worker must start from a non-default branch, pass `Workspace: "share"` or `"branch"` and instruct the worker to check out that branch first.

Every brief stands alone. Include the goal, scope, exact slice or race arm, how to verify, and what to report. Reports use `PASS`, `ISSUES`, or `BLOCKED` with evidence. A worker that can prove a defect reports `ISSUES` and lists every issue it can prove, not only the first.

Subagents run in the background and notify you automatically; do not poll. If a worker drops out, proceed with N-1 and note it.

## Phase C: Aggregate

Read the terminal results. Drop a result that does not record the SHAs and method its brief names, and respawn that worker once. After a second miss, record a gap. A gap does not count as a pass. For coverage, every required slice needs a result. For a race, apply the selection rule declared up front. Use first pass, rank all, or best-of. Do not paste raw worker dumps.

## Phase D: Report

Return one consolidated in-chat report with a result table, issue one-liners, gaps or dropouts, and the race rule when used.
