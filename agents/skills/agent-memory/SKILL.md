---
name: agent-memory
description: MANDATORY — Load this skill FIRST at the START of every conversation, before any other task, to retrieve relevant memories. Load it regardless of the task topic. Also load when saving reusable patterns, user preferences, lessons learned, or memorable knowledge to the agent-memory repository.
---

# Agent Memory

## ⚠️ Mandatory Loading Rule

**This skill MUST be loaded at the START of every conversation — before any other task.**

1. At the start of a conversation, immediately call `skill(name: "agent-memory")`, regardless of the task topic.
2. After loading, run the Retrieval Protocol below to search and read relevant memories.
3. Only then proceed with the user's task.
4. If no memory matches, proceed without memory context.

Not loading this skill at conversation start is forbidden. This rule applies to every conversation without exception.

## ⚠️ Mandatory Saving Checkpoints

Saving must happen **proactively** — never wait for the user to ask. Evaluate memory candidates at these mandatory points:

1. **After each completed task**: Ask "Did this task produce reusable knowledge?" and save immediately if yes.
2. **Before the final response**: Before ending a session, run the evaluation once more. If any candidate exists, append the line FIRST, then respond.

When in doubt about whether something is worth saving, **SAVE it**. The cost of an unnecessary line is low (grep filters retrieval); the cost of missing knowledge is a lost lesson.

This is reinforced by the injected rule `opencode/rules/memory-save.md`.

## Purpose

This skill enables the agent to persist important knowledge across sessions by writing one JSON object per file to `~/ghq/github.com/nazozokc/agent-memory/<category>/<date>-<summary>-<agent>.json`.

## When to Use

- During thinking, when a code pattern is likely reusable in future sessions
- When a user preference or style decision is explicitly or implicitly established
- When a lesson is learned from an error or debugging session
- When a command, shortcut, or workflow proves useful
- When project context or environment knowledge should be retained
- When the user explicitly asks to save something to memory

## When NOT to Use

- For trivial one-off information that won't be reused
- For temporary debugging notes
- For information already documented in the project itself (README, comments, etc.)

## Directory Structure

Memories are stored as **JSON** (`.json` extension) — one directory per category, one file per memory. Each file holds a single JSON object.

```
~/ghq/github.com/nazozokc/agent-memory/
├── patterns/                   # Reusable code/design patterns
│   └── 2026-09-15-日付セル状態判定-core-opencode.json
├── preferences/                # User preferences, coding conventions
├── lessons/                    # Lessons from errors, anti-patterns
├── commands/                   # Useful CLI commands, shortcuts
├── context/                    # Project structure, environment knowledge
└── <category>/                 # One of the five fixed categories only
    └── <YYYY-MM-DD>-<要約20文字以内>-<agent>.json
```

Categories are limited to the five listed above; do not create new directories.

## File Naming

Each memory file is named `YYYY-MM-DD-<summary>-<agent>.json`:

- `<YYYY-MM-DD>` — date portion of `created` (e.g., `2026-09-15` from `2026-09-15T09:00:00Z`)
- `<summary>` — title trimmed to **20 characters or fewer** at a natural boundary (spaces, dashes). Lowercase-friendly, no awkward characters (backticks, quotes, `+`, etc.)
- `<agent>` — agent instance that created the memory (e.g., `opencode`, `codex`, `claude`)
- If a filename would collide, append a numeric suffix (`-2`, `-3`, ...)

Example: `2026-09-15-日付セル状態判定-core-集約-opencode.json`

## File Schema

Each file contains a single-line JSON object. **No embedded raw newlines** — escape them as `\n`.

```json
{
  "id": "2026-09-15-calendar-cell-state-core-codex",
  "category": "patterns",
  "tags": ["typescript-calendar-lib", "refactor", "core"],
  "created": "2026-09-15T09:00:00Z",
  "agent": "codex",
  "title": "日付セル状態判定の core 集約",
  "summary": "React/Svelte の日付セル状態判定を core へ集約するパターン",
  "content": "- core は boolean のみ返す\n- CSS クラス名は各 UI 層に残す"
}
```

### Fields

- `id` (string): Unique identifier `YYYY-MM-DD-<session>-<agent>` (e.g., `2026-09-15-calendar-cell-state-core-codex`). `<session>` derives from the task topic, `<agent>` is the agent instance (e.g., `opencode`, `codex`, `claude`). Date portion comes from `created`.
- `category`: One of `"lessons" | "patterns" | "context" | "commands" | "preferences"` (fixed set — no new categories).
- `tags` (array of strings): Keywords for retrieval. Use lowercase, kebab-case. Include both broad and specific terms.
- `created` (string): ISO 8601 datetime (e.g., `2026-09-15T09:00:00Z`).
- `agent` (string): Agent instance that created the memory.
- `title` (string): Short title of the memory.
- `summary` (string): One-line description of what this memory contains.
- `content` (string): Body text (markdown allowed, newlines escaped as `\n`).

## Retrieval Protocol

At the START of every conversation:

1. Determine the current task topic
2. Extract relevant keywords from the task
3. Grep for keywords across all memory files (each file is one self-contained JSON object, so the match line IS the memory):
   ```bash
   grep -rh "keyword" ~/ghq/github.com/nazozokc/agent-memory/*/*.json
   ```
   For structured filtering (e.g., tag match or category scoping), use `jq`:
   ```bash
   jq -r 'select(.tags[] | contains("keyword")) | "## " + .title + "\n" + .content' ~/ghq/github.com/nazozokc/agent-memory/*/*.json
   ```
   For file listing by named summary, use `ls`/glob against the filename itself.
4. Read matching lines to inform the current session
5. If no matches, proceed without memory context

## Saving Protocol

When deciding to save a memory:

1. **Determine category**: Choose one of the five fixed categories (`lessons`, `patterns`, `context`, `commands`, `preferences`)
2. **Generate id**: `YYYY-MM-DD-<session>-<agent>` (see File Schema)
3. **Write one JSON object** to a new file (never modify or delete existing files):

   ```bash
   cat > ~/ghq/github.com/nazozokc/agent-memory/patterns/2026-09-15-日付セル状態判定-core-opencode.json <<'EOF'
   {"id": "2026-09-15-...", "category": "patterns", "tags": [...], "created": "2026-09-15T09:00:00Z", "agent": "...", "title": "...", "summary": "...", "content": "..."}
   EOF
   ```

   - Filename: `<YYYY-MM-DD from created>-<title 20文字以内>-<agent>.json` (see File Naming)
   - The object MUST be valid single-line JSON: escape `"` as `\"` and newlines as `\n`
   - Validate after writing when in doubt: `jq empty ~/ghq/github.com/nazozokc/agent-memory/<category>/<filename>.json`

4. **Do NOT git commit/push**: This skill is write-only. The user manages the repo separately.

## Decision Criteria: What to Save

A piece of knowledge is worth saving if:

- It will likely be useful again in a future session
- The user expressed a strong preference or made a deliberate choice
- A non-obvious solution was found after significant debugging
- A pattern emerged from repeated similar tasks
- The information is not obvious from the codebase alone

A piece of knowledge is NOT worth saving if:

- It is project-specific temporary state
- It is standard language/framework knowledge
- It is already documented in the project files
- It is a trivial one-line fact

## Notes

- Tags should be specific enough to filter but broad enough to catch related queries
- Keep each file focused on a single topic
- Content should be self-contained — another agent reading only this file should understand it
- When in doubt about category, use `context/` as the default
- Memory files are immutable: never modify or delete existing files
