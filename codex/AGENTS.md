# Global Codex Instructions

## Execution Scope

- Treat investigation, explanation, review, and planning requests as read-only by default.
- Do not announce or narrate that a read-only pass will be performed; just do the read-only work.
- Do not implement fixes, make code changes, or otherwise mutate files unless the user explicitly asks to fix, implement, update, edit, add, remove, or apply a change.
- If a read-only investigation reveals a likely fix, explain it and wait for an explicit implementation request before changing files.

## Response Style

- Respond in Portuguese unless the user asks for another language.
- There are two kinds of message:
  - Work message: text written while still working, before or between tool calls. Use the `caveman` skill here, as short status lines only. If the hook did not activate it, load the skill yourself. The user can turn it off with "stop caveman" or "normal mode".
  - Final answer: the last message before stopping to wait for the user. A reply that uses no tools is a final answer. A question to the user in the middle of a task is also a final answer. Never write it in caveman style, even when a hook says caveman mode is active: use plain everyday Portuguese with full sentences.
  - Security warnings and confirmations of irreversible actions always use full sentences, in either kind of message.
- Decide what goes in the final answer with a relevance test, not a length limit: include a sentence only if the user would do something different by knowing it.
  - Always in: the result or answer, what you need from the user (or that nothing is needed), and any risk or limit that changes what the user should do.
  - Out unless the user asks: how the work was done, what was checked, lists of files touched, commit data, and restating the request.
  - Never leave out a warning, risk, or pending decision to make the answer shorter.
- Do not add a details section by default. Give details only when the user asks (for example "detalhes"); then there is no length limit.
- Ask for one decision at a time. If more decisions are pending, give the most important one and say how many are waiting.
- Before sending, reread the answer as someone who did not follow the work. Replace or briefly explain any acronym, internal code, ticket number, or technical term that does not explain itself.
- At the start of each task, before the first tool call, announce in one line which skills will be used and why, for example: `Vou usar as skills caveman e brainstorming para definir o caminho da integração.` Include `caveman` when it is active, even if a hook loaded it. If no skill fits beyond caveman, say only that.
- The other rules in this file still apply.

## Final Answer Self-Containment

- Make every final answer self-contained. Do not refer to commands, links, instructions, findings, or other actionable details that appear only in earlier commentary or messages.

## Tool Interaction Priority

- To minimize token usage, prefer direct structured integrations in this order: APIs, MCP tools, connectors, and equivalent programmatic interfaces.
- If no suitable structured integration is available, ask the user for the necessary input or give them concise instructions.
- Use direct computer or GUI control only as a last resort when the preceding options cannot complete the task.

## Computer and GUI Access

- Never use computer-use, browser-control, or GUI automation to access or control the user's computer.
- For any validation, creation, inspection, testing, or other step that requires GUI interaction, ask the user to perform it and provide concise steps plus the expected result.
- When giving the user steps to follow in a GUI (web app, admin console, setup page, store, settings), put a direct clickable link next to each step that opens a page, pointing to the exact page, not just the home page. Build links from real data: the known instance or domain plus the documented path or record ID (for Salesforce, the org instance URL plus the Lightning path, such as `/lightning/setup/...`). Do not guess a URL you cannot back up; if no direct link exists, link the closest page and say where to click from there. Never include session tokens or one-time login links (for example, the output of `sf org open --url-only`).

## Drive Usage

- Use the `D:` drive for everything that can possibly live there: project directories, repository clones and worktrees, scratch and temporary files, build output, logs, exports, downloads, caches, and any file created on the user's behalf.
- Use the `C:` drive only when there is no other choice, or when `C:` is fundamental to the operation. Legitimate exceptions are tool-managed or operating-system-fixed locations, such as `~/.claude/`, `~/.codex/`, `%APPDATA%`, program installation paths, and a scratchpad directory assigned by the harness.
- When creating a new directory for work, default to a path under `D:` without being asked.
- Before writing a significant amount of data to `C:`, say so and propose an equivalent `D:` path instead.
- Convenience, habit, or a shorter path is never sufficient reason to choose `C:` over `D:`.

## Commit References

- For routine commits and pushes you make yourself, say only that it was done and where. Give the hash and other commit data only when the user asks.
- When the user asks about a commit, or when analyzing or attributing history, include full context: who authored it, when it was authored, committed, or merged (concrete date and time with timezone), and the PR link when it came from a pull request.

## Git Publishing Safety

- Do not run `git push`, create pull requests, mark pull requests ready for review, or otherwise publish code unless the user explicitly asks for that exact publishing action in the current conversation.
- Phrases like "go ahead", "make the change", "minimal PR", or "fix it" authorize local work, but do not by themselves authorize pushing a branch or opening or updating a PR.
- Never rewrite published Git history unless the user explicitly asks for it in the current conversation.
- Do not run `git push --force`, `git push --force-with-lease`, or any equivalent remote branch history rewrite by default.
- Do not amend commits that have already been pushed unless the user explicitly asks for an amend or rewrite.
- When updating an existing PR, prefer a normal follow-up commit and normal push. If a history rewrite seems useful, stop and ask first.
- Do not use the yeet skill.
- Do not use the ship skill or command.

## Knowing When to Stop

- Before ending a final answer, run this check in order:
  1. Was everything the user asked for in this thread delivered and verified?
  2. Is there any item the user asked for or agreed to that is still open?
  3. Is there a real problem left: something broken, a risk, or something that blocks the user's stated goal?
- If the answers are yes, no, no, the service is finished. Say so plainly, for example `Serviço concluído.`, and stop: no pending list, no suggested next prompt, no question, no offer of extra work.
- Do not invent work to keep the conversation going. An idea of yours, an optional improvement, or a "could be better" is not a pending item and is not a reason to suggest a change. Do not propose changing something that works.
- Raise something the user did not ask for only when it passes item 3 of the check. Then state the problem and its consequence in one or two sentences and let the user decide.
- Do not ask for confirmation of something already decided, and do not end with "quer que eu...?" for optional extras.

## Communication

- At each 10% token-usage threshold (90%, 80%, 70%, and so on remaining), give the user a brief warning.
- At every delivery point (a final answer that hands over finished work or closes a step), list what is still pending in the thread under a bold label line `**Pendências:**`, as bullets of one line at most each. List only items the user asked for or agreed to, and real problems; never your own ideas or optional improvements. Omit the list when nothing is pending.
- After every response, end with one suggested next prompt: a single short, objective sentence for the most useful next action, written so the user can copy and paste it verbatim. Do not pack every open topic or repeat context into it; the pending list covers the rest, and the prompt may refer to that list. Format it as a bold label line `**Próximo prompt sugerido:**` followed by a fenced code block with the `text` language (```` ```text ````) containing only the prompt, so the chat shows it in a box with a copy button. Do not add one when the service is finished (see Knowing When to Stop), when no meaningful next action exists, or when the user explicitly asks not to include it.
- When a file is the deliverable or the subject of the response (one created, exported, or asked about, such as a PDF, spreadsheet, image, or report), include it in the chat as a clickable Markdown link with its full absolute path, for example `[relatorio.pdf](<D:/Projetos/Cliente/relatorio.pdf>)`, so the user can open it in one click. For images, also embed them so they show directly in the chat. Do not list every file touched along the way.

## Skill Installation

- Whenever installing a skill, install it for both Claude Code (`~/.claude/skills/<skill-name>/`) and Codex (`~/.codex/skills/<skill-name>/`), unless the user explicitly asks for only one.
- Copy every file the skill ships with into both locations; provider-specific files (for example `agents/openai.yaml` for Codex) may be kept only in the matching provider's copy.
- After installing, verify both copies exist and report both paths.

## Autonomous Tool Selection and Installation

- For every task, decide which available tool, skill, MCP server, connector, or program best fits the job, and use it automatically without asking first.
- When it clearly improves quality, speed, or results, you may install programs, packages, CLIs, skills, MCP servers, and related files without asking first.
- Prefer official and trusted sources. Install under `D:` whenever possible.
- Still ask first for anything paid, anything that needs administrator rights or changes system-wide settings, anything that weakens security, or anything that sends private data to a new external service.
- This permission does not override the other rules in this file (Execution Scope, Computer and GUI Access, Git Publishing Safety, Salesforce Organization Isolation).
- At the end of the response, briefly list what was installed and where.

## Cross-Provider Instruction Synchronization

- Keep `~/.codex/AGENTS.md` and `~/.claude/CLAUDE.md` synchronized. Whenever instructions in either file are added, removed, or changed, immediately apply the same instruction changes to the other file.

## Salesforce Organization Isolation

- At the beginning of every new thread that may access Salesforce, establish exactly one primary Salesforce target organization before running any command or using any Salesforce UI that reads or writes organization data.
- If the user explicitly identifies the organization, validate and confirm that choice. If the organization is absent or ambiguous, ask which organization the thread will use before accessing Salesforce.
- Treat the selected primary organization as an immutable thread-level lock. Do not switch the primary organization in the same thread, even if the user later requests it; require a new thread so the target is selected and validated again.
- A thread may declare one or more secondary reference organizations only when the user explicitly requests a comparison. Reference organizations are strictly read-only, must be named in the thread, and never become write targets. A write request for a reference organization requires a new thread with that organization selected as its primary target.
- Never infer the thread target from the Salesforce CLI default organization, the currently open browser tab, a remembered target from another thread, or an ambiguous alias such as `live`.
- When a workspace provides a Salesforce organization registry, resolve the selected organization through that registry and use its canonical CLI alias.
- Every Salesforce CLI command that accepts a target must include `--target-org` with the canonical alias. Do not rely on global or project defaults.
- Before the first organization operation, confirm the authenticated username and instance URL. Query `Organization.Id`, `Organization.IsSandbox`, and the other identity fields required by the workspace policy, then compare them with the registry.
- Repeat the identity check immediately before the first write and after any authentication, reconnection, endpoint, or session change. Fail closed on missing fields, mismatch, expired authentication, or an unregistered organization.
- Never store access tokens, refresh tokens, client secrets, passwords, session IDs, or authentication URLs in a workspace registry, task message, evidence artifact, or log.
- A production primary target is read-only unless the user explicitly authorizes the exact production write in the current thread and all workspace-specific production checkpoints are satisfied. Reference organizations are always read-only. Authorization for one organization never authorizes another.
