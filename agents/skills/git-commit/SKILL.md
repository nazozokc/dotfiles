---
name: git-commit
description: Rules for Git commits, pushes, and PR creation
---

# Git Operation Guidelines

## When to Use

- When committing files
- When pushing to remote

## Basic Rules

- **No Japanese in commits**: English only
- **1 commit = 1 logical change**: Do not mix multiple different changes
- **Meaningful granularity**: Split large changes
- **Descriptive branch names**: Name the working branch after the task
- **Code review before committing**: See ../code-review/SKILL.md

## Branch Strategy

- **Working branch**: Create one branch per task, named after that task's content
- **PR target**: Merge the working branch → `main`
- **Branch creation**: Create the branch before the first commit if it doesn't exist

### Branch Naming

Use the same `<type>` as the commit message, followed by a short kebab-case summary of the work:

```
<type>/<short-summary>
```

| type       | example branch                     |
| ---------- | ---------------------------------- |
| `feat`     | `feat/neovim-telescope-config`      |
| `fix`      | `fix/fish-greeting-display`         |
| `refactor` | `refactor/home-manager-modules`     |
| `docs`     | `docs/git-commit-skill`             |
| `chore`    | `chore/update-flake-lock`           |
| `style`    | `style/format-nix-files`            |

- Lowercase, kebab-case, English only
- Keep it short but specific to the change
- If the task spans several commits, use one branch for the whole task

## Commit Message Format

```
<type>: <summary>
```

### Type List

| type       | usage                   |
| ---------- | ----------------------- |
| `feat`     | New feature             |
| `fix`      | Bug fix                 |
| `refactor` | Refactoring             |
| `docs`     | Documentation change    |
| `chore`    | Build/config change     |
| `style`    | Formatting/style change |

### Examples

```
feat: add neovim telescope config
fix: resolve fish greeting display bug
chore: update flake.lock
refactor: simplify home-manager modules
```

## Notes

- Run `git status` before committing to confirm changes
- Auto-generated files should be committed separately
- Never use `--force` variants before creating a PR
