---
name: rust
description: Guidelines when generating new Rust code, modules, crates, or tests
---

# Rust Code Generation Guidelines

## Procedure

1. Read `Cargo.toml`, `rustfmt.toml`, `clippy.toml`, and 2-3 existing modules.
2. Match local naming, module layout, and error types.
3. Write the signature and doc comment first, then the body.
4. Run the verification block before declaring done.

## Anti-patterns (with fixes)

```rust
// bad: panic on user input
let port: u16 = args.port.parse().unwrap();

// good: propagate with context
let port: u16 = args.port.parse().context("invalid --port")?;
```

```rust
// bad: silently ignore an unknown value
match status {
    "active" => run(),
    _ => Ok(()),
}

// good: fail closed
match status {
    "active" => run(),
    other => bail!("unknown status: {other}"),
}
```

```rust
// bad: &String / &Vec<T> parameters
fn sum(xs: &Vec<i32>) -> i32 { xs.iter().sum() }

// good
fn sum(xs: &[i32]) -> i32 { xs.iter().sum() }
```

## Ownership and Types

- Prefer `&[T]` / `&str` over `&Vec<T>` / `&String`; return owned values at API boundaries
- Use enums for closed sets of states; parse once at the boundary, branch with `matches!`
- Carry invariants in the type (`Option`, `Result`, newtypes) instead of booleans plus assumptions
- Never widen an accepted input set beyond the source of truth

## Error Handling

- `Result<T, E>`: `thiserror` for library/domain errors, `anyhow` only at binary entry points
- No `unwrap()` / `expect()` in library code or on user input; tests and documented invariants only
- Handle every match arm explicitly; no silent `Ok(())` for unknown values
- Validate at the boundary (CLI args, config, env); internal functions may assume validated input

## Idiomatic Rust

- Iterators over loops with `continue` guards when it reads clearly
- `HashSet` for membership, not `Vec::contains`
- Pass owned `Vec<T>` by value to consuming functions instead of cloning elements
- `?` for propagation; `map_err` / `ok_or` instead of nested `match`
- `#[must_use]` on pure functions whose result is easy to ignore
- `///` on public items; inline comments only for non-obvious logic

## Testing

- Unit tests in `#[cfg(test)] mod tests` beside the code; integration/CLI tests in `tests/`
- Every bug fix gets a named regression test describing the behavior
- Golden fixtures for CLI output parity
- Keep test-only helpers out of `pub` API
- Env-var probes must no-op when unset

## Verify

```bash
cargo fmt --all --check
cargo test --workspace
cargo clippy --workspace --all-targets -- -D warnings
```

- Fix every warning; no blanket `#[allow(...)]` without a documented reason

## Dependencies

- Keep the tree small: `regex-lite` over `regex` when advanced features are unused
- Avoid dependencies that force dynamic linking for static Linux binaries

## Related Skills

- Language-agnostic rules: ../code-gen/SKILL.md
- CLI conventions: ../cli/SKILL.md
