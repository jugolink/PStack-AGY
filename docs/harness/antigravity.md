# pstack in Antigravity

pstack skills use Cursor names. In Antigravity, read this file once per session whenever any pstack skill or subagent is used, then map each Cursor name in a skill with the tables below. `<pstack>` is `~/.gemini/config/plugins/pstack` (on Windows: `%USERPROFILE%\.gemini\config\plugins\pstack`). If a Cursor field has no row, drop it and say so. Never pass a field or value that an Antigravity tool schema rejects.

## Tools

| Cursor | Antigravity |
| --- | --- |
| `Task` | `invoke_subagent` (follow-up on an existing subagent uses `send_message` with its `conversationId`) |
| `AskQuestion` | `ask_question` (for trivial yes/no, ask in plain text) |
| Open a todolist, or copy steps into the todolist tool | `update_steps` (and `update_focus` for fine-grained phase status) |
| Run another pstack skill (`/name` or "the **name** skill") | `read_file` on `<pstack>/skills/<name>/SKILL.md` and follow it. |
| `Read`, `Edit`, `Write` | `read_file`, `edit_file`, `write_file` |
| `Bash`, `Shell` | `run_command` |
| `Grep`, `Glob` | `run_command` (e.g., `rg`, PowerShell `Get-ChildItem`/`Select-String`, or `codegraph_explore` if `.codegraph/` exists) |
| `WebSearch` | `search_web` |
| `/loop` | Recommend `/schedule` or `/goal`, or use the `schedule` tool for timers/cron |

## Subagent fields

| Cursor | Antigravity |
| --- | --- |
| `subagent_type: generalPurpose` | `TypeName: "self"` |
| `subagent_type: "poteto-agent"`, `"comment-sicko"` | `TypeName: "poteto-agent"`, `TypeName: "comment-sicko"` |
| `readonly: true` | `TypeName: "research"` |
| `readonly: false` | `TypeName: "self"` or `"poteto-agent"` |
| `environment: "cloud"` | `Workspace: "share"` (isolated working copy sharing repo storage) or `Workspace: "branch"` (isolated clone) |
| `environment: "local"` | `Workspace: "inherit"` (default) |
| `cloud_base_branch: <b>` | Pass `Workspace: "share"` or `"branch"` and instruct the subagent to check out `<b>` first |
| `run_in_background: true` | Omit. `invoke_subagent` always launches in the background and notifies you automatically; never poll |
| `resume` | If the subagent is still alive, call `send_message` with its `conversationId`; otherwise spawn a new subagent with `invoke_subagent` and include the prior result in `Prompt` |
| `file_attachments` | Pass absolute file paths in `Prompt` |
| pstack's `skills/swarm/SKILL.md` | Fan out parallel workers with `invoke_subagent` (or `run_workflow` for large scripted fan-outs). Do **not** call Antigravity's native `swarm` tool unless the user explicitly invoked `/swarm`. |

## Models

Antigravity's `invoke_subagent` rejects Cursor model slugs (`claude-opus-5-5-xhigh-fast`, `claude-fable-5-2-high`, `gemini-4-neon-xhigh`, etc.). Always map them before calling `invoke_subagent`:

| Cursor | Antigravity `invoke_subagent` `Model` |
| --- | --- |
| `auto` or `inherit-parent` | `"inherit"` (or omit `Model`) |
| `claude-opus-5-5-xhigh-fast`, `claude-fable-5-2-high`, `gemini-4-neon-xhigh` | `"inherit"` by default (or the model configured in `<pstack>/rules/pstack-models.md`, e.g., `"Gemini Neon (High)"`, `"Gemini Neon (XHigh)"`, `"pro"`) |
| `claude-opus-5-5-high-fast` (routine / verification / `swarm workers`) | `"inherit"` or `"flash"` / `"Gemini Neon (Medium)"` |
| Panel roles (`arena runners`, `arena cross-judge pool`, `interrogate reviewers`) | Pick distinct available models from `invoke_subagent`'s `Model` enum (for example `"Gemini Neon (High)"`, `"Gemini Carbon (High)"`, `"pro"`, or `"inherit"`). When all available models are from one vendor, state that cross-vendor judging is unavailable and run distinct model tiers/families instead. |
| `~/.cursor/rules/pstack-models.mdc` | `<pstack>/rules/pstack-models.md` (if absent, use the defaults above) |

## setup-pstack

When running `/setup-pstack` in Antigravity:

- **Detect**: Enumerate only the model values accepted by `invoke_subagent`'s `Model` parameter (`inherit`, `pro`, `flash`, `flash_lite`, and available named models such as `Gemini Neon (XHigh)` / `(High)` / `(Medium)` / `(Low)`, `Gemini Carbon (...)`, etc.).
- **Budget mapping**: Map `large` → High/XHigh (or `inherit`), `medium` → Medium/High, `small` → Low/Medium or `flash`.
- **Write**: Write `<pstack>/rules/pstack-models.md` as plain markdown (no `.mdc` frontmatter), containing the `# defaults`, `# budget`, and per-role lines using Antigravity model values. Never write `~/.cursor/rules/pstack-models.mdc`.

## Paths

| Cursor | Antigravity |
| --- | --- |
| `~/.cursor/plugins/`, `.cursor-plugin/plugin.json` | `~/.gemini/config/plugins/pstack/`, `plugin.json` |
| `~/.cursor/skills/`, `.cursor/skills/` | `~/.gemini/config/skills/` (or `~/.agents/skills/`), `.agents/skills/` |
| `.cursor/rules/*.mdc` | `AGENTS.md`, `GEMINI.md`, or `<pstack>/rules/` |
| `https://github.com/cursor/plugins/blob/main/pstack/<path>` | `<pstack>/<path>` when present locally; read the local copy instead of fetching |
| `~/.cursor/projects/<slug>/agent-transcripts/<uuid>/<uuid>.jsonl` | `~/.gemini/antigravity/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` (and `transcript_full.jsonl` for untruncated fields) |

## Cursor-only & environment skips

Antigravity has no Cursor Automations, Bugbot runner, Cursor cloud agent dashboard, `cursor-team-kit`, or Cursor `Alt+Enter` custom mode. When a step requires one, add one line to your reply — `Skipped in Antigravity: <step>. <reason>.` — and continue without stopping or retrying.

| Feature | Antigravity handling |
| --- | --- |
| Cursor Automations (`update_state` routines, `api2.cursor.sh/automations`, `SendToUser`) | Skip with the note above. |
| Bugbot | Ordinary GitHub PR review threads from Bugbot can still be triaged via `gh`. Skip steps that start, wait for, or configure Bugbot when absent. |
| `cursor-team-kit` (`/deslop`, `control-ui`, `control-cli`) | Use `unslop` / `no-comments` instead of `/deslop`. For web/UI verification (`control-ui`), delegate to Antigravity's built-in `browser` subagent. Skip `control-cli` unless a local shell verification script replaces it. |
| Built-in PR tool | Use `gh pr create` / `gh pr view` / `gh pr checks` via `run_command`. |
| Helper scripts requiring `bun` (`skills/poteto-mode/scripts/`, `skills/statechart/scripts/`) | Check whether `bun` is installed first. If absent on Windows, note it and use `node` / `gh` / `git` equivalents instead of failing silently. |
| macOS-only cleanup (iOS Simulators in `worktree-cleanup`) | Skip on Windows with one note line. |
