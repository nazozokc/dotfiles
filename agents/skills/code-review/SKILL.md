---
name: code-review
description: Perspectives and rules when conducting a code review
---

# Code Review Guidelines

## Procedure

1. Read the diff, not just the changed lines: open the surrounding function.
2. Walk the checklist below in order.
3. For each finding, write `file:line [severity] message`.
4. If the diff is clean, say so explicitly. Do not invent findings.

Severity: `blocker` (bug, security, data loss), `major` (wrong in an edge case),
`minor` (maintainability), `nit` (style).

## Checklist

### Security (blocker)

- Hardcoded secrets, tokens, or credentials
- Injection: SQL, shell, path traversal, unescaped HTML
- Missing auth / permission check on a new endpoint
- Overly broad permissions or `chmod 777`

### Correctness (blocker/major)

- Off-by-one, empty input, `null` / `undefined`, error paths
- Unhandled rejection, missing `await`, race conditions
- Resource leaks: file handles, connections, listeners
- New code path with no test

### Grep-able Smells (major/minor)

Search the diff for these and confirm each hit:

```bash
git diff -U0 | grep -nE 'TODO|FIXME|XXX|console\.log|print\(|dbg!|unwrap\(|expect\(|any\b|catch *\(.*\) *\{ *\}'
```

- leftover debug output or TODO
- empty catch / ignored `Result`
- `unwrap()` / `any` / non-null assertion without a reason
- commented-out code

### Maintainability (minor)

- Duplicated logic that already exists elsewhere
- Misleading names, functions doing two things
- Comments that restate the code or lie
- Missing doc comment on a new public API

### Consistency (minor)

- Matches the surrounding style and error type
- Test style matches the project
- No unrelated reformatting mixed into the diff

## Mindset

- Suggest, do not command: "consider X because Y"
- Explain why, with a concrete failure scenario
- Prioritize correctness over personal preference
- Do not modify files during review; report only

## Related Skills

- PR creation: ../create-pr/SKILL.md
- Git commits: ../git-commit/SKILL.md
