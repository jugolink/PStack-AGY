---
name: recall
description: "Reconstruct your recent working context from your own chat history, live state, and the shared record (user reports, prior fixes, incidents), then hand back a tight current-state brief. Use for 'recall my work on X', 'catch me up', 'what have I been working on', 'where did I leave off', before starting or resuming work."
disable-model-invocation: true
---

# Recall

**Before you start or resume work, you rebuild the user's recent working context and hand back a tight capsule of where things stand now and what to do next.**

Keep it tight and on-topic. Read only what the in-scope threads need, then stop.

Your context lives in two records. Your own chat history holds what you did and decided. The shared record holds everything that happened around the same code under other names: the symptoms users keep reporting, the fixes that shipped and got reverted, the errors still firing in prod. That second record lives in source control, the issue tracker, chat and issue channels, long-form docs, and error tracking. A feature with a long bug tail keeps most of its story there, so don't reconstruct it from your transcripts alone.

## Locating Antigravity history (hybrid)

1. **Primary (when `claude-mem` MCP is available):** query `claude-mem` first (`search` → `timeline` → `get_observations` / `get_transcript_segment`) scoped to the active project and time window.
2. **Workspace conversations & raw transcripts (always available; automatic fallback when `claude-mem` is absent or when exact tool output is needed):**
   - Use Antigravity's built-in `conversations` skill (`ConversationService`) to list conversations filtered to the active workspace (never cross into unrelated projects unless asked).
   - Read each matching conversation's compact transcript at `~/.gemini/antigravity/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` (Windows: `%USERPROFILE%\.gemini\antigravity\brain\<conversation-id>\.system_generated\logs\transcript.jsonl`). When `truncated_fields` appears on a line, read only that matching line in `transcript_full.jsonl`.

## Steps

1. Classify, then route. One specific prior chat to resume is the `session-pickup` playbook, not this. Turning habits into a durable skill is `automate-me`. A human-readable summary of your work is a different task. Recall loads working context across recent chats before you act. If the user already gave you a full state capsule (paths, branch, the change), use it and skip the mining.
2. Lock the scope before searching. Pin the window ("recent" is a real range, default the last 7 days), the topic if named, and the workspace (default the active one. Never read another project's transcripts without being asked). State the scope back. Never quietly turn "all" into "recent N".
3. Fan out across your chat history. Start with `claude-mem` when available, then inspect matching Antigravity conversation transcripts in the pinned window. For more than two matching transcripts, spawn parallel `invoke_subagent` workers (`TypeName: "research"`, `Model: "flash"`), each taking a slice of conversation IDs. Tell every subagent to order candidates by modification time (never by UUID), grep the topic first and read only matching regions, and skip the current conversation plus obvious noise (eval/test runs). Each returns one block per chat: topic, the user's goal, decisions, open threads, struggles and corrections, and artifacts (PRs, tickets, branches), citing `[<label>](conversation://<conversation-id>)`. Keep raw transcripts inside subagents; return only their findings to the main thread.
4. Sweep the shared record whenever the topic names a feature, file, subsystem, area, or bug. This is the default, not a judgment call, and "my work on X" does not exempt it. Spawn one investigator subagent per source (`TypeName: "self"`, `Model: "flash"` so MCP tools stay available) and ask each "what's the current state, what's been tried and didn't hold, and what are users still reporting". Run them in parallel with chat-history mining. Null results are findings. Skip an unavailable MCP and say so. Fold what comes back into the brief. Skip this step only for pure activity recall with no named target ("what did I do this week"), where your own history and live state are the entire answer.
5. Verify against live state. Take the PRs, branches, and tickets that the mining and sweep surfaced and check them with `git` and `gh`. When the answer hinges on what an agent actually did (tools run, files read, errors hit), inspect the full line in `transcript_full.jsonl` rather than a trimmed summary.
6. Write the brief to the contract below. Group by thread. Stay on the named topic.

## Output contract

Lead with the capsule, then the thread status, then the problems, then the next move. Deeper detail goes below or gets cut.

- **Capsule.** At most 5 bullets. What this work is and where it stands overall.
- **Threads.** One line each, prefixed with exactly one status tag: `[merged #N]`, `[open PR #N]`, `[in flight <branch>]`, `[verified, uncommitted]`, `[reverted #N]`, or `[planned, not started]`. A thread with no tag is not done yet, so tag it.
- **Problems.** At most 5, the recurring ones. Include the symptoms users keep reporting and any fix that shipped and was reverted, so the next attempt starts where the last one failed.
- **Next move.** The single most useful next action, concrete.

An adjacent feature or ticket stays out unless it blocks this one. When the capsule and thread lines outgrow a screen, cut detail before you cut threads. Write the brief through the **unslop** skill, cite chat findings with `conversation://<conversation-id>` and shared-record findings by their source (PR #, ticket ID, chat permalink, error-tracker issue), and sanitize private context before any public output.

**Reply:** the brief, to the contract above.
