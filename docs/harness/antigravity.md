# pstack in Antigravity

Core pstack skills (`poteto-mode`, `setup-pstack`, `arena`, `swarm`, `interrogate`, `poteto-help`, `recall`, `automate-me`, `show-me-your-work`) and both subagents (`poteto-agent`, `comment-sicko`) are natively adapted for Antigravity. For all remaining upstream skills and playbooks that still use Cursor names, read this file once per session and map each Cursor name with the tables below.

`<pstack>` is `~/.gemini/config/plugins/pstack` (Windows: `%USERPROFILE%\.gemini\config\plugins\pstack`). Never pass a tool name, field, or model slug that Antigravity rejects.

## Tools

| Cursor | Antigravity |
| --- | --- |
| `Task` | `invoke_subagent` (follow-up on an existing subagent uses `send_message` with its `conversationId`) |
| `AskQuestion` | `ask_question` (for trivial yes/no, ask in plain text) |
| Open a todolist / `TodoWrite` | `update_steps` (and `update_focus` for fine-grained phase status) |
| Run another pstack skill (`/name` or "the **name** skill") | `read_file` on `<pstack>/skills/<name>/SKILL.md` and follow it |
| `Read`, `Edit`, `Write` | `read_file`, `edit_file`, `write_file` |
| `Bash`, `Shell` | `run_command` |
| `Grep`, `Glob` | `run_command` (`rg`, PowerShell `Get-ChildItem`/`Select-String`, or `codegraph_explore` when `.codegraph/` exists) |
| `WebSearch` | `search_web` |
| `/loop` | Recommend `/goal` or `/schedule`, or use the `schedule` tool |
| `create-skill` (Cursor built-in) | Read Antigravity's `agy-customizations` skill (`skills/<name>/SKILL.md`) or `plugin` skill |

## Subagent fields

| Cursor | Antigravity |
| --- | --- |
| `subagent_type: generalPurpose` | `TypeName: "self"` |
| `subagent_type: "poteto-agent"`, `"comment-sicko"` | `TypeName: "poteto-agent"`, `TypeName: "comment-sicko"` |
| `readonly: true` | `TypeName: "research"` |
| `readonly: false` | `TypeName: "self"` or `"poteto-agent"` |
| `environment: "cloud"` | `Workspace: "share"` (isolated working copy) or `Workspace: "branch"` (isolated clone) |
| `environment: "local"` | `Workspace: "inherit"` (default) |
| `cloud_base_branch: <b>` | Pass `Workspace: "share"` or `"branch"` and instruct the subagent to check out `<b>` first |
| `run_in_background: true` | Omit; `invoke_subagent` launches in the background automatically and notifies you when done |
| `resume` | Call `send_message` with the subagent's `conversationId`, or spawn a fresh `invoke_subagent` with prior findings |
| `file_attachments` | Pass absolute file paths in `Prompt` |
| pstack `skills/swarm/SKILL.md` | Fan out parallel workers via `invoke_subagent` (or `run_workflow`). Never call Antigravity's native `swarm` board tool unless the user explicitly ran `/swarm`. |

## Models

Antigravity's `invoke_subagent` rejects Cursor model slugs (`claude-opus-5-5-xhigh-fast`, `claude-fable-5-2-high`, `gemini-4-neon-xhigh`, etc.). Always map them to valid Antigravity `Model` values (overridable via `<pstack>/rules/pstack-models.md` written by `/setup-pstack`):

| Role / Cursor default | Antigravity `invoke_subagent` `Model` |
| --- | --- |
| `feature, refactoring`, `bug-fix`, `perf-issue`, `hillclimb`, `judgment and prose` (`claude-opus-5-5-xhigh-fast`) | `"inherit"` |
| `swarm workers`, verification, mechanical edits (`claude-opus-5-5-high-fast`) | `"flash"` |
| `arena runners`, `interrogate reviewers` | `"Gemini Neon (High)"`, `"Gemini Carbon (High)"`, `"pro"` |
| `arena cross-judge pool` | `"Gemini Carbon (High)"`, `"pro"`, `"Gemini Neon (High)"` |
| `auto` or `inherit-parent` | `"inherit"` |
| `~/.cursor/rules/pstack-models.mdc` | `<pstack>/rules/pstack-models.md` (plain markdown, no frontmatter) |

## Paths & History Retrieval (Hybrid)

| Cursor | Antigravity |
| --- | --- |
| `~/.cursor/plugins/`, `.cursor-plugin/plugin.json` | `<pstack>/`, `plugin.json` |
| `~/.cursor/skills/`, `.cursor/skills/` | `~/.gemini/config/skills/` (or `~/.agents/skills/`), `.agents/skills/` |
| `.cursor/rules/*.mdc` | `AGENTS.md`, `GEMINI.md`, or `<pstack>/rules/` |
| `https://github.com/cursor/plugins/blob/main/pstack/<path>` | `<pstack>/<path>` locally |
| `~/.cursor/projects/<slug>/agent-transcripts/<uuid>/<uuid>.jsonl` | **Hybrid lookup:** (1) query `claude-mem` MCP first when available (`search` → `timeline` → `get_observations`); (2) use Antigravity's `conversations` skill (`ConversationService`) to filter conversations by active workspace and read `~/.gemini/antigravity/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` (and `transcript_full.jsonl` for truncated lines). |

## Cursor-only & Windows / Toolchain Skips

When a step requires a Cursor-only or unavailable tool, add `Skipped in Antigravity: <step>. <reason>.` and continue:

| Feature | Antigravity / Windows handling |
| --- | --- |
| Cursor Automations (`update_state` routines, `api2.cursor.sh`, `SendToUser`) | Skip with the note above. |
| Bugbot | Ordinary GitHub PR review threads from Bugbot can still be triaged via `gh`. Skip Bugbot-specific triggers/checks when absent. |
| `cursor-team-kit` (`/deslop`, `control-ui`, `control-cli`) | Use `unslop` + `no-comments` instead of `/deslop`. For web/UI verification (`control-ui`), delegate to Antigravity's `browser` subagent. For CLI checks, run local shell verification commands. |
| `skills/poteto-mode/scripts/watch-pr` (requires `bun`) | When `bun` is not installed on Windows, use `gh pr view`, `gh pr checks`, and `gh api` directly instead. |
| `skills/show-me-your-work/scripts/log.sh` | On Windows, use `pwsh -File <pstack>/skills/show-me-your-work/scripts/log.ps1 <logfile> <phase> <decision> <why> <evidence> <result>`. |
| `skills/poteto-mode/scripts/worktree-audit.sh` & macOS iOS Simulators (`worktree-cleanup`) | Run `git worktree list` / `git branch --merged` via PowerShell; skip iOS Simulator cleanup (`simctl`) on Windows. |
| `skills/statechart/` (TLA+ / Lean 4 / `bun`) & `skills/ketchup-video/` | Require external toolchains (`bun`, TLC/TLA+, Lean 4, or video renderers); verify availability before running and report clearly if missing. |
