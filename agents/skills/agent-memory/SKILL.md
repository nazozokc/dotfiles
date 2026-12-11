---
name: agent-memory
description: MANDATORY — Use samemory MCP at the START of every conversation to retrieve relevant memories, and save reusable knowledge through samemory.
---

# Agent Memory (samemory)

## Mandatory Loading Rule

At the start of every conversation, before other task work:

1. Load this skill.
2. Extract a few useful keywords from the task and call samemory's `memory_search` with each query. Use category or tags filters when they help narrow the results.
3. Read relevant results. `memory_search` returns the matching memory objects, including their IDs; use `memory_get` with an ID when you need to retrieve a specific memory in full.
4. If no relevant memories are found, continue with the task. A no-match result is normal and must not block work.

Do not search or read the memory repository directly when samemory is available. If the samemory MCP server is unavailable, report that limitation and only use a clearly read-only fallback if needed; do not write memory files manually.

## Mandatory Saving Checkpoints

Evaluate whether the task produced reusable knowledge:

1. After each completed task.
2. Before the final response.

Save useful knowledge proactively through `memory_save`; do not wait for the user to ask. Avoid duplicate or trivial memories. If nothing is reusable, do not save anything.

## What to Save

Use samemory `memory_save` with these fields:

- `category`: one of `lessons`, `patterns`, `context`, `commands`, or `preferences`.
- `tags`: an array of concise, lowercase, kebab-case keywords.
- `agent`: the current agent name (for example, `opencode`, `codex`, `claude`, or `pi`).
- `title`: a short, descriptive title.
- `summary`: a one-line explanation of the memory.
- `content`: self-contained details, with Markdown allowed.

samemory generates the `id` and ISO datetime `created` fields. Do not supply these fields to `memory_save`.

Save knowledge that is likely to be useful again, such as established user preferences, non-obvious debugging lessons, reusable designs, and reliable workflows. Do not save temporary task state, standard language/framework knowledge, or information already documented in the project. Do not include secrets or unnecessary personal data.

## Using samemory

- `memory_search`: search by a task-relevant query; optionally filter by `category`, `tags`, or `limit`.
- `memory_get`: retrieve a memory by its exact ID from search results.
- `memory_save`: create a new memory in one of the five categories.
- Treat empty/no-match searches as expected. If the MCP call itself errors, do not invent results or claim the memory was saved.
- Do not create, edit, or delete files in the memory repository directly. samemory owns the storage format and assigns IDs/timestamps.
- Do not git commit or push memory changes; repository management is handled separately.
