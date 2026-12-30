# pstack in DeepSeek Harness (DSH)

pstack skills use Cursor names. When running pstack skills inside **DeepSeek Harness (DSH)** (for example mounted via `@michengai/dsh-skills-manager`), read this file once per session and map each Cursor name with the tables below. `<pstack>` is `C:\Users\XIAOZHU\.gemini\config\plugins\pstack` (or `~/.gemini/config/plugins/pstack`). Never pass a tool name or field that DSH rejects.

## Tools

| Cursor | DSH | Notes |
| --- | --- | --- |
| `Task` | `subagent` / `subagent_fork` | Background by default; `subagent_fork` inherits the current conversation. Use `send_message` with the agent id to continue a run. |
| Large parallel fan-out (`swarm`, `arena`) | `subagent` (parallel calls in one turn) or `workflow` | `workflow` is DSH-native for phased multi-agent fan-out with structured results. |
| `AskQuestion` | `ask_user_question` | Returns stable question ids echoed in answers. |
| Open a todolist / `TodoWrite` | `todo_write` | Whole-list replacement on each call. |
| Run another pstack skill (`/name` or "the **name** skill") | `skill(name: "<name>")` or `read` `<pstack>/skills/<name>/SKILL.md` | Prefer DSH's `skill` tool when registered in `ctx.skills`; fall back to `read` by absolute path. |
| `Read`, `Edit`, `Write` | `read`, `edit`, `write` | Standard file tools. |
| `Glob`, `Grep` | `glob`, `grep` | `glob` returns files only (not directories); `grep` uses ripgrep syntax. |
| `Bash`, `Shell` | `pwsh` (Windows) / `bash` (POSIX) | On Windows hosts DSH exposes `pwsh`. Invoke `.sh` helpers explicitly via Git Bash (`bash <abs-path>`). |
| `WebSearch`, `WebFetch` | `web_search`, `web_fetch` | — |
| `/loop` / unattended long run | `goal` tools (`create_goal`, `get_goal`, `update_goal`) or `schedule_*` | Use `goal` for same-session continuation until done; `schedule_*` for timed reminders. |

## Subagents

DSH does not register Antigravity/Cursor named subagents (`poteto-agent`, `comment-sicko`) automatically from plugin markdown files.

| Cursor | DSH |
| --- | --- |
| `subagent_type: generalPurpose` | `subagent` with a self-contained prompt |
| `subagent_type: "poteto-agent"` | `subagent` whose prompt instructs the delegate to `read` `<pstack>/agents/poteto-agent.md`, `<pstack>/skills/poteto-mode/SKILL.md`, and `<pstack>/docs/harness/dsh.md` first |
| `subagent_type: "comment-sicko"` | `subagent` whose prompt instructs the delegate to `read` `<pstack>/agents/comment-sicko.md` and run strictly within its rules |
| `readonly: true` | `subagent` with explicit instruction `"do not edit files"` and verify `git status` afterward |
| `environment: "cloud"` / `cloud_base_branch` | Create a local `git worktree` (e.g., via `pwsh` / `git worktree add`) and pass that path as the worker's scope |
| `run_in_background: true` | Omit; `subagent` runs asynchronously by default |
| `resume` | Call `send_message` with the existing agent id, or spawn a fresh `subagent` with the prior summary |

## Models

Cursor model slugs (`claude-opus-5-5-xhigh-fast`, `claude-fable-5-2-high`, `gemini-4-neon-xhigh`) are invalid in DSH.

- Omit Cursor model slugs and use DSH's configured session/preset models (or explicitly map to models enabled in your DSH provider config).
- If running `arena` or `interrogate` multi-model panels on a single configured model, note that cross-vendor judging is unavailable and run independent subagents with distinct roles/perspectives instead.
- Do not write `~/.cursor/rules/pstack-models.mdc`. Store durable DSH user instructions in `~/.dsh/AGENTS.md` (and project-level rules in `<project>/AGENTS.md`).

## Paths & Session Transcripts

| Cursor | DSH |
| --- | --- |
| `~/.cursor/plugins/`, `.cursor-plugin/plugin.json` | `<pstack>/` |
| `~/.cursor/rules/*.mdc` | `~/.dsh/AGENTS.md` (global) or `<project>/AGENTS.md` (project) |
| `~/.cursor/skills/`, `.cursor/skills/` | `$DSH_HOME/skills/` (default `~/.dsh/skills/`) or external dirs configured in `dsh-skills-manager` |
| `~/.cursor/projects/<slug>/agent-transcripts/` | `$DSH_HOME/sessions/<slugified-cwd>/session-<uuid>/session.v4.jsonl.zstd` (concatenated zstd frames; decompress frame-by-frame with Node `zlib.zstdDecompressSync`) |

## Cursor-only & Environment Skips

When a step requires a Cursor-only feature, add `Skipped in DSH: <step>. <reason>.` and continue:

- **Cursor Automations** (`update_state` routines, `api2.cursor.sh`, `SendToUser`): skip.
- **Bugbot**: triage existing GitHub PR threads via `gh`; skip Bugbot-specific triggers/checks.
- **`cursor-team-kit`** (`/deslop`, `control-ui`, `control-cli`): use `unslop` + `no-comments` instead of `/deslop`; for UI verification use DSH's browser plugin (`dsh-browser-cdp`) when installed, otherwise skip.
- **Bundled scripts requiring `bun` or POSIX `bash`**: check `bun` / Git Bash availability on Windows first; invoke scripts through an explicit interpreter (`node <abs-path>`, `bash <abs-path>`) from the target project directory, never by bare path.
- **macOS-only steps** (iOS Simulators in `worktree-cleanup`): skip on Windows.
