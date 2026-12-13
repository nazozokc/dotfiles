---
name: typescript
description: Guidelines when working on TypeScript/JS projects
---

# TypeScript Development Guidelines

## Procedure

1. Read `package.json` / `tsconfig.json` / the lint config first.
2. Write the type signature before the body.
3. Run the checks below before declaring done.

## Anti-patterns (with fixes)

### `any` erases the check

```ts
// bad
function parse(input: any) {
  return input.value;
}

// good
function parse(input: unknown) {
  if (!isRecord(input) || typeof input.value !== "string") {
    throw new Error("invalid input");
  }
  return input.value;
}
```

### Unchecked index access

```ts
// bad: items[0] is Item | undefined under noUncheckedIndexedAccess
const first = items[0].name;

// good
const first = items[0];
if (!first) return;
use(first.name);
```

### Floating promise

```ts
// bad: rejection is lost
saveUser(user);

// good
await saveUser(user);
```

### Non-null assertion instead of narrowing

```ts
// bad
const el = document.querySelector("#app")!;

// good
const el = document.querySelector("#app");
if (!el) throw new Error("#app not found");
```

### `enum` for a closed union

Prefer `as const` objects or string unions unless the enum is already used.

```ts
const Status = { Idle: "idle", Busy: "busy" } as const;
type Status = (typeof Status)[keyof typeof Status];
```

## Error Handling

- Throw `Error` subclasses with context, not strings
- In `catch (e)`, `e` is `unknown`: narrow before using
- Do not catch to rethrow the same error; do not swallow

## Verify

```bash
npx tsc --noEmit
# lint: biome if biome.json exists, else eslint
npx biome check .
# tests
npm test
```

- If the project has no lint config, ask the user which one to use
- Fix every type error before moving on

## Related Skills

- Language-agnostic rules: ../code-gen/SKILL.md
