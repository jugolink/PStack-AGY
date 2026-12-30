---
name: poteto-help
description: Guides users through pstack setup, /poteto-mode, and picking the skill, playbook, or principle for a task in Antigravity. Type /poteto-help with a question.
disable-model-invocation: true
---

# Poteto help

Answer the user's question about pstack, hand them a prompt they can send, and link the local file (`file:///...`) the answer came from. For a help question, don't start the work. The user asked how, and a pstack run spends real tokens, so let them send the prompt.

A message that asks for work, such as "use pstack to fix this bug", is not a help question. Read [`poteto-mode`](../poteto-mode/SKILL.md) and do the work under it.

This file maps questions to the skills and guide pages that hold the answers. Those files own the details. Read the file you route to before you quote it, and trust it when it disagrees with this map.

## Find out what they need

Infer the need from the message and the conversation. A named situation, such as "which skill reviews a PR?", goes straight to its section. If the need is still unclear, ask one multiple-choice question via `ask_question` with these options, then answer only the section they pick:

- Get set up
- Start a task with `/poteto-mode`
- Pick a skill for a situation
- Fix a run that went wrong
- Make pstack my own

Check the state that changes the answer, and mention it only when it does:

- No `~/.gemini/config/plugins/pstack/rules/pstack-models.md` means `/setup-pstack` hasn't run yet, so roles use Antigravity defaults (`inherit` for code/judgment, `flash` for workers/verification, `Gemini Neon (High), Gemini Carbon (High), pro` for panels).
- No `verify-*` skill or other app harness in the project means agents have no scripted way to drive the app. Mention `/create-verification-skill` when the question is about proving a change works.
- No formal verification skill in the project means no property is checked past what tests reach. Mention `/create-formal-verification-skill` when the question is about a race, an invariant, or another case tests rarely hit. When one exists and the code it covers changed after the commit it records as last in sync, mention `/maintain-formal-verification-skill` if the question touches that code.

When the model rule is missing and it matters, ask whether the user wants to pick a model for each role and a reasoning budget now. It matters when the user is new, the question is about setup or cost, or the answer depends on which models run. Ask at most once per chat. Offer two choices:

- Now: give them `/setup-pstack` to type, and answer their question too.
- Later: answer their question, and add one line saying every role keeps its default model until they run `/setup-pstack`.

## Get set up

1. Confirm the global plugin is enabled at `[pstack](customization://pstack)` (located at `~/.gemini/config/plugins/pstack`).
2. Optionally run [`/setup-pstack`](../setup-pstack/SKILL.md) to pick a budget and write `~/.gemini/config/plugins/pstack/rules/pstack-models.md`.
3. Start a real task with `/poteto-mode`, a goal, and a check that can pass or fail.

Installing changes nothing until you invoke a skill: 58 skills set `disable-model-invocation: true` so they stay out of everyday prompts; only `/setup-pstack` is model-discoverable by default. See [`USAGE-ANTIGRAVITY.md`](../../USAGE-ANTIGRAVITY.md) and [`docs/harness/antigravity.md`](../../docs/harness/antigravity.md) for Antigravity specifics, and [`references/prompting.md`](references/prompting.md) to word a first prompt.

If cost is the worry, say where tokens go and how to spend fewer: subagents and multi-model review panels spend extra tokens. Rerun `/setup-pstack` and pick `small` or `flash` / `inherit`, or shorten panel lists. Save `/poteto-mode` for work that needs rigor.

## Start a task with `/poteto-mode`

`/poteto-mode` matches the task to a playbook, copies the playbook's steps into `update_steps`, and runs the other skills as the steps need them. A good prompt states the goal and how to tell it's done. It doesn't list skills, because a hand-written sequence tends to drop or reorder steps the playbook would keep. Read [`references/prompting.md`](references/prompting.md) before you help word one.

In Antigravity, start each new rigorous task with `/poteto-mode` (there is no Cursor `Alt+Enter` custom mode). For long unattended runs, combine `/poteto-mode` with Antigravity's `/goal` or `/schedule`. `/poteto-mode` automatically spawns delegates via `invoke_subagent` with `TypeName: "poteto-agent"`.

## Pick a skill

The default answer is `/poteto-mode`, which runs most of the others when its steps need them. Name a skill directly when the user wants more or less of something than the playbook gives. Read the skill before you recommend it, and give one example prompt.

| The user wants to | Skill |
|---|---|
| Do any non-trivial task with rigor | [`/poteto-mode`](../poteto-mode/SKILL.md) |
| Check that the agent understood their goal and the problem before it starts | [`/in-your-own-words`](../in-your-own-words/SKILL.md) |
| Get a prompt rewritten deeper, not bigger, before sending it | [`/sharpen`](../sharpen/SKILL.md) |
| Learn the expert words for what they're building and rewrite the description | [`/reframe`](../reframe/SKILL.md) |
| Know how code works now, or where new code should live | [`/how`](../how/SKILL.md) |
| Know why code is shaped this way, or where a number came from | [`/why`](../why/SKILL.md) |
| Understand a change or subsystem, explained plainly | [`/teach`](../teach/SKILL.md) |
| Catch up on their own recent work on a topic | [`/recall`](../recall/SKILL.md) |
| Catch up on what changed in this chat since their last message | [`/ketchup`](../ketchup/SKILL.md) |
| Catch up like `/ketchup`, as a short subtitled slide video | [`/ketchup-video`](../ketchup-video/SKILL.md) |
| Know what a small diff could break outside itself | [`/blast-radius`](../blast-radius/SKILL.md) |
| Settle types and module shape before code that crosses a function boundary | [`/architect`](../architect/SKILL.md) |
| Get several parallel attempts at one brief, merged into the best one | [`/arena`](../arena/SKILL.md) |
| Run parallel subagent checks over slices or races and return one report | [`/swarm`](../swarm/SKILL.md) |
| Have parallel adversary reviewers try to break a diff with run-proven findings | [`/interrogate`](../interrogate/SKILL.md) |
| Fix a bug test-first when a cheap local test exists | [`/tdd`](../tdd/SKILL.md) |
| Apply TypeScript rules to `.ts` or `.tsx` work | [`/typescript-best-practices`](../typescript-best-practices/SKILL.md) |
| Strip comments before review using `comment-sicko` | [`/no-comments`](../no-comments/SKILL.md) |
| Clean AI tells out of prose | [`/unslop`](../unslop/SKILL.md) |
| Write docs, an RFC, a README, a PR description, or a commit message to a standard | [`/technical-writing`](../technical-writing/SKILL.md) |
| Hear the last reply again in plain words | [`/bro`](../bro/SKILL.md) |
| Give agents a scripted way to drive the app and prove behavior | [`/create-verification-skill`](../create-verification-skill/SKILL.md) |
| Bring a verification skill and its feature map back in line with the app | [`/maintain-verification-skill`](../maintain-verification-skill/SKILL.md) |
| Formally verify a race, invariant, or property that tests rarely reach | [`/create-formal-verification-skill`](../create-formal-verification-skill/SKILL.md) |
| Bring a formal verification back in line after covered code changed | [`/maintain-formal-verification-skill`](../maintain-formal-verification-skill/SKILL.md) |
| Show a TLA+ model or Lean 4 proof as Mermaid charts | [`/statechart`](../statechart/SKILL.md) |
| Vet a performance number before reporting or acting on it | [`/benchmark-checklist`](../benchmark-checklist/SKILL.md) |
| Run a large or cross-cutting change with a custom playbook | [`/figure-it-out`](../figure-it-out/SKILL.md) |
| Keep a reviewable TSV decision log during a long run | [`/show-me-your-work`](../show-me-your-work/SKILL.md) |
| Pick an Antigravity model for each role and a reasoning budget | [`/setup-pstack`](../setup-pstack/SKILL.md) |
| Turn their own working habits into a personal `-mode` skill | [`/automate-me`](../automate-me/SKILL.md) |
| Turn what a finished task taught into skill edits | [`/reflect`](../reflect/SKILL.md) |
| Stop agents from repeating the same mistakes in this repo | [`/correct`](../correct/SKILL.md) |
| Audit agent-facing prose and delete text that fails blinded ablation | [`/no-prose`](../no-prose/SKILL.md) |
| Find their way around pstack | `/poteto-help` |

Close calls:

- `/how` explains what the code does. `/why` explains the reasons. `/teach` runs one or both and explains the result plainly.
- `/arena` gives every worker the same brief and merges the best parts. `/swarm` splits work into slices or a race and returns one report (distinct from Antigravity's native `/swarm` multi-agent board).
- `/interrogate` reviews the diff. `/blast-radius` looks for breakage outside the diff and proves the one fact that makes the change safe.
- `/recall` rebuilds context across recent sessions (`claude-mem` + `conversations` + transcripts). `/ketchup` covers only this chat since the user's last message. Resuming one specific session or branch is the Session pickup playbook.
- `/figure-it-out` designs one rigorous run. The Autonomous run playbook drives one task to a finish condition.
- `/correct` starts from recurring agent mistakes and encodes fixes. `/no-prose` audits existing docs, rules, and skills top-down and deletes prose that fails blinded ablation.

Antigravity replacements for Cursor-only references:

- `/deslop` → **unslop** + **no-comments**
- `control-ui` → Antigravity's built-in `browser` subagent
- `/loop` → Antigravity's `/goal` or `/schedule`
- `/create-skill` → Antigravity's `agy-customizations` or `plugin` skill

## Playbooks and principles

Playbooks are step lists inside `/poteto-mode`, not standalone skills, so they have no slash command. Inside `/poteto-mode`, describing the task picks one, and these phrases name one directly:

- "babysit this pr" or "check on pr 123" runs Babysit (drives the PR to merge-ready and stops there; does not merge unless asked).
- "land the stack" runs Shipping.
- "take over this branch" runs Session pickup.
- "pause safely" runs Pause safely.
- "full autopilot on this queue" runs Autopilot-full. "autopilot, don't merge" runs Autopilot-stack.
- "run the eval playbook" runs Eval.

For structured planning before execution, combine with Antigravity's `/plan` or `/grill-me`, or ask `/poteto-mode` for the [Multi-phase plan playbook](../poteto-mode/playbooks/multi-phase-plan.md).

Principles are one-rule skills that `/poteto-mode` reads and cites in its replies. Steer with their names directly (e.g., "apply prove it works") or invoke `/principle-<name>` on demand.

## Fix a run that went wrong

| Symptom | Fix |
|---|---|
| The mode stopped applying on a new task | Start the new task explicitly with `/poteto-mode`. |
| A new model choice had no effect | `rules/pstack-models.md` applies to new conversations; start a fresh chat. |
| Runs cost more than expected | Rerun `/setup-pstack`, pick `small` or `flash`/`inherit`, or trim panel lists. |
| A skill didn't load on its own | 58 skills set `disable-model-invocation: true`; invoke them explicitly or via `/poteto-mode`. |
| Parallel subagents overwrote each other | Pass `Workspace: "share"` or `"branch"` on `invoke_subagent`, or isolate output directories. |
| An unattended run stalled | Pair with Antigravity's `/goal` and a concrete pass/fail verification command. |
| The reply claims success from a green build | Ask for real execution output (`prove-it-works`). |

## Make pstack my own

- [`/automate-me`](../automate-me/SKILL.md) drafts a personal `-mode` skill from your recent Antigravity history (`claude-mem` + `conversations` + transcripts).
- [`/reflect`](../reflect/SKILL.md) after a session turns its lessons into skill edits you approve.
- `/poteto-mode write a skill for <workflow>` runs the authoring playbook (using Antigravity's `agy-customizations` format).

## Reply

Lead with the answer. Give at most one example prompt in a code block, adapted from [`references/recipes.md`](references/recipes.md) when one fits, then link the local file. Keep it short unless the user asked for the whole map.
