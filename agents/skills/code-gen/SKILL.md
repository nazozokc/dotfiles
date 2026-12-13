---
name: code-gen
description: When generating or writing code in any language
---

# Code Generation Guidelines

## When to Use

- When writing new functions, classes, or modules
- When generating boilerplate or scaffolding code
- When implementing logic from a specification or description

## Procedure (follow in order)

1. **Read** the target file and 2-3 nearby files. Match naming, imports, error style.
2. **Search** for an existing utility that already does it. Do not duplicate.
3. **Scope** the change to one behavior. If the request has several, do the first and ask.
4. **Edit** the smallest possible region. One edit = one behavior.
5. **Verify**: run the formatter, the language server / type checker, and the tests.
6. **Fix** failures and rerun. After 3 failed attempts, stop and ask the user.

## Stop and Ask

Ask instead of guessing when:

- the spec is incomplete or contradictory
- two valid approaches exist with different tradeoffs
- the change would touch public APIs, migrations, or secrets
- verification keeps failing

Never invent requirements. If it was not asked for, do not add it.

## No Placeholders

Never write `// TODO: implement this`, `pass  # later`, or `todo!()`.
Either implement it, or ask.

## Error Handling

- Handle errors explicitly; never swallow them silently
- Use the language idiom: `try/catch`, `Result`, `Option`, error return values
- Propagate to the caller unless there is a clear reason to handle locally
- An empty catch block is allowed only with a comment explaining why

## Comments and Documentation

- Doc comment on every public function (purpose, params, return)
- Inline comments only for non-obvious logic
- Keep comments true: an outdated comment is worse than none

## Example Skeleton

```ts
/** Returns the user or null when it does not exist. */
export async function findUser(id: string): Promise<User | null> {
  const row = await db.user.findUnique({ where: { id } });
  return row ? toUser(row) : null;
}
```

Points: a typed contract, one responsibility, and no hidden fallback.

## Related Skills

- TypeScript projects: ../typescript/SKILL.md
- Rust projects: ../rust/SKILL.md
- Nix expressions: ../nix/SKILL.md
- fish shell scripts: ../shell/SKILL.md
